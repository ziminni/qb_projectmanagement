import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/project.dart';
import '../../../data/services/progress_calculator.dart';
import 'projects_ui.dart';

/// A project in the grid, built on shadcn: code + status badge, name and
/// location, one large progress figure over a [ShadProgress] with the
/// planned tick, and the schedule in a separated footer.
class ProjectsProjectCard extends StatelessWidget {
  const ProjectsProjectCard({
    super.key,
    required this.project,
    required this.progress,
    required this.isBehind,
    required this.onTap,
    this.actions,
  });

  final Project project;
  final ProjectProgress progress;
  final bool isBehind;
  final VoidCallback onTap;

  /// Optional row under the card, e.g. site engineer shortcuts.
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final muted = tt.muted.copyWith(fontSize: 13);
    const tabular = [FontFeature.tabularFigures()];

    return ProjectsClickableCard(
      onTap: onTap,
      footer: actions,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        project.code,
                        style: tt.small.copyWith(
                          color: cs.mutedForeground,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      flex: 3,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: ProjectsStatusBadge(status: project.status),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  project.name,
                  style: tt.large,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Icon(
                      LucideIcons.mapPin,
                      size: 14,
                      color: cs.mutedForeground,
                    ),
                    const SizedBox(width: AppSpacing.xs + 2),
                    Expanded(
                      child: Text(
                        project.location,
                        style: muted,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      Formatters.percent(progress.progress),
                      style: tt.h3.copyWith(fontFeatures: tabular),
                    ),
                    const SizedBox(width: AppSpacing.xs + 2),
                    Text('complete', style: muted),
                    const Spacer(),
                    Text(
                      'Plan ${Formatters.percent(progress.plannedProgress)}',
                      style: muted.copyWith(fontFeatures: tabular),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                ProjectsProgressBar(
                  value: progress.progress,
                  planned: progress.plannedProgress,
                  height: 6,
                  semanticsLabel: '${project.name} progress',
                ),
              ],
            ),
          ),
          const ShadSeparator.horizontal(margin: EdgeInsets.zero),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.md + 2,
            ),
            child: Row(
              children: [
                Icon(LucideIcons.calendar, size: 14, color: cs.mutedForeground),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    Formatters.dateRange(
                      project.startDate,
                      project.targetEndDate,
                    ),
                    style: muted,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isBehind) ...[
                  const SizedBox(width: AppSpacing.sm),
                  const ShadBadge.destructive(child: Text('Behind schedule')),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
