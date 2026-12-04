import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/layout/project_tabs.dart';
import '../../../core/utils/app_messages.dart';
import '../../../core/utils/page_padding.dart';
import '../../../data/models/project.dart';
import '../../../data/models/project_assignment.dart';
import '../../../routes/routes.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_project_request_card.dart';
import '../../../shared/widgets/app_reason_dialog.dart';
import '../viewmodels/projects_viewmodel.dart';
import '../widgets/projects_metric_strip.dart';
import '../widgets/projects_project_card.dart';
import '../widgets/projects_project_table.dart';
import '../widgets/projects_site_actions.dart';

/// Projects list.
///
/// Layout, top to bottom:
/// 1. Portfolio figures in one quiet strip (Project Managers / accountants).
/// 2. "Needs your response" — pending requests (site engineers).
/// 3. Toolbar: search, result count, grid/list toggle (desktop) and
///    New project (desktop button; floating button on phones).
/// 4. Status filter as one-tap chips with live counts.
/// 5. Projects as a responsive card grid, or a dense table on desktop.
class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProjectsViewModel(
        session: getIt(),
        projects: getIt(),
        schedule: getIt(),
        company: getIt(),
      )..load(),
      builder: (context, _) {
        final vm = context.watch<ProjectsViewModel>();
        if (vm.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (vm.error != null) return AppEmptyState(message: vm.error!);
        return _ProjectsView(vm: vm);
      },
    );
  }
}

enum _Layout { grid, list }

/// Width below which the page switches to its phone layout.
const double _compactBreakpoint = 760;

class _ProjectsView extends StatefulWidget {
  const _ProjectsView({required this.vm});

  final ProjectsViewModel vm;

  @override
  State<_ProjectsView> createState() => _ProjectsViewState();
}

class _ProjectsViewState extends State<_ProjectsView> {
  // Presentation-only state: how results are laid out and the search box.
  _Layout _layout = _Layout.grid;
  late final _search = TextEditingController(text: widget.vm.query);

  ProjectsViewModel get vm => widget.vm;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _search.clear();
    vm.setQuery('');
    vm.setStatus(null);
  }

  void _open(ProjectSummary s) =>
      context.go(AppRoutes.projectTab(s.project.id, ProjectTab.overview));

  @override
  Widget build(BuildContext context) {
    final items = vm.items;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < _compactBreakpoint;
        final showFab = compact && vm.canCreate;
        // Site engineers work from the cards' shortcuts, so they keep the grid.
        final layout = compact || vm.isSiteEngineer ? _Layout.grid : _layout;

        final list = RefreshIndicator(
          onRefresh: vm.load,
          child: ListView(
            padding: pagePadding(
              context,
              bottom: showFab ? 104 : AppSpacing.xxl,
            ),
            children: [
              if (!vm.isSiteEngineer && vm.allItems.isNotEmpty) ...[
                _PortfolioStrip(vm: vm),
                const SizedBox(height: AppSpacing.xxl),
              ],
              if (vm.requests.isNotEmpty) ...[
                _SectionLabel('Needs your response', count: vm.requests.length),
                const SizedBox(height: AppSpacing.md),
                for (final r in vm.requests) ...[
                  AppProjectRequestCard(
                    project: r.project,
                    showAmount: false,
                    busy: vm.isBusy,
                    onAccept: () => reportAction(
                      context,
                      vm.respond(r, answer: RequestResponse.accepted),
                      success: 'Request accepted.',
                    ),
                    onDecline: () => _decline(
                      context,
                      (reason) => vm.respond(
                        r,
                        answer: RequestResponse.declined,
                        note: reason,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                const SizedBox(height: AppSpacing.xl),
              ],
              _Toolbar(
                vm: vm,
                search: _search,
                compact: compact,
                visibleCount: items.length,
                layout: vm.isSiteEngineer ? null : layout,
                onLayout: (l) => setState(() => _layout = l),
              ),
              if (vm.allItems.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                _StatusFilter(vm: vm),
              ],
              const SizedBox(height: AppSpacing.xl),
              if (items.isEmpty)
                _EmptyResults(vm: vm, onClear: _clearFilters)
              else if (layout == _Layout.list)
                ProjectsProjectTable(items: items, onOpen: _open)
              else
                _ProjectGrid(vm: vm, items: items, onOpen: _open),
            ],
          ),
        );

        if (!showFab) return list;
        return Stack(
          children: [
            Positioned.fill(child: list),
            Positioned(
              right: AppSpacing.lg,
              bottom: AppSpacing.lg,
              child: SafeArea(
                child: ShadButton(
                  size: ShadButtonSize.lg,
                  shadows: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                  onPressed: () => context.go(AppRoutes.projectNew),
                  leading: const Icon(LucideIcons.plus, size: 18),
                  child: const Text('New project'),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Portfolio figures. "Total" and "Ongoing" double as quick filters, as
/// before.
class _PortfolioStrip extends StatelessWidget {
  const _PortfolioStrip({required this.vm});

  final ProjectsViewModel vm;

  @override
  Widget build(BuildContext context) {
    final all = vm.allItems;
    final ongoingCount = all
        .where((s) => s.project.status == ProjectStatus.ongoing)
        .length;
    final pendingCount = all
        .where(
          (s) =>
              s.project.status == ProjectStatus.requested ||
              s.project.status == ProjectStatus.changesRequested ||
              s.project.status == ProjectStatus.siteEngineerPending ||
              s.project.status == ProjectStatus.accepted,
        )
        .length;
    final behindCount = all.where((s) => s.isBehind).length;

    return ProjectsMetricStrip(
      metrics: [
        ProjectsMetric(
          label: 'Total projects',
          value: '${all.length}',
          detail: '$ongoingCount active on site',
          onTap: () => vm.setStatus(null),
        ),
        ProjectsMetric(
          label: 'Ongoing',
          value: '$ongoingCount',
          detail: ongoingCount == 0
              ? 'No active construction'
              : 'Construction in progress',
          selected: vm.statusFilter == ProjectStatus.ongoing,
          onTap: () => vm.setStatus(
            vm.statusFilter == ProjectStatus.ongoing
                ? null
                : ProjectStatus.ongoing,
          ),
        ),
        ProjectsMetric(
          label: 'Pre-construction',
          value: '$pendingCount',
          detail: pendingCount == 0
              ? 'None awaiting start'
              : 'Awaiting acceptance or start',
        ),
        ProjectsMetric(
          label: 'Schedule',
          value: behindCount == 0 ? 'On track' : '$behindCount behind',
          detail: behindCount == 0
              ? 'All active sites within plan'
              : 'Past schedule threshold',
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text, {this.count});

  final String text;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Row(
      children: [
        Text(text, style: theme.textTheme.large),
        if (count != null) ...[
          const SizedBox(width: AppSpacing.sm),
          ShadBadge.secondary(child: Text('$count')),
        ],
      ],
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.vm,
    required this.search,
    required this.compact,
    required this.visibleCount,
    required this.layout,
    required this.onLayout,
  });

  final ProjectsViewModel vm;
  final TextEditingController search;
  final bool compact;
  final int visibleCount;

  /// Current layout, or null when the toggle is not offered.
  final _Layout? layout;
  final ValueChanged<_Layout> onLayout;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    final searchField = ValueListenableBuilder(
      valueListenable: search,
      builder: (context, value, _) => ShadInput(
        controller: search,
        onChanged: vm.setQuery,
        textInputAction: TextInputAction.search,
        placeholder: const Text('Search name, code or location'),
        leading: Padding(
          padding: const EdgeInsets.only(right: AppSpacing.xs),
          child: Icon(
            LucideIcons.search,
            size: 16,
            color: theme.colorScheme.mutedForeground,
          ),
        ),
        trailing: value.text.isEmpty
            ? null
            : ShadIconButton.ghost(
                width: 24,
                height: 24,
                padding: EdgeInsets.zero,
                icon: const Icon(LucideIcons.x, size: 14),
                onPressed: () {
                  search.clear();
                  vm.setQuery('');
                },
              ),
      ),
    );

    final count = Text(
      '$visibleCount ${visibleCount == 1 ? 'project' : 'projects'}',
      style: theme.textTheme.muted,
    );

    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          searchField,
          const SizedBox(height: AppSpacing.sm),
          count,
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: searchField),
        const SizedBox(width: AppSpacing.lg),
        count,
        if (layout != null) ...[
          const SizedBox(width: AppSpacing.lg),
          _LayoutToggle(value: layout!, onChanged: onLayout),
        ],
        if (vm.canCreate) ...[
          const SizedBox(width: AppSpacing.md),
          ShadButton(
            onPressed: () => context.go(AppRoutes.projectNew),
            leading: const Icon(LucideIcons.plus, size: 16),
            child: const Text('New project'),
          ),
        ],
      ],
    );
  }
}

/// Cards / list switch styled as a shadcn toggle group.
class _LayoutToggle extends StatelessWidget {
  const _LayoutToggle({required this.value, required this.onChanged});

  final _Layout value;
  final ValueChanged<_Layout> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    Widget item(_Layout l, IconData icon, String tip) {
      final selected = value == l;
      final button = selected
          ? ShadIconButton.secondary(
              width: 32,
              height: 32,
              icon: Icon(icon, size: 16),
              onPressed: () => onChanged(l),
            )
          : ShadIconButton.ghost(
              width: 32,
              height: 32,
              icon: Icon(icon, size: 16),
              onPressed: () => onChanged(l),
            );
      return ShadTooltip(builder: (_) => Text(tip), child: button);
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: theme.radius,
        border: Border.all(color: theme.colorScheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          item(_Layout.grid, LucideIcons.layoutGrid, 'Cards'),
          const SizedBox(width: 2),
          item(_Layout.list, LucideIcons.list, 'List'),
        ],
      ),
    );
  }
}

/// Status filter as a scrollable row of chips. Only statuses that occur in
/// the portfolio are offered, each with its count, so the filter doubles as
/// a breakdown of where projects stand.
class _StatusFilter extends StatelessWidget {
  const _StatusFilter({required this.vm});

  final ProjectsViewModel vm;

  @override
  Widget build(BuildContext context) {
    final counts = <ProjectStatus, int>{};
    for (final s in vm.allItems) {
      counts.update(s.project.status, (n) => n + 1, ifAbsent: () => 1);
    }
    final statuses = [
      for (final s in ProjectStatus.values)
        if ((counts[s] ?? 0) > 0 || vm.statusFilter == s) s,
    ];

    Widget chip(String label, int count, ProjectStatus? value) {
      final selected = vm.statusFilter == value;
      return Padding(
        padding: const EdgeInsets.only(right: AppSpacing.sm),
        child: selected
            ? ShadButton(
                size: ShadButtonSize.sm,
                onPressed: () => vm.setStatus(null),
                trailing: _Count(count, inverted: true),
                child: Text(label),
              )
            : ShadButton.outline(
                size: ShadButtonSize.sm,
                onPressed: () => vm.setStatus(value),
                trailing: _Count(count),
                child: Text(label),
              ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          chip('All', vm.allItems.length, null),
          for (final s in statuses) chip(s.label, counts[s] ?? 0, s),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.count, {this.inverted = false});

  final int count;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final cs = ShadTheme.of(context).colorScheme;
    return Text(
      '$count',
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: inverted
            ? cs.primaryForeground.withValues(alpha: 0.7)
            : cs.mutedForeground,
      ),
    );
  }
}

class _ProjectGrid extends StatelessWidget {
  const _ProjectGrid({
    required this.vm,
    required this.items,
    required this.onOpen,
  });

  final ProjectsViewModel vm;
  final List<ProjectSummary> items;
  final ValueChanged<ProjectSummary> onOpen;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1000
            ? 3
            : constraints.maxWidth >= 620
            ? 2
            : 1;
        const gap = AppSpacing.xl;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final s in items)
              SizedBox(
                width: width,
                child: ProjectsProjectCard(
                  project: s.project,
                  progress: s.progress,
                  isBehind: s.isBehind,
                  onTap: () => onOpen(s),
                  actions:
                      vm.isSiteEngineer &&
                          s.project.status == ProjectStatus.ongoing
                      ? ProjectsSiteActions(projectId: s.project.id)
                      : null,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.vm, required this.onClear});

  final ProjectsViewModel vm;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final filtered = vm.allItems.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      child: AppEmptyState(
        icon: filtered ? LucideIcons.searchX : LucideIcons.building2,
        message: filtered
            ? 'No projects match.'
            : vm.isSiteEngineer
            ? 'No sites are assigned to you yet.'
            : 'No projects yet.',
        action: filtered
            ? ShadButton.outline(
                onPressed: onClear,
                child: const Text('Clear filters'),
              )
            : vm.canCreate
            ? ShadButton(
                onPressed: () => context.go(AppRoutes.projectNew),
                leading: const Icon(LucideIcons.plus, size: 16),
                child: const Text('New project'),
              )
            : null,
      ),
    );
  }
}

Future<void> _decline(
  BuildContext context,
  Future<String?> Function(String reason) respond,
) async {
  final reason = await AppReasonDialog.show(
    context,
    title: 'Decline project request',
    confirmLabel: 'Decline',
    label: 'Reason for declining',
    message: 'The owner sees your reason and picks another site engineer.',
  );
  if (reason != null && context.mounted) {
    await reportAction(context, respond(reason), success: 'Request declined.');
  }
}
