import 'package:flutter/material.dart' show DateTimeRange;
import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../../core/utils/formatters.dart';
import '../../../data/models/attendance.dart';
import '../../../data/models/category.dart';
import '../../../data/models/client.dart';
import '../../../data/models/daily_report.dart';
import '../../../data/models/issue.dart';
import '../../../data/models/json_utils.dart';
import '../../../data/models/material_request.dart';
import '../../../data/models/material_request_item.dart';
import '../../../data/models/payroll_period.dart';
import '../../../data/models/planned_material.dart';
import '../../../data/models/progress_billing.dart';
import '../../../data/models/project.dart';
import '../../../data/models/purchase_order.dart';
import '../../../data/models/report_material_usage.dart';
import '../../../data/models/todo.dart';
import '../../../data/models/variation_order.dart';
import '../../../data/models/worker.dart';
import '../../../data/repositories/billing_repository.dart';
import '../../../data/repositories/client_repository.dart';
import '../../../data/repositories/daily_report_repository.dart';
import '../../../data/repositories/labor_repository.dart';
import '../../../data/repositories/procurement_repository.dart';
import '../../../data/repositories/project_repository.dart';
import '../../../data/repositories/schedule_repository.dart';
import '../../../data/models/store_balance.dart';
import '../../../data/services/progress_calculator.dart';
import '../../../data/services/project_cost_service.dart';
import '../../../data/services/session_service.dart';
import '../../../shared/pdf/pdf_report.dart';

enum ReportPeriod {
  allTime('All-time'),
  thisMonth('This month'),
  last30Days('Last 30 days'),
  custom('Custom');

  const ReportPeriod(this.label);
  final String label;
}

class ItemVarianceRow {
  const ItemVarianceRow({
    required this.progress,
    required this.actualMaterialCost,
    required this.earnedValue,
  });

  final CategoryProgress progress;
  final double actualMaterialCost;
  final double earnedValue;

  Category get category => progress.category;
  double? get budget => category.budget;
  double? get materialCap => category.materialBudget ?? category.budget;

  bool get isBehind =>
      progress.status != CategoryStatus.completed &&
      (progress.plannedProgress - progress.progress) > 0.05;

  bool get isOverMaterialBudget =>
      materialCap != null &&
      materialCap! > 0 &&
      actualMaterialCost > materialCap! + 0.01;

  bool get needsAttention => isBehind || isOverMaterialBudget;
}

typedef UnplannedRequestRow = ({
  MaterialRequest request,
  MaterialRequestItem item,
});

typedef ReportedIssueRow = ({Issue issue, DateTime reportDate});

/// Aggregates schedule, DUPA cost variance, billing/VOs, procurement, and site
/// operations for one selected project on the Project Manager's Reports page.
class ReportsViewModel extends ChangeNotifier {
  ReportsViewModel({
    required SessionService session,
    required ProjectRepository projects,
    required ClientRepository clients,
    required ScheduleRepository schedule,
    required BillingRepository billing,
    required ProcurementRepository procurement,
    required DailyReportRepository dailyReports,
    required LaborRepository labor,
    required ProjectCostService costService,
  }) : _session = session,
       _projects = projects,
       _clients = clients,
       _schedule = schedule,
       _billing = billing,
       _procurement = procurement,
       _dailyReports = dailyReports,
       _labor = labor,
       _costService = costService;

  final SessionService _session;
  final ProjectRepository _projects;
  final ClientRepository _clients;
  final ScheduleRepository _schedule;
  final BillingRepository _billing;
  final ProcurementRepository _procurement;
  final DailyReportRepository _dailyReports;
  final LaborRepository _labor;
  final ProjectCostService _costService;

  bool _loadingProjects = true;
  bool _loadingSnapshot = false;
  String? _error;

  List<Project> _projectList = const [];
  int? _selectedProjectId;
  ReportPeriod _period = ReportPeriod.allTime;
  DateTimeRange? _customRange;

  // Snapshot data for the active project
  Project? project;
  Client? client;
  ProjectProgress? progress;
  List<SCurvePoint> sCurve = const [];
  List<Todo> todos = const [];
  ProjectCosts? costs;
  bool costsUnavailable = false;
  List<ItemVarianceRow> itemRows = const [];

  double dupaLaborBudget = 0;
  double dupaEquipmentBudget = 0;
  double dupaMaterialBudget = 0;

  List<ProgressBilling> billings = const [];
  BilledSummary? billedSummary;
  ({double held, double released}) retention = (held: 0, released: 0);
  List<VariationOrder> variationOrders = const [];

  List<PlannedMaterial> plannedMaterials = const [];
  Map<int, double> usedQtyByMaterialId = const {};
  List<MaterialRequest> materialRequests = const [];
  List<UnplannedRequestRow> unplannedExceptions = const [];
  List<PurchaseOrder> purchaseOrders = const [];
  StoreBalance? storeBalance;
  List<Payable>? payables;

  List<DailyReport> reports = const [];
  List<ReportedIssueRow> issues = const [];
  Map<String, int> headcountByTrade = const {};
  List<Attendance> attendance = const [];
  Map<int, Worker> workersById = const {};
  List<PayrollPeriod> payrollPeriods = const [];

  bool get isLoading => _loadingProjects || _loadingSnapshot;
  String? get error => _error;
  List<Project> get projects => _projectList;
  int? get selectedProjectId => _selectedProjectId;
  ReportPeriod get period => _period;
  DateTimeRange? get customRange => _customRange;

  DateTime get asOfDate {
    final now = DateTime.now();
    if (_period == ReportPeriod.custom && _customRange != null) {
      return DateTime(
        _customRange!.end.year,
        _customRange!.end.month,
        _customRange!.end.day,
      );
    }
    return DateTime(now.year, now.month, now.day);
  }

  (DateTime?, DateTime?) get _periodBounds {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return switch (_period) {
      ReportPeriod.allTime => (null, null),
      ReportPeriod.thisMonth => (DateTime(today.year, today.month, 1), today),
      ReportPeriod.last30Days => (
        today.subtract(const Duration(days: 29)),
        today,
      ),
      ReportPeriod.custom =>
        _customRange == null
            ? (null, null)
            : (
                DateTime(
                  _customRange!.start.year,
                  _customRange!.start.month,
                  _customRange!.start.day,
                ),
                DateTime(
                  _customRange!.end.year,
                  _customRange!.end.month,
                  _customRange!.end.day,
                ),
              ),
    };
  }

  String get periodSummaryLabel {
    final (from, to) = _periodBounds;
    if (from == null || to == null) return 'All project dates';
    return Formatters.dateRange(from, to);
  }

  // ---- Derived KPI getters --------------------------------------------------

  double get approvedVoAmount => variationOrders
      .where((v) => v.status == VariationOrderStatus.approved)
      .fold(0.0, (s, v) => s + v.amount);

  int get approvedVoDays => variationOrders
      .where((v) => v.status == VariationOrderStatus.approved)
      .fold(0, (s, v) => s + v.daysImpact);

  int get approvedVoCount => variationOrders
      .where((v) => v.status == VariationOrderStatus.approved)
      .length;

  int get pendingVoCount => variationOrders
      .where(
        (v) =>
            v.status == VariationOrderStatus.proposed ||
            v.status == VariationOrderStatus.pendingClient,
      )
      .length;

  double get revisedContractAmount =>
      (project?.contractAmount ?? 0) + approvedVoAmount;

  DateTime? get revisedTargetEndDate =>
      project?.targetEndDate.add(Duration(days: approvedVoDays));

  int get daysRemaining {
    final end = revisedTargetEndDate;
    if (end == null) return 0;
    final today = asOfDate;
    final target = DateTime(end.year, end.month, end.day);
    return target.difference(today).inDays;
  }

  double get earnedValue => (progress?.progress ?? 0) * revisedContractAmount;

  double get actualSpend => costs?.total ?? 0;

  /// Positive = under earned value (favorable); negative = cost overrun.
  double get costVariance => earnedValue - actualSpend;

  double get projectedBalance => revisedContractAmount - actualSpend;

  double get dupaDirectBudget =>
      dupaLaborBudget + dupaEquipmentBudget + dupaMaterialBudget;

  bool get hasDupaSplit => dupaDirectBudget > 0;

  double get billedTotal => billedSummary?.billed ?? 0;
  double get collectedTotal => billedSummary?.collected ?? 0;
  double get uncollectedTotal =>
      (billedTotal - collectedTotal).clamp(0.0, double.infinity);
  double get netRetentionHeld =>
      (retention.held - retention.released).clamp(0.0, double.infinity);

  int get verifiedTodosCount => todos.where((t) => t.isVerified).length;
  int get awaitingVerificationCount =>
      todos.where((t) => t.isDone && !t.isVerified).length;

  int get pendingRequestsCount => materialRequests
      .where((r) => r.status == MaterialRequestStatus.pending)
      .length;

  int get openOrdersCount => purchaseOrders
      .where(
        (o) =>
            o.status != PurchaseOrderStatus.delivered &&
            o.status != PurchaseOrderStatus.cancelled,
      )
      .length;

  double get openOrdersValue => purchaseOrders
      .where(
        (o) =>
            o.status != PurchaseOrderStatus.delivered &&
            o.status != PurchaseOrderStatus.cancelled,
      )
      .fold(0.0, (s, o) => s + o.totalAmount);

  double? get unpaidPayablesTotal =>
      payables?.fold<double>(0.0, (s, p) => s + p.balance);

  double get manDaysLogged =>
      attendance.fold(0.0, (s, a) => s + a.status.dayFraction);

  int get activeWorkersLogged =>
      attendance.map((a) => a.workerId).toSet().length;

  double get overtimeHoursLogged =>
      attendance.fold(0.0, (s, a) => s + a.overtimeHours);

  int get approvedReportsCount =>
      reports.where((r) => r.status == DailyReportStatus.approved).length;
  int get submittedReportsCount =>
      reports.where((r) => r.status == DailyReportStatus.submitted).length;
  int get returnedReportsCount =>
      reports.where((r) => r.status == DailyReportStatus.returned).length;
  int get toolboxMeetingsCount =>
      reports.where((r) => r.toolboxMeetingHeld).length;
  double get totalDaysLost =>
      issues.fold(0.0, (s, row) => s + row.issue.daysLost);

  // ---- Lifecycle & actions --------------------------------------------------

  Future<void> load() async {
    _loadingProjects = true;
    _error = null;
    notifyListeners();
    try {
      final user = _session.user;
      final role = _session.activeRole;
      if (user == null || role == null) {
        _loadingProjects = false;
        notifyListeners();
        return;
      }
      _projectList = await _projects.getProjectsFor(user.id, role);
      if (_projectList.isNotEmpty) {
        final ongoing = _projectList
            .where((p) => p.status == ProjectStatus.ongoing)
            .firstOrNull;
        _selectedProjectId = (ongoing ?? _projectList.first).id;
        _loadingProjects = false;
        await _loadSnapshot();
        return;
      }
    } catch (e) {
      _error = 'Could not load projects. $e';
    }
    _loadingProjects = false;
    notifyListeners();
  }

  Future<void> selectProject(int projectId) async {
    if (_selectedProjectId == projectId) return;
    _selectedProjectId = projectId;
    await _loadSnapshot();
  }

  Future<void> setPeriod(ReportPeriod next, {DateTimeRange? custom}) async {
    if (next == ReportPeriod.custom && custom == null) return;
    _period = next;
    if (custom != null) _customRange = custom;
    await _loadSnapshot();
  }

  Future<void> refresh() => _loadSnapshot();

  static Future<T> _safe<T>(Future<T> Function() fn, T fallback) async {
    try {
      return await fn();
    } on Object {
      return fallback;
    }
  }

  static double _dupaSubTotal(Category c, double? direct, String key) {
    if (direct != null) return direct;
    final raw = c.dupaBreakdown?[key];
    return JsonUtils.toDoubleOrNull(raw) ?? 0;
  }

  Future<void> _loadSnapshot() async {
    final pid = _selectedProjectId;
    if (pid == null) return;
    _loadingSnapshot = true;
    _error = null;
    notifyListeners();

    try {
      final p = await _projects.getProject(pid);
      if (p == null) {
        _error = 'Project not found.';
        _loadingSnapshot = false;
        notifyListeners();
        return;
      }
      project = p;

      final (from, to) = _periodBounds;
      final refDate = asOfDate;

      // Parallelize independent repository reads.
      final results = await Future.wait<Object?>([
        _safe(() => _clients.getClient(p.clientId), null), // 0
        _schedule.getCategories(pid), // 1
        _schedule.getTodos(pid), // 2
        _safe<ProjectCosts?>(() => _costService.costsFor(pid), null), // 3
        _safe(
          () => _billing.getBillings(projectIds: [pid]),
          const <ProgressBilling>[],
        ), // 4
        _safe(() => _billing.billedSummary(projectIds: [pid]), null), // 5
        _safe(() => _billing.retentionFor(pid), (
          held: 0.0,
          released: 0.0,
        )), // 6
        _safe(
          () => _billing.getVariationOrders(projectIds: [pid]),
          const <VariationOrder>[],
        ), // 7
        _safe(
          () => _schedule.getPlannedMaterials(pid),
          const <PlannedMaterial>[],
        ), // 8
        _safe(
          () => _dailyReports.getApprovedMaterialUsage(pid),
          const <ReportMaterialUsage>[],
        ), // 9
        _safe(
          () => _procurement.getRequests(projectIds: [pid]),
          const <MaterialRequest>[],
        ), // 10
        _safe(
          () => _procurement.getPurchaseOrders(projectIds: [pid]),
          const <PurchaseOrder>[],
        ), // 11
        _safe(() => _procurement.getStoreBalance(pid), null), // 12
        _safe<List<Payable>?>(
          () => _procurement.getPayables(projectIds: [pid]),
          null,
        ), // 13
        _safe(
          () => _dailyReports.getReports(projectIds: [pid], from: from, to: to),
          const <DailyReport>[],
        ), // 14
        _safe(
          () => _labor.getAttendance(projectId: pid, from: from, to: to),
          const <Attendance>[],
        ), // 15
        _safe(() => _labor.getWorkers(), const <Worker>[]), // 16
        _safe(
          () => _labor.getPeriods(projectIds: [pid]),
          const <PayrollPeriod>[],
        ), // 17
      ]);

      client = results[0] as Client?;
      final categories = results[1] as List<Category>;
      todos = results[2] as List<Todo>;
      costs = results[3] as ProjectCosts?;
      costsUnavailable = costs == null;
      billings = results[4] as List<ProgressBilling>;
      billedSummary = results[5] as BilledSummary?;
      retention = results[6] as ({double held, double released});
      variationOrders = results[7] as List<VariationOrder>;
      plannedMaterials = results[8] as List<PlannedMaterial>;
      final usage = results[9] as List<ReportMaterialUsage>;
      materialRequests = results[10] as List<MaterialRequest>;
      purchaseOrders = results[11] as List<PurchaseOrder>;
      storeBalance = results[12] as StoreBalance?;
      payables = results[13] as List<Payable>?;
      reports = results[14] as List<DailyReport>;
      attendance = results[15] as List<Attendance>;
      final workers = results[16] as List<Worker>;
      payrollPeriods = results[17] as List<PayrollPeriod>;

      workersById = {for (final w in workers) w.id: w};

      final usedMap = <int, double>{};
      for (final u in usage) {
        usedMap[u.materialId] = (usedMap[u.materialId] ?? 0) + u.quantity;
      }
      usedQtyByMaterialId = usedMap;

      final prog = computeProjectProgress(
        project: p,
        categories: categories,
        todos: todos,
        asOf: refDate,
      );
      progress = prog;
      sCurve = computeSCurve(
        project: p,
        categories: categories,
        todos: todos,
        today: refDate,
      );

      dupaLaborBudget = categories.fold(
        0.0,
        (s, c) => s + _dupaSubTotal(c, c.laborBudget, 'sub_total_a'),
      );
      dupaEquipmentBudget = categories.fold(
        0.0,
        (s, c) => s + _dupaSubTotal(c, c.equipmentBudget, 'sub_total_b'),
      );
      dupaMaterialBudget = categories.fold(
        0.0,
        (s, c) => s + _dupaSubTotal(c, c.materialBudget, 'sub_total_c'),
      );

      final revContract = revisedContractAmount;
      itemRows = [
        for (final cp in prog.categories)
          ItemVarianceRow(
            progress: cp,
            actualMaterialCost: costs?.materialsByCategory[cp.category.id] ?? 0,
            earnedValue:
                cp.progress * (cp.category.budget ?? (cp.weight * revContract)),
          ),
      ];

      // ponytail: cap detail fan-out to 20 recent MRs and 20 recent reports;
      // add a dedicated summary endpoint if single-project counts grow large.
      final recentRequests = [...materialRequests]
        ..sort((a, b) => b.id.compareTo(a.id));
      final reqDetails = await Future.wait([
        for (final req in recentRequests.take(20))
          _safe(() => _procurement.getRequest(req.id), null),
      ]);
      final exceptions = <UnplannedRequestRow>[];
      for (final detail in reqDetails) {
        if (detail == null) continue;
        for (final item in detail.items) {
          if (item.isUnplanned || item.overPlanReason.trim().isNotEmpty) {
            exceptions.add((request: detail.request, item: item));
          }
        }
      }
      unplannedExceptions = exceptions;

      final recentReports = [...reports]
        ..sort((a, b) => b.reportDate.compareTo(a.reportDate));
      final repDetails = await Future.wait([
        for (final rep in recentReports.take(20))
          _safe(() => _dailyReports.getDetail(rep.id), null),
      ]);
      final loadedIssues = <ReportedIssueRow>[];
      final tradeCounts = <String, int>{};
      for (final detail in repDetails) {
        if (detail == null) continue;
        for (final issue in detail.issues) {
          loadedIssues.add((
            issue: issue,
            reportDate: detail.report.reportDate,
          ));
        }
        for (final mp in detail.manpower) {
          tradeCounts[mp.trade] = (tradeCounts[mp.trade] ?? 0) + mp.headcount;
        }
      }
      issues = loadedIssues;
      headcountByTrade = tradeCounts;
    } catch (e) {
      _error = 'Could not build project report. $e';
    } finally {
      _loadingSnapshot = false;
      notifyListeners();
    }
  }

  // ---- Printable PDF summary ------------------------------------------------

  PdfReport buildPdfReport() {
    final p = project!;
    final prog = progress!;
    final slip = prog.scheduleVariance;
    final slipText = slip > 0.005
        ? 'Behind by ${Formatters.percent(slip)}'
        : slip < -0.005
        ? 'Ahead by ${Formatters.percent(slip.abs())}'
        : 'On track';

    return PdfReport(
      title: 'Project Executive Report',
      fileName: 'project-report-${p.code}',
      subtitle: '${p.code} · ${p.name} (${p.status.label})',
      info: [
        ('Client', client?.name ?? '—'),
        ('Location', p.location),
        ('As of', Formatters.date(asOfDate)),
        ('Activity period', periodSummaryLabel),
        ('Base contract', Formatters.peso(p.contractAmount)),
        (
          'Approved VOs ($approvedVoCount)',
          '${approvedVoAmount >= 0 ? '+' : ''}${Formatters.peso(approvedVoAmount)} '
              '(${approvedVoDays >= 0 ? '+$approvedVoDays' : '$approvedVoDays'}d)',
        ),
        ('Revised contract', Formatters.peso(revisedContractAmount)),
        (
          'Timeline',
          '${Formatters.date(p.startDate)} – ${Formatters.date(revisedTargetEndDate!)}',
        ),
        (
          'Physical progress',
          '${Formatters.percent(prog.progress)} '
              '(Planned ${Formatters.percent(prog.plannedProgress)} · $slipText)',
        ),
        ('Earned value', Formatters.peso(earnedValue)),
        (
          'Actual cost',
          costsUnavailable ? 'Unavailable' : Formatters.peso(actualSpend),
        ),
        (
          'Billed / Collected',
          '${Formatters.peso(billedTotal)} / ${Formatters.peso(collectedTotal)}',
        ),
        ('Retention held', Formatters.peso(netRetentionHeld)),
      ],
      tables: [
        if (!costsUnavailable)
          PdfTable(
            title: 'DUPA Planned vs. Actual Spend',
            headers: const [
              'Component',
              'DUPA Budget',
              'Actual Spend',
              'Variance',
            ],
            numeric: const {1, 2, 3},
            rows: [
              [
                'Section A — Labor',
                dupaLaborBudget > 0 ? Formatters.peso(dupaLaborBudget) : '—',
                Formatters.peso(costs!.labor),
                dupaLaborBudget > 0
                    ? Formatters.peso(dupaLaborBudget - costs!.labor)
                    : '—',
              ],
              [
                'Section B — Equipment',
                dupaEquipmentBudget > 0
                    ? Formatters.peso(dupaEquipmentBudget)
                    : '—',
                Formatters.peso(costs!.equipment),
                dupaEquipmentBudget > 0
                    ? Formatters.peso(dupaEquipmentBudget - costs!.equipment)
                    : '—',
              ],
              [
                'Section C — Materials',
                dupaMaterialBudget > 0
                    ? Formatters.peso(dupaMaterialBudget)
                    : '—',
                Formatters.peso(costs!.materials),
                dupaMaterialBudget > 0
                    ? Formatters.peso(dupaMaterialBudget - costs!.materials)
                    : '—',
              ],
            ],
            totals: [
              'Total Direct / Spend',
              hasDupaSplit ? Formatters.peso(dupaDirectBudget) : '—',
              Formatters.peso(actualSpend),
              hasDupaSplit
                  ? Formatters.peso(dupaDirectBudget - actualSpend)
                  : '—',
            ],
          ),
        PdfTable(
          title: 'Items of Work Accomplishment & Cost',
          headers: const [
            'Item of Work',
            'Weight',
            'Budget',
            'Material Spend',
            'To-Dos',
            'Complete',
            'Earned Value',
          ],
          numeric: const {1, 2, 3, 4, 5, 6},
          rows: [
            for (final row in itemRows)
              [
                row.category.name,
                Formatters.percent(row.progress.weight),
                row.budget != null ? Formatters.peso(row.budget!) : '—',
                costsUnavailable
                    ? '—'
                    : Formatters.peso(row.actualMaterialCost),
                '${row.progress.verifiedTodos}/${row.progress.totalTodos}',
                Formatters.percent(row.progress.progress),
                Formatters.peso(row.earnedValue),
              ],
          ],
        ),
        PdfTable(
          title: 'Variation Orders',
          headers: const ['VO No.', 'Type', 'Status', 'Days', 'Amount'],
          numeric: const {3, 4},
          empty: 'No variation orders.',
          rows: [
            for (final v in variationOrders)
              [
                v.voNo,
                v.type.label,
                v.status.label,
                '${v.daysImpact >= 0 ? '+${v.daysImpact}' : v.daysImpact}d',
                Formatters.peso(v.amount),
              ],
          ],
        ),
        PdfTable(
          title: 'Site Issues & Delays ($periodSummaryLabel)',
          headers: const ['Date', 'Type', 'Reason', 'Description', 'Days Lost'],
          numeric: const {4},
          empty: 'No site issues recorded in this period.',
          rows: [
            for (final row in issues)
              [
                Formatters.date(row.reportDate),
                row.issue.type.label,
                row.issue.reason.label,
                row.issue.description,
                Formatters.number(row.issue.daysLost),
              ],
          ],
        ),
      ],
      signatures: const ['Prepared by (Project Manager)', 'Noted by'],
    );
  }
}
