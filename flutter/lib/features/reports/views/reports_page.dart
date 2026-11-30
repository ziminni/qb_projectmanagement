import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radii.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/layout/project_tabs.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/daily_report.dart';
import '../../../data/models/payroll_period.dart';
import '../../../data/models/project.dart';
import '../../../data/services/progress_calculator.dart';
import '../../../routes/routes.dart';
import '../../../shared/widgets/app_billing_status_chip.dart';
import '../../../shared/widgets/app_budget_bar.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_figure.dart';
import '../../../shared/widgets/app_pdf_button.dart';
import '../../../shared/widgets/app_progress_bar.dart';
import '../../../shared/widgets/app_project_status_chip.dart';
import '../../../shared/widgets/app_s_curve_chart.dart';
import '../../../shared/widgets/app_section_card.dart';
import '../../../shared/widgets/app_status_chip.dart';
import '../../../shared/widgets/app_vo_status_chip.dart';
import '../viewmodels/reports_viewmodel.dart';

/// Project Manager's single-project executive Reports dashboard.
class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ReportsViewModel(
        session: getIt(),
        projects: getIt(),
        clients: getIt(),
        schedule: getIt(),
        billing: getIt(),
        procurement: getIt(),
        dailyReports: getIt(),
        labor: getIt(),
        costService: getIt(),
      )..load(),
      child: const _ReportsDashboardBody(),
    );
  }
}

class _ReportsDashboardBody extends StatefulWidget {
  const _ReportsDashboardBody();

  @override
  State<_ReportsDashboardBody> createState() => _ReportsDashboardBodyState();
}

class _ReportsDashboardBodyState extends State<_ReportsDashboardBody> {
  bool _flaggedItemsOnly = false;

  Future<void> _pickCustomRange(ReportsViewModel vm) async {
    final now = DateTime.now();
    final initial =
        vm.customRange ??
        DateTimeRange(start: now.subtract(const Duration(days: 29)), end: now);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 5, 12, 31),
      initialDateRange: initial,
    );
    if (picked != null && mounted) {
      await vm.setPeriod(ReportPeriod.custom, custom: picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportsViewModel>();

    if (vm.isLoading && vm.project == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (vm.error != null && vm.project == null) {
      return AppEmptyState(message: vm.error!);
    }
    if (vm.projects.isEmpty || vm.project == null || vm.progress == null) {
      return const AppEmptyState(
        icon: Icons.assessment_outlined,
        message: 'No projects available to report on yet.',
      );
    }

    const gap = SizedBox(height: AppSpacing.lg);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= AppSpacing.wideBreakpoint;
        final horizontalPad = wide ? AppSpacing.xl : AppSpacing.lg;

        return ListView(
          padding: EdgeInsets.fromLTRB(
            horizontalPad,
            AppSpacing.lg,
            horizontalPad,
            AppSpacing.xxl,
          ),
          children: [
            _ControlHeaderCard(
              vm: vm,
              onPickCustomRange: () => _pickCustomRange(vm),
            ),
            if (vm.isLoading)
              const Padding(
                padding: EdgeInsets.only(top: AppSpacing.sm),
                child: LinearProgressIndicator(minHeight: 2),
              ),
            gap,
            _ExecutiveKpiGrid(vm: vm),
            gap,
            _EqualHeightPair(
              left: (stretch) => _ScheduleSCurveCard(vm: vm, stretch: stretch),
              right: (stretch) =>
                  _DupaCostVarianceCard(vm: vm, stretch: stretch),
            ),
            gap,
            _ItemsOfWorkTableCard(
              vm: vm,
              flaggedOnly: _flaggedItemsOnly,
              onToggleFlagged: (v) => setState(() => _flaggedItemsOnly = v),
            ),
            gap,
            _EqualHeightPair(
              left: (stretch) => _BillingAndVoCard(vm: vm, stretch: stretch),
              right: (stretch) =>
                  _MaterialsProcurementCard(vm: vm, stretch: stretch),
            ),
            gap,
            _EqualHeightPair(
              left: (stretch) => _SiteOperationsCard(vm: vm, stretch: stretch),
              right: (stretch) =>
                  _SiteIssuesAndVerificationCard(vm: vm, stretch: stretch),
            ),
          ],
        );
      },
    );
  }
}

/// Side-by-side equal-height pair on wide viewports (>= 740px), stacked below.
class _EqualHeightPair extends StatelessWidget {
  const _EqualHeightPair({required this.left, required this.right});

  final Widget Function(bool stretch) left;
  final Widget Function(bool stretch) right;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth >= 740) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: left(true)),
                const SizedBox(width: AppSpacing.lg),
                Expanded(child: right(true)),
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            left(false),
            const SizedBox(height: AppSpacing.lg),
            right(false),
          ],
        );
      },
    );
  }
}

/// Section card that expands its body when [stretch] is true inside an
/// [IntrinsicHeight] row so both side-by-side containers match height with no
/// empty void.
class _StretchSectionCard extends StatelessWidget {
  const _StretchSectionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    this.trailing,
    required this.stretch,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final Widget? trailing;
  final bool stretch;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    const bodyPadding = EdgeInsets.fromLTRB(20, 4, 20, 20);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              AppSpacing.lg,
              20,
              AppSpacing.md,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Icon(icon, size: 16, color: cs.onSurfaceVariant),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(subtitle!, style: textTheme.bodySmall),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  trailing!,
                ],
              ],
            ),
          ),
          if (stretch)
            Expanded(
              child: Padding(padding: bodyPadding, child: child),
            )
          else
            Padding(padding: bodyPadding, child: child),
        ],
      ),
    );
  }
}

/// Framed sunken container used for KPI strips and structured list panels so
/// paired cards feel visually balanced from top to bottom.
class _SunkenPanel extends StatelessWidget {
  const _SunkenPanel({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: cs.outlineVariant),
      ),
      child: child,
    );
  }
}

class _CardFooterActions extends StatelessWidget {
  const _CardFooterActions({required this.actions});

  final List<(String label, IconData icon, VoidCallback onTap)> actions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          alignment: WrapAlignment.spaceBetween,
          children: [
            for (final (label, icon, onTap) in actions)
              TextButton.icon(
                onPressed: onTap,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                icon: Icon(icon, size: 16),
                label: Text(label),
              ),
          ],
        ),
      ],
    );
  }
}

// ============================================================================
// 1. Control Header
// ============================================================================

class _ControlHeaderCard extends StatelessWidget {
  const _ControlHeaderCard({required this.vm, required this.onPickCustomRange});

  final ReportsViewModel vm;
  final VoidCallback onPickCustomRange;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final p = vm.project!;

    final selector = DropdownButtonFormField<int>(
      key: ValueKey(vm.selectedProjectId),
      initialValue: vm.selectedProjectId,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Project',
        isDense: true,
        prefixIcon: Icon(Icons.apartment_outlined, size: 18),
      ),
      items: [
        for (final item in vm.projects)
          DropdownMenuItem(
            value: item.id,
            child: Text(
              '${item.code} · ${item.name}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: vm.isLoading
          ? null
          : (id) {
              if (id != null) vm.selectProject(id);
            },
    );

    final actions = Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        TextButton.icon(
          onPressed: () =>
              context.go(AppRoutes.projectTab(p.id, ProjectTab.overview)),
          icon: const Icon(Icons.open_in_new_rounded, size: 16),
          label: const Text('Open workspace'),
        ),
        IconButton(
          tooltip: 'Refresh report',
          onPressed: vm.isLoading ? null : vm.refresh,
          icon: const Icon(Icons.refresh_rounded, size: 20),
        ),
        AppPdfButton(build: vm.buildPdfReport, label: 'Export PDF'),
      ],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, c) {
                if (c.maxWidth >= 700) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: selector),
                      const SizedBox(width: AppSpacing.lg),
                      actions,
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    selector,
                    const SizedBox(height: AppSpacing.sm),
                    actions,
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AppProjectStatusChip(status: p.status),
                if (vm.client != null)
                  _MetaInline(
                    icon: Icons.handshake_outlined,
                    text: vm.client!.name,
                  ),
                if (p.location.isNotEmpty)
                  _MetaInline(icon: Icons.place_outlined, text: p.location),
                _MetaInline(
                  icon: Icons.event_outlined,
                  text: 'As of ${Formatters.date(vm.asOfDate)}',
                ),
              ],
            ),
            const Divider(height: AppSpacing.xl),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Site activity window:',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
                for (final preset in const [
                  ReportPeriod.allTime,
                  ReportPeriod.thisMonth,
                  ReportPeriod.last30Days,
                ])
                  ChoiceChip(
                    label: Text(preset.label),
                    selected: vm.period == preset,
                    visualDensity: VisualDensity.compact,
                    onSelected: vm.isLoading
                        ? null
                        : (_) => vm.setPeriod(preset),
                  ),
                ChoiceChip(
                  label: Text(
                    vm.period == ReportPeriod.custom && vm.customRange != null
                        ? Formatters.dateRange(
                            vm.customRange!.start,
                            vm.customRange!.end,
                          )
                        : 'Custom range…',
                  ),
                  selected: vm.period == ReportPeriod.custom,
                  visualDensity: VisualDensity.compact,
                  onSelected: vm.isLoading ? null : (_) => onPickCustomRange(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaInline extends StatelessWidget {
  const _MetaInline({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: muted),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: muted),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// 2. Executive KPI Strip (6 Equal-Height Cards)
// ============================================================================

class _ExecutiveKpiGrid extends StatelessWidget {
  const _ExecutiveKpiGrid({required this.vm});

  final ReportsViewModel vm;

  @override
  Widget build(BuildContext context) {
    final p = vm.project!;
    final prog = vm.progress!;
    final slip = prog.scheduleVariance; // planned - actual
    final (slipLabel, slipFg, slipBg) = slip > 0.01
        ? (
            'Slippage -${Formatters.percent(slip)}',
            AppColors.error,
            AppColors.errorContainer,
          )
        : slip < -0.01
        ? (
            'Ahead +${Formatters.percent(slip.abs())}',
            AppColors.textPrimary,
            AppColors.surfaceSunken,
          )
        : ('On track', AppColors.textPrimary, AppColors.surfaceSunken);

    final voDelta = vm.approvedVoAmount;
    final voDetail = vm.approvedVoCount == 0
        ? 'Base contract · no approved VOs'
        : 'Base ${Formatters.pesoWhole(p.contractAmount)} · '
              '${voDelta >= 0 ? '+' : ''}${Formatters.pesoWhole(voDelta)}';

    final cv = vm.costVariance;
    final (cvLabel, cvFg, cvBg) = vm.costsUnavailable
        ? (
            'Cost feed pending',
            AppColors.textSecondary,
            AppColors.surfaceSunken,
          )
        : cv >= -0.01
        ? (
            'Under EV by ${Formatters.pesoWhole(cv.abs())}',
            AppColors.textPrimary,
            AppColors.surfaceSunken,
          )
        : (
            'Overrun ${Formatters.pesoWhole(cv.abs())}',
            AppColors.error,
            AppColors.errorContainer,
          );

    final days = vm.daysRemaining;
    final done =
        p.status == ProjectStatus.completed || p.status == ProjectStatus.closed;
    final (timeLabel, timeFg, timeBg) = done
        ? ('Completed', AppColors.textPrimary, AppColors.surfaceSunken)
        : days < 0
        ? ('${days.abs()}d overdue', AppColors.error, AppColors.errorContainer)
        : days <= 14
        ? ('$days days left', AppColors.textPrimary, AppColors.surfaceSunken)
        : ('$days days left', AppColors.textSecondary, AppColors.surfaceSunken);

    final balancePct = vm.revisedContractAmount > 0
        ? (vm.projectedBalance / vm.revisedContractAmount).clamp(-1.0, 1.0)
        : 0.0;

    final cards = <Widget>[
      _KpiCard(
        icon: Icons.trending_up_rounded,
        label: 'Physical accomplishment',
        value: Formatters.percent(prog.progress),
        detail: 'Planned ${Formatters.percent(prog.plannedProgress)}',
        footer: AppProgressBar(
          value: prog.progress,
          planned: prog.plannedProgress,
          height: 7,
        ),
        badge: AppStatusChip(
          label: slipLabel,
          foreground: slipFg,
          background: slipBg,
        ),
      ),
      _KpiCard(
        icon: Icons.request_quote_outlined,
        label: 'Revised contract',
        value: Formatters.pesoWhole(vm.revisedContractAmount),
        detail: voDetail,
        badge: vm.pendingVoCount > 0
            ? AppStatusChip(
                label: '${vm.pendingVoCount} VO pending',
                foreground: AppColors.textPrimary,
                background: AppColors.surfaceSunken,
              )
            : AppStatusChip(
                label: '${vm.approvedVoCount} approved VO(s)',
                foreground: AppColors.textSecondary,
                background: AppColors.surfaceSunken,
              ),
      ),
      _KpiCard(
        icon: Icons.account_balance_wallet_outlined,
        label: 'Actual cost vs. earned',
        value: vm.costsUnavailable ? '—' : Formatters.pesoWhole(vm.actualSpend),
        detail: 'Earned value ${Formatters.pesoWhole(vm.earnedValue)}',
        badge: AppStatusChip(
          label: cvLabel,
          foreground: cvFg,
          background: cvBg,
        ),
      ),
      _KpiCard(
        icon: Icons.savings_outlined,
        label: 'Projected gross balance',
        value: vm.costsUnavailable
            ? Formatters.pesoWhole(vm.revisedContractAmount)
            : Formatters.pesoWhole(vm.projectedBalance),
        detail: vm.costsUnavailable
            ? 'Revised contract less spend'
            : '${Formatters.percent(balancePct)} of revised contract unspent',
        badge: AppStatusChip(
          label: vm.costsUnavailable
              ? 'Awaiting cost feed'
              : vm.projectedBalance >= 0
              ? 'Within contract'
              : 'Exceeds contract',
          foreground: vm.costsUnavailable
              ? AppColors.textSecondary
              : vm.projectedBalance >= 0
              ? AppColors.textPrimary
              : AppColors.error,
          background: vm.costsUnavailable
              ? AppColors.surfaceSunken
              : vm.projectedBalance >= 0
              ? AppColors.surfaceSunken
              : AppColors.errorContainer,
        ),
      ),
      _KpiCard(
        icon: Icons.receipt_long_outlined,
        label: 'Billed & collected',
        value: Formatters.pesoWhole(vm.collectedTotal),
        detail:
            'Billed ${Formatters.pesoWhole(vm.billedTotal)} · '
            'Retention ${Formatters.pesoWhole(vm.netRetentionHeld)}',
        badge: vm.uncollectedTotal >= 1
            ? AppStatusChip(
                label: '${Formatters.pesoWhole(vm.uncollectedTotal)} due',
                foreground: AppColors.textPrimary,
                background: AppColors.surfaceSunken,
              )
            : AppStatusChip(
                label: vm.billedTotal > 0 ? 'All billed paid' : 'Unbilled',
                foreground: vm.billedTotal > 0
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                background: AppColors.surfaceSunken,
              ),
      ),
      _KpiCard(
        icon: Icons.calendar_month_outlined,
        label: 'Schedule & target end',
        value: Formatters.date(vm.revisedTargetEndDate!),
        detail:
            'Started ${Formatters.shortDate(p.startDate)}'
            '${vm.approvedVoDays != 0 ? ' · VO ${vm.approvedVoDays > 0 ? '+${vm.approvedVoDays}' : vm.approvedVoDays}d' : ''}',
        badge: AppStatusChip(
          label: timeLabel,
          foreground: timeFg,
          background: timeBg,
        ),
      ),
    ];

    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 740
            ? 3
            : c.maxWidth >= 480
            ? 2
            : 1;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < cards.length; i += cols) ...[
              if (i > 0) const SizedBox(height: AppSpacing.md),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var j = i; j < i + cols; j++) ...[
                      if (j > i) const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: j < cards.length
                            ? cards[j]
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.detail,
    this.badge,
    this.footer,
  });

  final IconData icon;
  final String label;
  final String value;
  final String detail;
  final Widget? badge;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: cs.onSurfaceVariant),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: theme.textTheme.headlineSmall?.merge(
                  AppTextStyles.numeric,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              detail,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            if (footer != null) ...[
              const SizedBox(height: AppSpacing.sm),
              footer!,
            ],
            if (badge != null) ...[
              const SizedBox(height: AppSpacing.sm),
              badge!,
            ],
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 3. Schedule & S-Curve Accomplishment
// ============================================================================

class _ScheduleSCurveCard extends StatelessWidget {
  const _ScheduleSCurveCard({required this.vm, required this.stretch});

  final ReportsViewModel vm;
  final bool stretch;

  @override
  Widget build(BuildContext context) {
    final prog = vm.progress!;
    final p = vm.project!;
    final behindItems = vm.itemRows.where((r) => r.isBehind).length;
    final completedItems = prog.categories
        .where((c) => c.status == CategoryStatus.completed)
        .length;

    final chart = AppSCurveChart(
      points: vm.sCurve,
      height: 210,
      expand: stretch,
    );

    return _StretchSectionCard(
      key: const ValueKey('report-pair-1-left'),
      title: 'Planned vs. Actual S-Curve',
      subtitle: 'Weighted cumulative accomplishment from verified to-dos',
      icon: Icons.show_chart_rounded,
      stretch: stretch,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (stretch) Expanded(child: chart) else chart,
          const SizedBox(height: AppSpacing.md),
          _SunkenPanel(
            child: Wrap(
              spacing: AppSpacing.xl,
              runSpacing: AppSpacing.sm,
              children: [
                AppFigure(
                  label: 'Items completed',
                  value: '$completedItems / ${prog.categories.length}',
                  detail: behindItems > 0
                      ? '$behindItems behind plan'
                      : 'All on pace',
                ),
                AppFigure(
                  label: 'Verified to-dos',
                  value: '${vm.verifiedTodosCount} / ${vm.todos.length}',
                  detail: vm.awaitingVerificationCount > 0
                      ? '${vm.awaitingVerificationCount} awaiting PM check'
                      : 'None pending verification',
                ),
              ],
            ),
          ),
          _CardFooterActions(
            actions: [
              (
                'Open Gantt chart',
                Icons.view_timeline_outlined,
                () => context.go(AppRoutes.projectTab(p.id, ProjectTab.gantt)),
              ),
              (
                'Schedule checklist',
                Icons.checklist_outlined,
                () =>
                    context.go(AppRoutes.projectTab(p.id, ProjectTab.schedule)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 4. Financial & DUPA Cost Variance (A–B–C vs. Actual)
// ============================================================================

class _DupaCostVarianceCard extends StatelessWidget {
  const _DupaCostVarianceCard({required this.vm, required this.stretch});

  final ReportsViewModel vm;
  final bool stretch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final p = vm.project!;
    final costs = vm.costs;

    return _StretchSectionCard(
      key: const ValueKey('report-pair-1-right'),
      title: 'DUPA Budget vs. Actual Spend',
      subtitle: 'Sections A (Labor), B (Equipment), and C (Materials)',
      icon: Icons.analytics_outlined,
      stretch: stretch,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (costs == null) ...[
            _SunkenPanel(
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Live supplier/payroll spend feed is unavailable on this '
                      'connection. Showing planned item budgets below.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final r in vm.itemRows.take(4))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        r.category.name,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      r.budget != null ? Formatters.peso(r.budget!) : '—',
                      style: theme.textTheme.bodySmall?.merge(
                        AppTextStyles.numeric,
                      ),
                    ),
                  ],
                ),
              ),
            if (stretch) const Spacer(),
            const SizedBox(height: AppSpacing.md),
            _SunkenPanel(
              child: Wrap(
                spacing: AppSpacing.xl,
                runSpacing: AppSpacing.sm,
                children: [
                  AppFigure(
                    label: 'Planned item budgets',
                    value: Formatters.peso(vm.progress!.totalBudget),
                    detail: '${vm.itemRows.length} scheduled item(s)',
                  ),
                  AppFigure(
                    label: 'Earned value',
                    value: Formatters.peso(vm.earnedValue),
                    detail: 'From verified progress',
                  ),
                ],
              ),
            ),
          ] else ...[
            if (!vm.hasDupaSplit)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: _SunkenPanel(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Text(
                    'Import a DUPA (.xlsx) workbook to split planned caps across '
                    'Labor (A), Equipment (B), and Materials (C).',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            _DupaComponentRow(
              label: 'Section A — Labor (Processed payroll)',
              budget: vm.dupaLaborBudget > 0 ? vm.dupaLaborBudget : null,
              actual: costs.labor,
            ),
            const SizedBox(height: AppSpacing.md),
            _DupaComponentRow(
              label: 'Section B — Equipment (Approved daily logs)',
              budget: vm.dupaEquipmentBudget > 0
                  ? vm.dupaEquipmentBudget
                  : null,
              actual: costs.equipment,
            ),
            const SizedBox(height: AppSpacing.md),
            _DupaComponentRow(
              label: 'Section C — Materials (PO deliveries + store)',
              budget: vm.dupaMaterialBudget > 0
                  ? vm.dupaMaterialBudget
                  : (vm.progress!.totalBudget > 0
                        ? vm.progress!.totalBudget
                        : null),
              actual: costs.materials,
            ),
            const SizedBox(height: AppSpacing.md),
            _DupaComponentRow(
              label: 'Total spend vs. revised contract',
              budget: vm.revisedContractAmount > 0
                  ? vm.revisedContractAmount
                  : null,
              actual: costs.total,
            ),
            if (stretch) const Spacer(),
            const SizedBox(height: AppSpacing.md),
            _SunkenPanel(
              child: Wrap(
                spacing: AppSpacing.xl,
                runSpacing: AppSpacing.sm,
                children: [
                  AppFigure(
                    label: 'Total actual spend',
                    value: Formatters.peso(costs.total),
                    detail: vm.hasDupaSplit
                        ? 'DUPA direct ${Formatters.peso(vm.dupaDirectBudget)}'
                        : 'Item budgets ${Formatters.peso(vm.progress!.totalBudget)}',
                  ),
                  AppFigure(
                    label: 'Earned vs. spend',
                    value:
                        '${vm.costVariance >= 0 ? '+' : ''}${Formatters.peso(vm.costVariance)}',
                    detail: vm.costVariance >= 0
                        ? 'Under earned value'
                        : 'Exceeds earned value',
                  ),
                ],
              ),
            ),
          ],
          _CardFooterActions(
            actions: [
              (
                'Project financials',
                Icons.account_balance_outlined,
                () => context.go(
                  AppRoutes.projectTab(p.id, ProjectTab.financials),
                ),
              ),
              (
                'Expense reports',
                Icons.summarize_outlined,
                () => context.go(AppRoutes.expenseReports),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DupaComponentRow extends StatelessWidget {
  const _DupaComponentRow({
    required this.label,
    required this.budget,
    required this.actual,
  });

  final String label;
  final double? budget;
  final double actual;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (budget != null && budget! > 0) {
      return AppBudgetBar(
        label: label,
        budget: budget,
        actual: actual,
        showAmounts: true,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: theme.textTheme.bodySmall)),
            Text(
              'Actual ${Formatters.peso(actual)}',
              style: theme.textTheme.labelMedium?.merge(AppTextStyles.numeric),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const AppBudgetBar(budget: null, actual: 0),
      ],
    );
  }
}

// ============================================================================
// 3b / 4b. Items of Work Progress & Cost Variance Table
// ============================================================================

class _ItemsOfWorkTableCard extends StatelessWidget {
  const _ItemsOfWorkTableCard({
    required this.vm,
    required this.flaggedOnly,
    required this.onToggleFlagged,
  });

  final ReportsViewModel vm;
  final bool flaggedOnly;
  final ValueChanged<bool> onToggleFlagged;

  @override
  Widget build(BuildContext context) {
    final flaggedCount = vm.itemRows.where((r) => r.needsAttention).length;
    final rows = flaggedOnly
        ? vm.itemRows.where((r) => r.needsAttention).toList()
        : vm.itemRows;

    return AppSectionCard(
      title: 'Items of Work Accomplishment & Cost',
      subtitle:
          '${vm.itemRows.length} item(s) · $flaggedCount behind schedule or over material cap',
      icon: Icons.table_chart_outlined,
      trailing: FilterChip(
        label: Text('Flagged ($flaggedCount)'),
        selected: flaggedOnly,
        visualDensity: VisualDensity.compact,
        onSelected: onToggleFlagged,
      ),
      padding: EdgeInsets.zero,
      child: rows.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                flaggedOnly
                    ? 'No items are behind schedule or over their material budget.'
                    : 'No items of work on this project yet.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            )
          : LayoutBuilder(
              builder: (context, c) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: c.maxWidth),
                    child: DataTable(
                      headingRowHeight: 40,
                      dataRowMinHeight: 44,
                      dataRowMaxHeight: 56,
                      columnSpacing: AppSpacing.lg,
                      columns: const [
                        DataColumn(label: Text('Item of Work')),
                        DataColumn(label: Text('Weight'), numeric: true),
                        DataColumn(label: Text('Budget'), numeric: true),
                        DataColumn(label: Text('Materials'), numeric: true),
                        DataColumn(label: Text('To-Dos'), numeric: true),
                        DataColumn(label: Text('Done'), numeric: true),
                        DataColumn(label: Text('Earned'), numeric: true),
                        DataColumn(label: Text('Status')),
                      ],
                      rows: [
                        for (final r in rows)
                          DataRow(
                            cells: [
                              DataCell(
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 260,
                                  ),
                                  child: Text(
                                    r.category.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  Formatters.percent(r.progress.weight),
                                  style: AppTextStyles.numeric,
                                ),
                              ),
                              DataCell(
                                Text(
                                  r.budget != null
                                      ? Formatters.peso(r.budget!)
                                      : '—',
                                  style: AppTextStyles.numeric,
                                ),
                              ),
                              DataCell(
                                Text(
                                  vm.costsUnavailable
                                      ? '—'
                                      : Formatters.peso(r.actualMaterialCost),
                                  style: AppTextStyles.numeric.copyWith(
                                    color: r.isOverMaterialBudget
                                        ? AppColors.error
                                        : null,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  '${r.progress.verifiedTodos}/${r.progress.totalTodos}',
                                  style: AppTextStyles.numeric,
                                ),
                              ),
                              DataCell(
                                Text(
                                  Formatters.percent(r.progress.progress),
                                  style: AppTextStyles.numeric,
                                ),
                              ),
                              DataCell(
                                Text(
                                  Formatters.peso(r.earnedValue),
                                  style: AppTextStyles.numeric,
                                ),
                              ),
                              DataCell(_itemHealthChip(r)),
                            ],
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _itemHealthChip(ItemVarianceRow r) {
    if (r.isOverMaterialBudget) {
      return const AppStatusChip(
        label: 'Over cap',
        foreground: AppColors.error,
        background: AppColors.errorContainer,
      );
    }
    if (r.isBehind) {
      return const AppStatusChip(
        label: 'Behind',
        foreground: AppColors.textPrimary,
        background: AppColors.surfaceSunken,
      );
    }
    if (r.progress.status == CategoryStatus.completed) {
      return const AppStatusChip(
        label: 'Completed',
        foreground: AppColors.textPrimary,
        background: AppColors.surfaceSunken,
      );
    }
    if (r.progress.status == CategoryStatus.inProgress) {
      return const AppStatusChip(
        label: 'On track',
        foreground: AppColors.textPrimary,
        background: AppColors.surfaceSunken,
      );
    }
    return const AppStatusChip(
      label: 'Not started',
      foreground: AppColors.textSecondary,
      background: AppColors.surfaceSunken,
    );
  }
}

// ============================================================================
// 5. Billing, Cashflow & Variation Orders
// ============================================================================

class _BillingAndVoCard extends StatelessWidget {
  const _BillingAndVoCard({required this.vm, required this.stretch});

  final ReportsViewModel vm;
  final bool stretch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final recentBillings = [...vm.billings]
      ..sort((a, b) => b.billingNo.compareTo(a.billingNo));

    return _StretchSectionCard(
      key: const ValueKey('report-pair-2-left'),
      title: 'Billing, Cashflow & Variation Orders',
      subtitle:
          '${vm.billings.length} billing(s) · ${vm.variationOrders.length} variation order(s)',
      icon: Icons.payments_outlined,
      stretch: stretch,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SunkenPanel(
            child: Wrap(
              spacing: AppSpacing.xl,
              runSpacing: AppSpacing.sm,
              children: [
                AppFigure(
                  label: 'Billed to date',
                  value: Formatters.peso(vm.billedTotal),
                  detail: vm.revisedContractAmount > 0
                      ? '${Formatters.percent((vm.billedTotal / vm.revisedContractAmount).clamp(0, 1))} of contract'
                      : null,
                ),
                AppFigure(
                  label: 'Collected',
                  value: Formatters.peso(vm.collectedTotal),
                  detail: 'Outstanding ${Formatters.peso(vm.uncollectedTotal)}',
                ),
                AppFigure(
                  label: 'Retention held',
                  value: Formatters.peso(vm.netRetentionHeld),
                  detail: vm.retention.released > 0
                      ? 'Released ${Formatters.peso(vm.retention.released)}'
                      : 'Not yet released',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Recent Progress Billings', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          if (recentBillings.isEmpty)
            Text(
              'No progress billings issued yet.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            )
          else
            for (final b in recentBillings.take(3))
              InkWell(
                onTap: () => context.go(AppRoutes.billing(b.id)),
                borderRadius: AppRadii.smAll,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Billing #${b.billingNo} (${Formatters.percent(b.pctAccomplished)})',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${Formatters.date(b.periodEnd)} · Net due ${Formatters.peso(b.netDue)}',
                              style: theme.textTheme.bodySmall?.merge(
                                AppTextStyles.numeric,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      AppBillingStatusChip(status: b.status),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: AppSpacing.md),
          Text('Variation Orders Ledger', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          if (vm.variationOrders.isEmpty)
            Text(
              'No variation orders proposed on this project.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            )
          else
            for (final vo in vm.variationOrders.take(3))
              InkWell(
                onTap: () => context.go(AppRoutes.variationOrder(vo.id)),
                borderRadius: AppRadii.smAll,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${vo.voNo} · ${vo.type.label}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${vo.daysImpact >= 0 ? '+${vo.daysImpact}' : vo.daysImpact}d · '
                              '${vo.amount >= 0 ? '+' : ''}${Formatters.peso(vo.amount)}',
                              style: theme.textTheme.bodySmall?.merge(
                                AppTextStyles.numeric,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      AppVoStatusChip(status: vo.status),
                    ],
                  ),
                ),
              ),
          if (stretch) const Spacer(),
          _CardFooterActions(
            actions: [
              (
                'Progress billings',
                Icons.receipt_long_outlined,
                () => context.go(AppRoutes.billings),
              ),
              (
                'Variation orders',
                Icons.difference_outlined,
                () => context.go(AppRoutes.variationOrders),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 6. Materials & Procurement Audit (DUPA Plan vs. Site)
// ============================================================================

class _MaterialsProcurementCard extends StatelessWidget {
  const _MaterialsProcurementCard({required this.vm, required this.stretch});

  final ReportsViewModel vm;
  final bool stretch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final storeDebt = vm.storeBalance?.total;
    final payables = vm.unpaidPayablesTotal;
    final recentOrders = [...vm.purchaseOrders]
      ..sort((a, b) => b.id.compareTo(a.id));

    return _StretchSectionCard(
      key: const ValueKey('report-pair-2-right'),
      title: 'Materials & Procurement Audit',
      subtitle: 'DUPA Section C plan, open orders, and unplanned requests',
      icon: Icons.inventory_2_outlined,
      stretch: stretch,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SunkenPanel(
            child: Wrap(
              spacing: AppSpacing.xl,
              runSpacing: AppSpacing.sm,
              children: [
                AppFigure(
                  label: 'Pending MRs',
                  value: '${vm.pendingRequestsCount}',
                  detail: '${vm.materialRequests.length} total requests',
                ),
                AppFigure(
                  label: 'Open POs',
                  value: '${vm.openOrdersCount}',
                  detail: vm.openOrdersCount > 0
                      ? Formatters.peso(vm.openOrdersValue)
                      : 'All delivered',
                ),
                if (storeDebt != null)
                  AppFigure(
                    label: 'Company store',
                    value: Formatters.peso(storeDebt),
                    detail: 'Project store balance',
                  )
                else if (payables != null)
                  AppFigure(
                    label: 'Supplier payables',
                    value: Formatters.peso(payables),
                    detail: 'Unpaid delivered POs',
                  ),
              ],
            ),
          ),
          if (vm.unplannedExceptions.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              'Unplanned / Over-Quota Requests (${vm.unplannedExceptions.length})',
              style: theme.textTheme.titleSmall?.copyWith(color: cs.onSurface),
            ),
            const SizedBox(height: AppSpacing.xs),
            for (final ex in vm.unplannedExceptions.take(3))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 16,
                      color: cs.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        '${ex.item.description} (${Formatters.number(ex.item.quantity)} ${ex.item.unit})'
                        '${ex.item.overPlanReason.isNotEmpty ? ' — ${ex.item.overPlanReason}' : ' — Unplanned item'}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: AppSpacing.md),
          if (vm.plannedMaterials.isNotEmpty) ...[
            Text(
              'DUPA Planned Materials (${vm.plannedMaterials.length})',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            for (final m in vm.plannedMaterials.take(5))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.name,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Plan ${Formatters.number(m.plannedQty)} ${m.unit} · '
                            'Delivered ${Formatters.number(m.deliveredQty)}'
                            '${m.materialItemId != null && (vm.usedQtyByMaterialId[m.materialItemId!] ?? 0) > 0 ? ' · Used ${Formatters.number(vm.usedQtyByMaterialId[m.materialItemId!]!)}' : ''}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '${Formatters.number(m.remainingQty)} left',
                      style: theme.textTheme.labelSmall
                          ?.merge(AppTextStyles.numeric)
                          .copyWith(
                            color: m.remainingQty < 0
                                ? AppColors.error
                                : cs.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
          ] else ...[
            Text(
              'Recent Purchase Orders (${recentOrders.length})',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            if (recentOrders.isEmpty)
              Text(
                'No DUPA Section C materials or purchase orders recorded yet.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              )
            else
              for (final po in recentOrders.take(4))
                InkWell(
                  onTap: () => context.go(AppRoutes.purchaseOrder(po.id)),
                  borderRadius: AppRadii.smAll,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                po.poNo,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${po.source.label} · ${Formatters.peso(po.totalAmount)}',
                                style: theme.textTheme.bodySmall?.merge(
                                  AppTextStyles.numeric,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          po.status.label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
          if (stretch) const Spacer(),
          _CardFooterActions(
            actions: [
              (
                'Material requests',
                Icons.assignment_outlined,
                () => context.go(AppRoutes.materialRequests),
              ),
              (
                'Purchase orders',
                Icons.shopping_cart_outlined,
                () => context.go(AppRoutes.purchaseOrders),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 7a. Site Operations, Manpower & Attendance
// ============================================================================

class _SiteOperationsCard extends StatelessWidget {
  const _SiteOperationsCard({required this.vm, required this.stretch});

  final ReportsViewModel vm;
  final bool stretch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final p = vm.project!;
    final processedPeriods = vm.payrollPeriods
        .where((pr) => pr.status == PayrollStatus.processed)
        .length;
    final recentReports = [...vm.reports]
      ..sort((a, b) => b.reportDate.compareTo(a.reportDate));

    return _StretchSectionCard(
      key: const ValueKey('report-pair-3-left'),
      title: 'Site Operations & Manpower',
      subtitle: 'Window: ${vm.periodSummaryLabel}',
      icon: Icons.engineering_outlined,
      stretch: stretch,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SunkenPanel(
            child: Wrap(
              spacing: AppSpacing.xl,
              runSpacing: AppSpacing.sm,
              children: [
                AppFigure(
                  label: 'Man-days logged',
                  value: Formatters.number(vm.manDaysLogged),
                  detail: '${vm.activeWorkersLogged} active worker(s)',
                ),
                AppFigure(
                  label: 'Overtime',
                  value: '${Formatters.number(vm.overtimeHoursLogged)}h',
                  detail:
                      '$processedPeriods/${vm.payrollPeriods.length} payroll processed',
                ),
                AppFigure(
                  label: 'Daily reports',
                  value: '${vm.approvedReportsCount} approved',
                  detail:
                      '${vm.submittedReportsCount} pending · '
                      '${vm.returnedReportsCount} returned',
                ),
                AppFigure(
                  label: 'Toolbox talks',
                  value: '${vm.toolboxMeetingsCount}',
                  detail: 'Safety meetings held',
                ),
              ],
            ),
          ),
          if (vm.headcountByTrade.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              'Reported Trade Deployment',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final e in vm.headcountByTrade.entries)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text('${e.key}: ${e.value}'),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Text('Recent Daily Logs', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          if (recentReports.isEmpty)
            Text(
              'No daily reports filed in this date window.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            )
          else
            for (final r in recentReports.take(4))
              InkWell(
                onTap: () => context.go(AppRoutes.dailyReport(r.id)),
                borderRadius: AppRadii.smAll,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${Formatters.date(r.reportDate)} · ${r.weather.label}'
                          '${r.toolboxMeetingHeld ? ' · Toolbox talk' : ''}',
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _reportStatusChip(r.status),
                    ],
                  ),
                ),
              ),
          if (stretch) const Spacer(),
          _CardFooterActions(
            actions: [
              (
                'Daily reports',
                Icons.edit_note_outlined,
                () => context.go(
                  AppRoutes.projectTab(p.id, ProjectTab.dailyReports),
                ),
              ),
              (
                'Labor & payroll',
                Icons.badge_outlined,
                () => context.go(AppRoutes.projectTab(p.id, ProjectTab.labor)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _reportStatusChip(DailyReportStatus status) {
    final (fg, bg) = switch (status) {
      DailyReportStatus.approved => (
        AppColors.textPrimary,
        AppColors.surfaceSunken,
      ),
      DailyReportStatus.submitted => (
        AppColors.textSecondary,
        AppColors.surfaceSunken,
      ),
      DailyReportStatus.returned => (AppColors.error, AppColors.errorContainer),
      DailyReportStatus.draft => (
        AppColors.textSecondary,
        AppColors.surfaceSunken,
      ),
    };
    return AppStatusChip(label: status.label, foreground: fg, background: bg);
  }
}

// ============================================================================
// 7b. Site Issues, Delays & Verification Queue
// ============================================================================

class _SiteIssuesAndVerificationCard extends StatelessWidget {
  const _SiteIssuesAndVerificationCard({
    required this.vm,
    required this.stretch,
  });

  final ReportsViewModel vm;
  final bool stretch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final unverifiedTodos = vm.todos.where((t) => !t.isVerified).toList()
      ..sort((a, b) => a.endDate.compareTo(b.endDate));

    return _StretchSectionCard(
      key: const ValueKey('report-pair-3-right'),
      title: 'Site Issues & Verification Queue',
      subtitle:
          '${vm.issues.length} issue(s) logged · '
          '${Formatters.number(vm.totalDaysLost)} day(s) lost',
      icon: Icons.report_problem_outlined,
      stretch: stretch,
      trailing: vm.awaitingVerificationCount > 0
          ? AppStatusChip(
              label: '${vm.awaitingVerificationCount} to verify',
              foreground: AppColors.textPrimary,
              background: AppColors.surfaceSunken,
            )
          : const AppStatusChip(
              label: 'Queue clear',
              foreground: AppColors.textSecondary,
              background: AppColors.surfaceSunken,
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SunkenPanel(
            child: Wrap(
              spacing: AppSpacing.xl,
              runSpacing: AppSpacing.sm,
              children: [
                AppFigure(
                  label: 'Logged issues',
                  value: '${vm.issues.length}',
                  detail: '${Formatters.number(vm.totalDaysLost)} day(s) lost',
                ),
                AppFigure(
                  label: 'Awaiting PM check',
                  value: '${vm.awaitingVerificationCount}',
                  detail: '${vm.verifiedTodosCount} verified so far',
                ),
                AppFigure(
                  label: 'Remaining to-dos',
                  value: '${unverifiedTodos.length}',
                  detail: 'Of ${vm.todos.length} scheduled',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (vm.issues.isNotEmpty) ...[
            Text(
              'Reported Delays & Incidents',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            for (final row in vm.issues.take(4))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 16,
                      color: row.issue.daysLost > 0
                          ? AppColors.error
                          : cs.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${Formatters.shortDate(row.reportDate)} · '
                            '${row.issue.type.label} (${row.issue.reason.label})',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            row.issue.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (row.issue.daysLost > 0) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '-${Formatters.number(row.issue.daysLost)}d',
                        style: theme.textTheme.labelSmall
                            ?.merge(AppTextStyles.numeric)
                            .copyWith(color: AppColors.error),
                      ),
                    ],
                  ],
                ),
              ),
          ] else ...[
            Text(
              'Upcoming & Pending To-Dos (${unverifiedTodos.length})',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            if (unverifiedTodos.isEmpty)
              Text(
                'All scheduled to-dos are verified and no site issues were reported.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              )
            else
              for (final todo in unverifiedTodos.take(4))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Icon(
                        todo.isDone
                            ? Icons.pending_actions_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 16,
                        color: todo.isDone ? cs.onSurface : cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          todo.title,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        todo.isDone
                            ? 'Needs verify'
                            : 'Due ${Formatters.shortDate(todo.endDate)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: todo.isDone
                              ? cs.onSurface
                              : cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
          ],
          if (stretch) const Spacer(),
          _CardFooterActions(
            actions: [
              (
                'Verify to-dos',
                Icons.fact_check_outlined,
                () => context.go(AppRoutes.todoVerification),
              ),
              (
                'Full schedule',
                Icons.calendar_today_outlined,
                () => context.go(AppRoutes.schedule),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
