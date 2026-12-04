import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:latlong2/latlong.dart';

import '../../../data/models/app_role.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/layout/project_detail_shell.dart';
import '../../../core/utils/app_messages.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/page_padding.dart';
import '../../../routes/routes.dart';
import '../../../shared/widgets/app_confirm_dialog.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_location_map.dart';
import '../viewmodels/project_overview_viewmodel.dart';
import '../widgets/projects_add_member_dialog.dart';
import '../widgets/projects_metric_strip.dart';
import '../widgets/projects_progress_card.dart';
import '../widgets/projects_status_dialog.dart';
import '../widgets/projects_team_card.dart';
import '../widgets/projects_ui.dart';

/// Overview tab.
///
/// The project's name, status, code, location and dates already sit in the
/// detail shell's header, so this page opens with what to *do* (status
/// actions and the request note), then the headline figures, then the
/// supporting detail: progress + S-curve beside terms and dates, team
/// beside the site map. Phones stack everything in that order.
class ProjectOverviewPage extends StatelessWidget {
  const ProjectOverviewPage({super.key, required this.projectId});

  final int projectId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      key: ValueKey(projectId),
      create: (_) => ProjectOverviewViewModel(
        projectId: projectId,
        session: getIt(),
        projects: getIt(),
        schedule: getIt(),
        clients: getIt(),
        users: getIt(),
        company: getIt(),
      )..load(),
      builder: (context, _) {
        final vm = context.watch<ProjectOverviewViewModel>();
        if (vm.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (vm.error != null) return AppEmptyState(message: vm.error!);
        final p = vm.project!;
        final progress = vm.progress!;
        final finance = vm.role.seesFinance;

        final hasActions =
            vm.statusOptions.isNotEmpty || vm.canResend || vm.canEdit;
        final actionPanel = hasActions || vm.requestNote != null
            ? _ActionPanel(
                vm: vm,
                onChangeStatus: () => _changeStatus(context, vm),
              )
            : null;

        final figures = ProjectsMetricStrip(
          metrics: [
            ProjectsMetric(
              label: '% accomplished',
              value: Formatters.percent(progress.progress),
              detail: vm.isBehind ? 'Behind plan' : 'Actual to date',
            ),
            ProjectsMetric(
              label: 'Planned by today',
              value: Formatters.percent(progress.plannedProgress),
              detail: 'Per schedule',
            ),
            if (finance) ...[
              ProjectsMetric(
                label: 'Contract amount',
                value: Formatters.peso(p.contractAmount),
                detail: 'Agreed price',
              ),
              ProjectsMetric(
                label: 'Earned value',
                value: Formatters.peso(progress.earnedValue),
                detail: 'Work done, valued',
              ),
            ] else ...[
              ProjectsMetric(
                label: 'Start',
                value: Formatters.date(p.startDate),
              ),
              ProjectsMetric(
                label: 'Target end',
                value: Formatters.date(p.targetEndDate),
              ),
            ],
          ],
        );

        final details = ProjectsSectionCard(
          title: 'Details',
          description: finance
              ? 'Terms, schedule and client'
              : 'Schedule and client',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (finance)
                _DetailGroup(
                  label: 'Terms',
                  rows: [
                    ('Down payment', '${p.downPaymentPct.toStringAsFixed(0)}%'),
                    ('Retention', '${p.retentionPct.toStringAsFixed(0)}%'),
                  ],
                ),
              _DetailGroup(
                label: 'Schedule',
                rows: [
                  ('Start', Formatters.date(p.startDate)),
                  ('Target end', Formatters.date(p.targetEndDate)),
                  if (p.actualEndDate != null)
                    ('Actual end', Formatters.date(p.actualEndDate!)),
                ],
              ),
              if (vm.client != null)
                _DetailGroup(
                  label: 'Client',
                  rows: [
                    ('Name', vm.client!.name),
                    if (vm.client!.contactPerson != null)
                      (
                        'Contact',
                        [
                          vm.client!.contactPerson!,
                          ?vm.client!.phone,
                        ].join(' · '),
                      ),
                  ],
                ),
            ],
          ),
        );

        final team = ProjectsTeamCard(
          team: vm.team,
          onAdd: vm.canManageTeam ? () => _addMember(context, vm) : null,
          canRemove: vm.canRemoveMember,
          onRemove: vm.canManageTeam
              ? (m) => _removeMember(context, vm, m)
              : null,
        );

        final siteMap = ProjectsSectionCard(
          title: 'Site map',
          description: p.location,
          child: p.hasPin
              ? ClipRRect(
                  borderRadius: ShadTheme.of(context).radius,
                  child: AppLocationMap(
                    pin: LatLng(p.latitude!, p.longitude!),
                    height: 260,
                    zoom: 14,
                  ),
                )
              : _MapPlaceholder(
                  message: vm.canEdit
                      ? 'No pin yet. Edit the project to place the site on '
                            'the map.'
                      : 'The site has not been pinned on the map yet.',
                ),
        );

        final progressCard = ProjectsProgressCard(
          progress: progress,
          sCurve: vm.sCurve,
          isBehind: vm.isBehind,
        );

        const gap = SizedBox(height: AppSpacing.xl, width: AppSpacing.xl);
        return LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 880;
            return ListView(
              padding: pagePadding(context),
              children: [
                if (actionPanel != null) ...[actionPanel, gap],
                figures,
                gap,
                if (wide)
                  // Main column: the visual story (progress, map).
                  // Side column: facts and people, so the team stays above
                  // the fold on desktop.
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(children: [progressCard, gap, siteMap]),
                      ),
                      gap,
                      Expanded(
                        flex: 2,
                        child: Column(children: [details, gap, team]),
                      ),
                    ],
                  )
                else ...[
                  progressCard,
                  gap,
                  details,
                  gap,
                  team,
                  gap,
                  siteMap,
                ],
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _changeStatus(
    BuildContext context,
    ProjectOverviewViewModel vm,
  ) async {
    final next = await ProjectsStatusDialog.show(
      context,
      current: vm.project!.status,
      options: vm.statusOptions,
    );
    if (next == null || !context.mounted) return;
    final ok = await reportAction(
      context,
      vm.changeStatus(next),
      success: 'Status changed to ${next.label}.',
    );
    if (ok && context.mounted) {
      await context.read<ProjectDetailController>().reload();
    }
  }

  Future<void> _addMember(
    BuildContext context,
    ProjectOverviewViewModel vm,
  ) async {
    final result = await ProjectsAddMemberDialog.show(
      context,
      candidatesFor: vm.candidatesFor,
    );
    if (result == null || !context.mounted) return;
    await reportAction(
      context,
      vm.addMember(result.userId, result.role),
      success: result.role == AppRole.owner
          ? 'Added to the team.'
          : 'Request sent. They join once they accept.',
    );
  }

  Future<void> _removeMember(
    BuildContext context,
    ProjectOverviewViewModel vm,
    TeamMember member,
  ) async {
    final ok = await showAppConfirmDialog(
      context,
      title: 'Remove from team?',
      message:
          '${member.user?.fullName ?? 'This user'} will lose access to this '
          'project as ${member.assignment.roleOnProject.label}.',
      confirmLabel: 'Remove',
      destructive: true,
    );
    if (ok && context.mounted) {
      await reportAction(context, vm.removeMember(member));
    }
  }
}

/// Status, what is pending, and the owner's actions — one surface so the
/// next step is the first thing on the page.
class _ActionPanel extends StatelessWidget {
  const _ActionPanel({required this.vm, required this.onChangeStatus});

  final ProjectOverviewViewModel vm;
  final VoidCallback onChangeStatus;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final tt = theme.textTheme;
    final p = vm.project!;

    final actions = [
      if (vm.canEdit)
        ShadButton.ghost(
          onPressed: () => context.go(AppRoutes.projectEdit(p.id)),
          leading: const Icon(LucideIcons.pencil, size: 16),
          child: const Text('Edit project'),
        ),
      if (vm.statusOptions.isNotEmpty)
        ShadButton.outline(
          enabled: !vm.isBusy,
          onPressed: onChangeStatus,
          child: const Text('Change status'),
        ),
      if (vm.canResend)
        ShadButton(
          enabled: !vm.isBusy,
          onPressed: () => reportAction(
            context,
            vm.resendRequest(),
            success: 'Request sent to the client again.',
          ),
          leading: const Icon(LucideIcons.send, size: 16),
          child: const Text('Send again'),
        ),
    ];

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Status', style: tt.muted),
            const SizedBox(width: AppSpacing.sm),
            Flexible(child: ProjectsStatusBadge(status: p.status)),
          ],
        ),
        if (vm.requestNote != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(vm.requestNote!, style: tt.muted.copyWith(height: 1.5)),
        ],
      ],
    );

    return ShadCard(
      padding: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final buttons = Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: actions,
            );
            if (actions.isEmpty) return info;
            if (constraints.maxWidth < 640) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  info,
                  const SizedBox(height: AppSpacing.lg),
                  Align(alignment: Alignment.centerLeft, child: buttons),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: info),
                const SizedBox(width: AppSpacing.xl),
                Flexible(child: buttons),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A small titled group of label/value rows, values right-aligned.
class _DetailGroup extends StatelessWidget {
  const _DetailGroup({required this.label, required this.rows});

  final String label;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final tt = theme.textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: tt.small.copyWith(color: theme.colorScheme.mutedForeground),
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final (k, v) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 1),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(k, style: tt.muted.copyWith(fontSize: 14)),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Text(
                      v,
                      textAlign: TextAlign.right,
                      style: tt.small.copyWith(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final cs = theme.colorScheme;
    return Container(
      height: 160,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(color: cs.muted, borderRadius: theme.radius),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.map, size: 22, color: cs.mutedForeground),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.muted.copyWith(fontSize: 13),
          ),
        ],
      ),
    );
  }
}
