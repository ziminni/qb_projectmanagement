import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../core/di/service_locator.dart';
import '../core/theme/app_motion.dart';
import '../core/layout/app_shell.dart';
import '../core/layout/project_detail_shell.dart';
import '../core/layout/project_tabs.dart';
import '../core/layout/role_navigation.dart';
import '../data/services/approval_inbox.dart';
import '../data/services/session_service.dart';
import '../features/auth/views/choose_role_page.dart';
import '../features/auth/views/module_settings_page.dart';
import '../features/landing/views/landing_page.dart';
import '../features/auth/views/profile_page.dart';
import '../features/reports/views/reports_page.dart';
import '../features/schedule/views/import_export_page.dart';
import '../features/schedule/views/planned_materials_page.dart';
import '../features/schedule/views/schedule_categories_page.dart';
import '../features/schedule/views/schedule_gantt_page.dart';
import '../features/schedule/views/schedule_projects_page.dart';
import '../features/schedule/views/schedule_verification_page.dart';
import '../features/billing/views/accountant_dashboard_page.dart';
import '../features/billing/views/billing_detail_page.dart';
import '../features/billing/views/billing_form_page.dart';
import '../features/billing/views/billings_page.dart';
import '../features/billing/views/expense_reports_page.dart';
import '../features/billing/views/project_financials_page.dart';
import '../features/billing/views/retention_page.dart';
import '../features/billing/views/variation_order_detail_page.dart';
import '../features/billing/views/variation_order_form_page.dart';
import '../features/billing/views/variation_orders_page.dart';
import '../features/client_portal/views/client_billing_detail_page.dart';
import '../features/client_portal/views/client_billings_page.dart';
import '../features/client_portal/views/client_photos_page.dart';
import '../features/client_portal/views/client_progress_page.dart';
import '../features/client_portal/views/client_projects_page.dart';
import '../features/client_portal/views/client_variation_order_detail_page.dart';
import '../features/client_portal/views/client_variation_orders_page.dart';
import '../features/daily_reports/views/daily_report_detail_page.dart';
import '../features/daily_reports/views/daily_report_form_page.dart';
import '../features/daily_reports/views/daily_reports_page.dart';
import '../features/dashboard/views/approvals_page.dart';
import '../features/dashboard/views/dashboard_page.dart';
import '../features/dashboard/views/notifications_page.dart';
import '../features/documents/views/project_documents_page.dart';
import '../features/labor/views/attendance_page.dart';
import '../features/labor/views/payroll_period_detail_page.dart';
import '../features/labor/views/payroll_periods_page.dart';
import '../features/labor/views/project_labor_page.dart';
import '../features/labor/views/project_laborers_page.dart';
import '../features/labor/views/workers_page.dart';
import '../features/procurement/views/deliveries_page.dart';
import '../features/procurement/views/delivery_confirm_page.dart';
import '../features/procurement/views/material_request_detail_page.dart';
import '../features/procurement/views/material_request_form_page.dart';
import '../features/procurement/views/material_requests_page.dart';
import '../features/procurement/views/payables_page.dart';
import '../features/procurement/views/project_equipment_page.dart';
import '../features/procurement/views/project_materials_page.dart';
import '../data/models/material_source.dart';
import '../features/procurement/views/material_order_page.dart';
import '../features/procurement/views/purchase_order_detail_page.dart';
import '../features/procurement/views/purchase_orders_page.dart';
import '../features/procurement/views/site_inventory_page.dart';
import '../features/procurement/views/suppliers_page.dart';
import '../features/projects/views/project_form_page.dart';
import '../features/projects/views/project_overview_page.dart';
import '../features/projects/views/projects_page.dart';
import '../features/user_management/views/admin_overview_page.dart';
import '../features/user_management/views/equipment_master_list_page.dart';
import '../features/user_management/views/audit_log_page.dart';
import '../features/user_management/views/settings_page.dart';
import '../features/user_management/views/system_backups_page.dart';
import '../features/user_management/views/system_health_page.dart';
import '../features/user_management/views/system_security_page.dart';
import '../features/user_management/views/user_detail_page.dart';
import '../features/user_management/views/user_form_page.dart';
import '../features/user_management/views/users_page.dart';

abstract final class AppRoutes {
  static const landing = '/';
  static const chooseRole = '/choose-role';
  static const notifications = '/notifications';
  static const profile = '/profile';

  static const adminOverview = '/admin/overview';
  static const adminUsers = '/admin/users';
  static const adminUserNew = '/admin/users/new';
  static String adminUsersWithRole(String role) => '$adminUsers?role=$role';
  static String adminOverviewTab(String tab) => '$adminOverview?tab=$tab';
  static String adminUser(int userId) => '$adminUsers/$userId';
  static String adminUserEdit(int userId) => '$adminUsers/$userId/edit';

  /// Add user, opened as a portal login for client [clientId].
  static String adminUserNewForClient(int clientId) =>
      '$adminUserNew?client=$clientId';
  static const adminSettings = '/admin/settings';
  static String adminSettingsSection(String section) =>
      '$adminSettings?section=$section';
  static const settings = '/settings';
  static String settingsSection(String section) => '$settings?section=$section';

  /// Company details live in Settings.
  static const adminCompany = '$adminSettings?section=profile';
  static const adminLicenses = '$adminSettings?section=licenses';
  static const adminSecurity = '/admin/security';
  static const adminBackups = '/admin/backups';
  static const adminHealth = '/admin/health';
  static const adminEquipment = '/admin/equipment';

  /// Old links (e.g. in saved notifications) and where they now live.
  static const legacy = {
    '/admin/company': adminCompany,
    '/admin/roles': adminUsers,
  };
  static const adminAuditLog = '/admin/audit-log';

  static const dashboard = '/dashboard';
  static const approvals = '/approvals';

  static const projects = '/projects';
  static const projectNew = '/projects/new';
  static String projectEdit(int projectId) => '$projects/$projectId/edit';
  static String projectTab(int projectId, ProjectTab tab) =>
      '$projects/$projectId/${tab.segment}';

  static const schedule = '/schedule';
  static const todoVerification = '/todo-verification';

  static const dailyReports = '/daily-reports';
  static const dailyReportNew = '/daily-reports/new';
  static String dailyReport(int id) => '$dailyReports/$id';
  static String dailyReportEdit(int id) => '$dailyReports/$id/edit';

  static const materialRequests = '/material-requests';
  static const materialRequestNew = '/material-requests/new';
  static String materialRequest(int id) => '$materialRequests/$id';
  static String materialRequestOrder(int id) => '$materialRequests/$id/order';
  static String materialRequestBuy(int id) => '$materialRequests/$id/buy';
  static const requestQueue = '/purchasing/requests';
  static const purchaseOrders = '/purchase-orders';
  static String purchaseOrder(int id) => '$purchaseOrders/$id';
  static const suppliers = '/suppliers';
  static const deliveries = '/deliveries';
  static String deliveryConfirm(int purchaseOrderId) =>
      '$deliveries/confirm/$purchaseOrderId';
  static const siteInventory = '/site-inventory';
  static const payables = '/payables';

  static const attendance = '/attendance';
  static const workers = '/workers';
  static const payroll = '/payroll';
  static String payrollPeriod(int id) => '$payroll/$id';

  static const accountantDashboard = '/accountant/dashboard';
  static const billings = '/billings';
  static const billingNew = '/billings/new';
  static String billing(int id) => '$billings/$id';
  static const variationOrders = '/variation-orders';
  static const variationOrderNew = '/variation-orders/new';
  static String variationOrder(int id) => '$variationOrders/$id';
  static const importExport = '/import-export';
  static const reports = '/reports';
  static const retention = '/retention';
  static const expenseReports = '/expense-reports';

  static const clientProjects = '/client/projects';
  static const clientProgress = '/client/progress';
  static String clientProgressFor(int projectId) =>
      '$clientProgress/$projectId';
  static const clientPhotos = '/client/photos';
  static const clientBillings = '/client/billings';
  static String clientBilling(int id) => '$clientBillings/$id';
  static const clientVariationOrders = '/client/variation-orders';
  static String clientVariationOrder(int id) => '$clientVariationOrders/$id';
}

/// Reads an integer path parameter.
int _id(GoRouterState state, String name) =>
    int.parse(state.pathParameters[name]!);

/// Reads an optional integer query parameter, e.g. `?projectId=1`.
int? _queryId(GoRouterState state, String name) =>
    int.tryParse(state.uri.queryParameters[name] ?? '');

/// Every page fades in with [AppMotion.fadeThrough]. Inside the app shell
/// only the content area animates; the sidebar and app bar stay put.
GoRoute _route(String path, Widget Function(GoRouterState state) page) =>
    GoRoute(
      path: path,
      pageBuilder: (context, state) =>
          AppMotion.goPage(key: state.pageKey, child: page(state)),
    );

/// Pages for each project detail tab.
final _projectTabPages = <ProjectTab, Widget Function(int projectId)>{
  ProjectTab.overview: (id) => ProjectOverviewPage(projectId: id),
  ProjectTab.schedule: (id) => ScheduleCategoriesPage(projectId: id),
  ProjectTab.gantt: (id) => ScheduleGanttPage(projectId: id),
  ProjectTab.dailyReports: (id) => DailyReportsPage(projectId: id),
  ProjectTab.plannedMaterials: (id) => PlannedMaterialsPage(projectId: id),
  ProjectTab.materials: (id) => ProjectMaterialsPage(projectId: id),
  ProjectTab.equipment: (id) => ProjectEquipmentPage(projectId: id),
  ProjectTab.laborers: (id) => ProjectLaborersPage(projectId: id),
  ProjectTab.labor: (id) => ProjectLaborPage(projectId: id),
  ProjectTab.financials: (id) => ProjectFinancialsPage(projectId: id),
  ProjectTab.documents: (id) => ProjectDocumentsPage(projectId: id),
};

/// Project detail: a nested shell with one route per tab.
final _projectDetailRoutes = ShellRoute(
  // Keyed by project: opening a project fades it in once, then only the
  // tab content animates as tabs change.
  pageBuilder: (context, state, child) {
    final tab = ProjectTab.fromSegment(state.uri.pathSegments[2])!;
    final id = _id(state, 'projectId');
    return AppMotion.goPage(
      key: ValueKey('project-$id'),
      child: ProjectDetailShell(projectId: id, tab: tab, child: child),
    );
  },
  routes: [
    for (final tab in ProjectTab.values)
      _route('${AppRoutes.projects}/:projectId/${tab.segment}', (state) {
        final id = _id(state, 'projectId');
        return _projectTabPages[tab]!(id);
      }),
  ],
);

/// Feature routes. They are flat siblings, not nested, so returning to a list
/// rebuilds it with fresh data.
final _featureRoutes = <GoRoute>[
  // auth
  _route(AppRoutes.profile, (_) => const ProfilePage()),
  _route(
    AppRoutes.settings,
    (state) =>
        ModuleSettingsPage(section: state.uri.queryParameters['section']),
  ),
  // user_management
  _route(
    AppRoutes.adminOverview,
    (state) => AdminOverviewPage(
      key: ValueKey(state.uri.query),
      tab: state.uri.queryParameters['tab'],
    ),
  ),
  _route(
    AppRoutes.adminUsers,
    (state) => UsersPage(
      key: ValueKey(state.uri.query),
      initialRole: state.uri.queryParameters['role'],
    ),
  ),
  _route(
    AppRoutes.adminUserNew,
    (state) => UserFormPage(
      key: ValueKey(state.uri.query),
      clientId: int.tryParse(state.uri.queryParameters['client'] ?? ''),
    ),
  ),
  _route(
    '${AppRoutes.adminUsers}/:userId',
    (state) => UserDetailPage(
      key: ValueKey(state.pathParameters['userId']),
      userId: _id(state, 'userId'),
    ),
  ),
  _route(
    '${AppRoutes.adminUsers}/:userId/edit',
    (state) => UserFormPage(
      key: ValueKey('edit-${state.pathParameters['userId']}'),
      userId: _id(state, 'userId'),
    ),
  ),
  _route(
    AppRoutes.adminSettings,
    (state) => SettingsPage(section: state.uri.queryParameters['section']),
  ),
  _route(AppRoutes.adminAuditLog, (_) => const AuditLogPage()),
  _route(AppRoutes.adminSecurity, (_) => const SystemSecurityPage()),
  _route(AppRoutes.adminBackups, (_) => const SystemBackupsPage()),
  _route(AppRoutes.adminHealth, (_) => const SystemHealthPage()),
  _route(AppRoutes.adminEquipment, (_) => const EquipmentMasterListPage()),
  // client_portal
  _route(AppRoutes.clientProjects, (_) => const ClientProjectsPage()),
  _route(AppRoutes.clientProgress, (_) => const ClientProgressPage()),
  _route(
    '${AppRoutes.clientProgress}/:projectId',
    (state) => ClientProgressPage(projectId: _id(state, 'projectId')),
  ),
  _route(AppRoutes.clientPhotos, (_) => const ClientPhotosPage()),
  _route(AppRoutes.clientBillings, (_) => const ClientBillingsPage()),
  _route(
    '${AppRoutes.clientBillings}/:billingId',
    (state) => ClientBillingDetailPage(billingId: _id(state, 'billingId')),
  ),
  _route(
    AppRoutes.clientVariationOrders,
    (_) => const ClientVariationOrdersPage(),
  ),
  _route(
    '${AppRoutes.clientVariationOrders}/:voId',
    (state) => ClientVariationOrderDetailPage(voId: _id(state, 'voId')),
  ),
  // dashboard
  _route(AppRoutes.dashboard, (_) => const DashboardPage()),
  _route(
    AppRoutes.approvals,
    (state) => ApprovalsPage(
      initialKind: ApprovalKind.values
          .where((k) => k.name == state.uri.queryParameters['kind'])
          .firstOrNull,
    ),
  ),
  _route(AppRoutes.notifications, (_) => const NotificationsPage()),
  // projects
  _route(AppRoutes.projects, (_) => const ProjectsPage()),
  _route(AppRoutes.projectNew, (_) => const ProjectFormPage()),
  _route(
    '${AppRoutes.projects}/:projectId/edit',
    (state) => ProjectFormPage(projectId: _id(state, 'projectId')),
  ),
  GoRoute(
    path: '${AppRoutes.projects}/:projectId',
    redirect: (context, state) =>
        AppRoutes.projectTab(_id(state, 'projectId'), ProjectTab.overview),
  ),
  // daily_reports
  _route(AppRoutes.dailyReports, (_) => const DailyReportsPage()),
  _route(
    AppRoutes.dailyReportNew,
    (state) => DailyReportFormPage(projectId: _queryId(state, 'projectId')),
  ),
  _route(
    '${AppRoutes.dailyReports}/:reportId',
    (state) => DailyReportDetailPage(reportId: _id(state, 'reportId')),
  ),
  _route(
    '${AppRoutes.dailyReports}/:reportId/edit',
    (state) => DailyReportFormPage(reportId: _id(state, 'reportId')),
  ),
  // procurement
  _route(AppRoutes.materialRequests, (_) => const MaterialRequestsPage()),
  _route(
    AppRoutes.materialRequestNew,
    (state) => MaterialRequestFormPage(projectId: _queryId(state, 'projectId')),
  ),
  _route(
    '${AppRoutes.materialRequests}/:requestId',
    (state) => MaterialRequestDetailPage(requestId: _id(state, 'requestId')),
  ),
  _route(
    '${AppRoutes.materialRequests}/:requestId/order',
    (state) => MaterialOrderPage(
      requestId: _id(state, 'requestId'),
      source: MaterialSource.ownStore,
    ),
  ),
  _route(
    '${AppRoutes.materialRequests}/:requestId/buy',
    (state) => MaterialOrderPage(
      requestId: _id(state, 'requestId'),
      source: MaterialSource.external,
    ),
  ),
  _route(
    AppRoutes.requestQueue,
    (_) => const MaterialRequestsPage(queue: true),
  ),
  _route(AppRoutes.purchaseOrders, (_) => const PurchaseOrdersPage()),
  _route(
    '${AppRoutes.purchaseOrders}/:orderId',
    (state) => PurchaseOrderDetailPage(orderId: _id(state, 'orderId')),
  ),
  _route(AppRoutes.suppliers, (_) => const SuppliersPage()),
  _route(AppRoutes.deliveries, (_) => const DeliveriesPage()),
  _route(
    '${AppRoutes.deliveries}/confirm/:orderId',
    (state) => DeliveryConfirmPage(orderId: _id(state, 'orderId')),
  ),
  _route(AppRoutes.siteInventory, (_) => const SiteInventoryPage()),
  _route(AppRoutes.payables, (_) => const PayablesPage()),
  // billing
  _route(AppRoutes.accountantDashboard, (_) => const AccountantDashboardPage()),
  _route(AppRoutes.billings, (_) => const BillingsPage()),
  _route(
    AppRoutes.billingNew,
    (state) => BillingFormPage(projectId: _queryId(state, 'projectId')),
  ),
  _route(
    '${AppRoutes.billings}/:billingId',
    (state) => BillingDetailPage(billingId: _id(state, 'billingId')),
  ),
  _route(AppRoutes.variationOrders, (_) => const VariationOrdersPage()),
  _route(AppRoutes.importExport, (_) => const ImportExportPage()),
  _route(AppRoutes.reports, (_) => const ReportsPage()),
  _route(
    AppRoutes.variationOrderNew,
    (state) => VariationOrderFormPage(projectId: _queryId(state, 'projectId')),
  ),
  _route(
    '${AppRoutes.variationOrders}/:voId',
    (state) => VariationOrderDetailPage(voId: _id(state, 'voId')),
  ),
  _route(
    '${AppRoutes.variationOrders}/:voId/edit',
    (state) => VariationOrderFormPage(voId: _id(state, 'voId')),
  ),
  _route(AppRoutes.retention, (_) => const RetentionPage()),
  _route(AppRoutes.expenseReports, (_) => const ExpenseReportsPage()),
  // labor
  _route(
    AppRoutes.attendance,
    (state) => AttendancePage(projectId: _queryId(state, 'projectId')),
  ),
  _route(AppRoutes.workers, (_) => const WorkersPage()),
  _route(AppRoutes.payroll, (_) => const PayrollPeriodsPage()),
  _route(
    '${AppRoutes.payroll}/:periodId',
    (state) => PayrollPeriodDetailPage(periodId: _id(state, 'periodId')),
  ),
  // schedule
  _route(AppRoutes.schedule, (_) => const ScheduleProjectsPage()),
  _route(AppRoutes.todoVerification, (_) => const ScheduleVerificationPage()),
];

GoRouter createRouter() {
  final session = getIt<SessionService>();
  return GoRouter(
    initialLocation: AppRoutes.landing,
    refreshListenable: session,
    redirect: (context, state) {
      final location = state.uri.path;
      final moved = AppRoutes.legacy[location];
      if (moved != null) return moved;
      final public = location == AppRoutes.landing;
      final role = session.activeRole;
      if (!session.isSignedIn || role == null) {
        return public ? null : AppRoutes.landing;
      }
      if (session.user?.mustChangePassword == true) {
        return public ? null : AppRoutes.landing;
      }
      if (public) return RoleNavigation.homeFor(role);
      if (location == AppRoutes.chooseRole) return null;
      if (!RoleNavigation.allows(role, location)) {
        return RoleNavigation.homeFor(role);
      }
      return null;
    },
    routes: [
      _route(AppRoutes.landing, (_) => const LandingPage()),
      _route(AppRoutes.chooseRole, (_) => const ChooseRolePage()),
      ShellRoute(
        // One stable key, so the shell animates in once on sign-in and then
        // stays put while its pages change.
        pageBuilder: (context, state, child) => AppMotion.goPage(
          key: const ValueKey('app-shell'),
          child: AppShell(location: state.uri.path, child: child),
        ),
        routes: [..._featureRoutes, _projectDetailRoutes],
      ),
    ],
  );
}
