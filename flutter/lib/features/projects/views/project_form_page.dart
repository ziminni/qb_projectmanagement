import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/layout/project_tabs.dart';
import '../../../core/platform/desktop_files.dart';
import '../../../core/utils/app_messages.dart';
import '../../../core/utils/input_parsers.dart';
import '../../../core/utils/page_padding.dart';
import '../../../data/models/planned_material.dart';
import '../../../data/services/project_rules.dart';
import '../../../routes/routes.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_page_header.dart';
import '../viewmodels/project_form_viewmodel.dart';
import '../widgets/projects_budget_step.dart';
import '../widgets/projects_details_step.dart';
import '../widgets/projects_location_step.dart';
import '../widgets/projects_review_step.dart';
import '../widgets/projects_wizard_steps.dart';

/// Creates or edits a project in four steps: details, location, budget and
/// review. Creating sends the request to the client.
class ProjectFormPage extends StatefulWidget {
  const ProjectFormPage({super.key, this.projectId});

  final int? projectId;

  @override
  State<ProjectFormPage> createState() => _ProjectFormPageState();
}

class _ProjectFormPageState extends State<ProjectFormPage> {
  static const _steps = <WizardStep>[
    (
      title: 'Project details',
      subtitle: 'Name, client, foreman and dates',
      icon: Icons.description_outlined,
    ),
    (
      title: 'Location',
      subtitle: 'Address and map pin',
      icon: Icons.place_outlined,
    ),
    (
      title: 'Budget',
      subtitle: 'Contract terms and categories',
      icon: Icons.payments_outlined,
    ),
    (
      title: 'Review',
      subtitle: 'Check and send',
      icon: Icons.fact_check_outlined,
    ),
  ];

  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _location = TextEditingController();
  final _contract = TextEditingController();
  final _downPayment = TextEditingController();
  final _retention = TextEditingController();
  final _categories = <ProjectsCategoryDraft>[];
  int _step = 0;
  DateTime? _start;
  DateTime? _end;
  int? _clientId;
  int? _siteEngineerId;
  LatLng? _pin;
  String? _dateError;
  String? _barChartFileName;
  Uint8List? _barChartBytes;
  ItemsExcelPreview? _barChartPreview;
  String? _barChartSheet;
  bool _barChartLoading = false;
  String? _barChartError;

  late final _vm = ProjectFormViewModel(
    projectId: widget.projectId,
    session: getIt(),
    projects: getIt(),
    clients: getIt(),
    company: getIt(),
    users: getIt(),
    schedule: getIt(),
  );

  @override
  void initState() {
    super.initState();
    _vm.load().then((_) {
      if (!mounted) return;
      final p = _vm.project;
      final s = _vm.settings;
      setState(() {
        if (p != null) {
          _code.text = p.code;
          _name.text = p.name;
          _location.text = p.location;
          _contract.text = InputParsers.amountText(p.contractAmount);
          _downPayment.text = InputParsers.amountText(p.downPaymentPct);
          _retention.text = InputParsers.amountText(p.retentionPct);
          _start = p.startDate;
          _end = p.targetEndDate;
          _clientId = p.clientId;
          if (p.hasPin) _pin = LatLng(p.latitude!, p.longitude!);
        } else {
          if (_code.text.isEmpty && _vm.suggestedCode != null) {
            _code.text = _vm.suggestedCode!;
          }
          if (s != null) {
            _downPayment.text = InputParsers.amountText(
              s.defaultDownPaymentPct,
            );
            _retention.text = InputParsers.amountText(s.defaultRetentionPct);
          }
        }
      });
    });
  }

  @override
  void dispose() {
    for (final c in [
      _code,
      _name,
      _location,
      _contract,
      _downPayment,
      _retention,
    ]) {
      c.dispose();
    }
    for (final d in _categories) {
      d.dispose();
    }
    _vm.dispose();
    super.dispose();
  }

  Future<void> _pick(bool start) async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
      initialDate: (start ? _start : _end) ?? _start ?? DateTime.now(),
    );
    if (picked == null) return;
    setState(() {
      if (start) {
        _start = picked;
      } else {
        _end = picked;
      }
      _dateError = null;
    });
    if (start && _barChartBytes != null && _barChartFileName != null) {
      await _loadBarChartPreview(
        fileName: _barChartFileName!,
        bytes: _barChartBytes!,
        startDate: picked,
        sheetName: _barChartSheet,
      );
    }
  }

  Future<void> _pickBarChart() async {
    final start = _start;
    if (start == null) return;
    setState(() {
      _barChartError = null;
      _barChartLoading = true;
    });
    try {
      final picked = await pickSpreadsheetFile();
      if (picked == null) {
        if (mounted) setState(() => _barChartLoading = false);
        return;
      }
      await _loadBarChartPreview(
        fileName: picked.name,
        bytes: picked.bytes,
        startDate: start,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _barChartError = '$e';
        _barChartLoading = false;
      });
    }
  }

  Future<void> _switchBarChartSheet(String sheet) async {
    if (_start == null ||
        _barChartBytes == null ||
        _barChartFileName == null ||
        sheet == _barChartSheet) {
      return;
    }
    await _loadBarChartPreview(
      fileName: _barChartFileName!,
      bytes: _barChartBytes!,
      startDate: _start!,
      sheetName: sheet,
    );
  }

  Future<void> _loadBarChartPreview({
    required String fileName,
    required Uint8List bytes,
    required DateTime startDate,
    String? sheetName,
  }) async {
    setState(() {
      _barChartError = null;
      _barChartLoading = true;
    });
    try {
      final preview = await _vm.previewBarChart(
        fileName: fileName,
        bytes: bytes,
        startDate: startDate,
        sheetName: sheetName,
      );
      if (!mounted) return;
      setState(() {
        _barChartFileName = fileName;
        _barChartBytes = bytes;
        _barChartPreview = preview;
        _barChartSheet = preview.sheet;
        _barChartLoading = false;
        if (preview.targetEndDate != null) {
          _end = preview.targetEndDate;
          _dateError = null;
        }
        if (preview.totalBudget != null && preview.totalBudget! > 0) {
          _contract.text = InputParsers.amountText(preview.totalBudget!);
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _barChartError = '$e';
        _barChartLoading = false;
      });
    }
  }

  void _clearBarChart() {
    setState(() {
      _barChartFileName = null;
      _barChartBytes = null;
      _barChartPreview = null;
      _barChartSheet = null;
      _barChartError = null;
    });
  }

  List<(String, double)> get _categoryValues => [
    for (final d in _categories) (d.name.text.trim(), d.value),
  ];

  /// Checks the current step; returns false and shows why when it is not
  /// complete.
  bool _validateStep() {
    var ok = _formKey.currentState!.validate();
    if (_step == 0) {
      final dateError = _vm.isNew && _start != null && _end == null
          ? 'Import the Bar Chart (.xlsx) below to auto-fill the target end date.'
          : ProjectRules.validateDates(_start, _end);
      setState(() => _dateError = dateError);
      ok = ok && dateError == null;
    }
    if (ok && _step == 2 && _vm.isNew && _barChartPreview == null) {
      final error = _vm.validateCategories(
        InputParsers.amount(_contract.text) ?? 0,
        _categoryValues,
      );
      if (error != null) {
        showAppMessage(context, error);
        return false;
      }
    }
    return ok;
  }

  void _next() {
    if (!_validateStep()) return;
    setState(() => _step++);
  }

  Future<void> _save() async {
    final ok = await reportAction(
      context,
      _vm.save(
        code: _code.text,
        name: _name.text,
        location: _location.text,
        latitude: _pin?.latitude,
        longitude: _pin?.longitude,
        clientId: _clientId,
        contractAmount: InputParsers.amount(_contract.text) ?? 0,
        downPaymentPct: InputParsers.amount(_downPayment.text) ?? 0,
        retentionPct: InputParsers.amount(_retention.text) ?? 0,
        startDate: _start!,
        targetEndDate: _end!,
        siteEngineerId: _siteEngineerId,
        categories: _vm.isNew && _barChartPreview == null
            ? _categoryValues
            : const [],
        barChartFileName: _barChartFileName,
        barChartBytes: _barChartBytes,
        barChartSheet: _barChartSheet,
      ),
      success: _vm.isNew
          ? 'Project created and sent to the client.'
          : 'Project saved.',
    );
    if (ok && mounted) {
      context.go(AppRoutes.projectTab(_vm.savedId!, ProjectTab.overview));
    }
  }

  Widget _stepBody(ProjectFormViewModel vm) => switch (_step) {
    0 => ProjectsDetailsStep(
      code: _code,
      name: _name,
      isNew: vm.isNew,
      clients: vm.clients,
      clientId: _clientId,
      onClient: (v) => setState(() => _clientId = v),
      validateClient: vm.validateClient,
      siteEngineers: vm.siteEngineers,
      siteEngineerId: _siteEngineerId,
      onSiteEngineer: (v) => setState(() => _siteEngineerId = v),
      start: _start,
      end: _end,
      dateError: _dateError,
      onPickStart: () => _pick(true),
      onPickEnd: () => _pick(false),
      barChartFileName: _barChartFileName,
      barChartPreview: _barChartPreview,
      barChartSheet: _barChartSheet,
      barChartLoading: _barChartLoading,
      barChartError: _barChartError,
      onPickBarChart: vm.isNew ? _pickBarChart : null,
      onSwitchBarChartSheet: _switchBarChartSheet,
      onClearBarChart: _clearBarChart,
    ),
    1 => ProjectsLocationStep(
      location: _location,
      pin: _pin,
      onPick: (p) => setState(() => _pin = p),
      onClear: () => setState(() => _pin = null),
    ),
    2 => ProjectsBudgetStep(
      contract: _contract,
      downPayment: _downPayment,
      retention: _retention,
      contractLocked: vm.contractLocked,
      categories: vm.isNew ? _categories : null,
      barChartPreview: _barChartPreview,
      onAddCategory: (name) =>
          setState(() => _categories.add(ProjectsCategoryDraft(name))),
      onRemoveCategory: (i) =>
          setState(() => _categories.removeAt(i).dispose()),
      onChanged: () => setState(() {}),
    ),
    _ => ProjectsReviewStep(
      isNew: vm.isNew,
      code: _code.text,
      name: _name.text,
      clientName: vm.clientName(_clientId),
      siteEngineerName: vm.siteEngineerName(_siteEngineerId),
      start: _start!,
      end: _end!,
      location: _location.text,
      pin: _pin,
      contract: InputParsers.amount(_contract.text) ?? 0,
      downPaymentPct: InputParsers.amount(_downPayment.text) ?? 0,
      retentionPct: InputParsers.amount(_retention.text) ?? 0,
      categories: _categoryValues,
      barChartPreview: _barChartPreview,
      onEdit: (i) => setState(() => _step = i),
    ),
  };

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _vm,
      child: Consumer<ProjectFormViewModel>(
        builder: (context, vm, _) {
          if (vm.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (vm.error != null) return AppEmptyState(message: vm.error!);
          final last = _step == _steps.length - 1;
          final step = _steps[_step];
          final theme = ShadTheme.of(context);

          return Form(
            key: _formKey,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= _wideForm;
                final content = ShadCard(
                  padding: EdgeInsets.all(
                    wide ? AppSpacing.xxl + AppSpacing.sm : AppSpacing.xl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(step.title, style: theme.textTheme.h4),
                      const SizedBox(height: AppSpacing.xs),
                      Text(step.subtitle, style: theme.textTheme.muted),
                      const ShadSeparator.horizontal(
                        margin: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                      ),
                      _stepBody(vm),
                    ],
                  ),
                );

                return Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: pagePadding(
                          context,
                        ).copyWith(top: AppSpacing.xl),
                        children: [
                          _FormColumn(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AppPageHeader(
                                  title: vm.isNew
                                      ? 'New project'
                                      : 'Edit ${vm.project!.code}',
                                  subtitle:
                                      'Step ${_step + 1} of ${_steps.length} · '
                                      '${step.title}',
                                ),
                                ProjectsWizardSteps(
                                  steps: _steps,
                                  current: _step,
                                  compact: !wide,
                                  onTap: (i) => setState(() => _step = i),
                                ),
                                const SizedBox(height: AppSpacing.xl),
                                content,
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    _WizardBar(
                      wide: wide,
                      hint: last && vm.isNew
                          ? 'The client gets the request first.'
                          : null,
                      back: _step > 0 ? () => setState(() => _step--) : null,
                      cancel: () => context.go(
                        vm.isNew
                            ? AppRoutes.projects
                            : AppRoutes.projectTab(
                                widget.projectId!,
                                ProjectTab.overview,
                              ),
                      ),
                      primary: !last
                          ? ShadButton(
                              onPressed: _next,
                              trailing: const Icon(
                                LucideIcons.arrowRight,
                                size: 16,
                              ),
                              child: Text(
                                'Next: ${_steps[_step + 1].title}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            )
                          : ShadButton(
                              enabled: !vm.isBusy,
                              onPressed: _save,
                              leading: Icon(
                                vm.isNew ? LucideIcons.send : LucideIcons.save,
                                size: 16,
                              ),
                              child: Text(
                                vm.isNew
                                    ? 'Create and send request'
                                    : 'Save changes',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// Width at which the wizard shows step titles and roomier padding.
const double _wideForm = 760;

/// Forms read best in a narrow column: cap the wizard at a comfortable
/// measure and centre it on large desktop windows.
const double _formMaxWidth = 820;

class _FormColumn extends StatelessWidget {
  const _FormColumn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _formMaxWidth),
      child: child,
    ),
  );
}

/// Pinned footer: Back on the leading edge, Cancel and the primary action
/// on the trailing edge, aligned to the form column above.
class _WizardBar extends StatelessWidget {
  const _WizardBar({
    required this.wide,
    required this.hint,
    required this.back,
    required this.cancel,
    required this.primary,
  });

  final bool wide;
  final String? hint;
  final VoidCallback? back;
  final VoidCallback cancel;
  final Widget primary;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final cs = theme.colorScheme;
    final hintText = hint == null
        ? null
        : Text(hint!, style: theme.textTheme.muted.copyWith(fontSize: 13));

    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.background,
        border: Border(top: BorderSide(color: cs.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: _FormColumn(
            child: wide
                ? Row(
                    children: [
                      if (back != null)
                        ShadButton.outline(
                          onPressed: back,
                          leading: const Icon(LucideIcons.arrowLeft, size: 16),
                          child: const Text('Back'),
                        ),
                      Expanded(
                        child: hintText == null
                            ? const SizedBox.shrink()
                            : Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.lg,
                                ),
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: hintText,
                                ),
                              ),
                      ),
                      ShadButton.ghost(
                        onPressed: cancel,
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      primary,
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (hintText != null) ...[
                        hintText,
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      Row(
                        children: [
                          ShadButton.ghost(
                            onPressed: cancel,
                            child: const Text('Cancel'),
                          ),
                          const Spacer(),
                          if (back != null) ...[
                            ShadIconButton.outline(
                              onPressed: back,
                              icon: const Icon(LucideIcons.arrowLeft, size: 16),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                          ],
                          Flexible(child: primary),
                        ],
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
