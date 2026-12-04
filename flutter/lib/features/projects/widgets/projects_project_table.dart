import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../viewmodels/projects_viewmodel.dart';
import 'projects_ui.dart';

/// Desktop "list" layout for the projects page, styled as a shadcn data
/// table: one card, muted column header, separated hoverable rows.
class ProjectsProjectTable extends StatelessWidget {
  const ProjectsProjectTable({
    super.key,
    required this.items,
    required this.onOpen,
  });

  final List<ProjectSummary> items;
  final ValueChanged<ProjectSummary> onOpen;

  static const _flex = (project: 5, status: 3, progress: 3, schedule: 3);

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final header = theme.textTheme.small.copyWith(
      color: theme.colorScheme.mutedForeground,
      fontWeight: FontWeight.w500,
    );

    return ShadCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl + 28,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  flex: _flex.project,
                  child: Text('Project', style: header),
                ),
                Expanded(
                  flex: _flex.status,
                  child: Text('Status', style: header),
                ),
                Expanded(
                  flex: _flex.progress,
                  child: Text('Progress', style: header),
                ),
                const SizedBox(width: AppSpacing.xl),
                Expanded(
                  flex: _flex.schedule,
                  child: Text('Schedule', style: header),
                ),
              ],
            ),
          ),
          for (final s in items) ...[
            const ShadSeparator.horizontal(margin: EdgeInsets.zero),
            _ProjectRow(summary: s, onTap: () => onOpen(s)),
          ],
        ],
      ),
    );
  }
}

class _ProjectRow extends StatefulWidget {
  const _ProjectRow({required this.summary, required this.onTap});

  final ProjectSummary summary;
  final VoidCallback onTap;

  @override
  State<_ProjectRow> createState() => _ProjectRowState();
}

class _ProjectRowState extends State<_ProjectRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final muted = tt.muted.copyWith(fontSize: 13);
    final p = widget.summary.project;
    final progress = widget.summary.progress;
    const flex = ProjectsProjectTable._flex;
    const tabular = [FontFeature.tabularFigures()];

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Container(
          color: _hover ? cs.muted.withValues(alpha: 0.5) : null,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.lg,
          ),
          child: Row(
            children: [
              Expanded(
                flex: flex.project,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.small.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      '${p.code} · ${p.location}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: flex.status,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.md),
                    child: ProjectsStatusBadge(status: p.status),
                  ),
                ),
              ),
              Expanded(
                flex: flex.progress,
                child: Row(
                  children: [
                    Expanded(
                      child: ProjectsProgressBar(
                        value: progress.progress,
                        planned: progress.plannedProgress,
                        height: 6,
                        semanticsLabel: '${p.name} progress',
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    SizedBox(
                      width: 44,
                      child: Text(
                        Formatters.percent(progress.progress),
                        textAlign: TextAlign.right,
                        style: tt.small.copyWith(fontFeatures: tabular),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xl),
              Expanded(
                flex: flex.schedule,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Formatters.dateRange(p.startDate, p.targetEndDate),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.small.copyWith(fontWeight: FontWeight.w400),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    if (widget.summary.isBehind)
                      const ShadBadge.destructive(
                        child: Text('Behind schedule'),
                      )
                    else
                      Text(
                        'Plan ${Formatters.percent(progress.plannedProgress)}',
                        style: muted,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: cs.mutedForeground,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
