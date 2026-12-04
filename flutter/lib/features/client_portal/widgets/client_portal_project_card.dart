import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/project.dart';
import '../../../data/services/progress_calculator.dart';
import '../../projects/widgets/projects_ui.dart';

/// Client-facing project summary: no budgets or internal costs.
class ClientPortalProjectCard extends StatelessWidget {
  const ClientPortalProjectCard({
    super.key,
    required this.project,
    required this.progress,
    required this.onTap,
  });

  final Project project;
  final ProjectProgress progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final muted = theme.colorScheme.mutedForeground;
    return ProjectsClickableCard(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(project.name, style: theme.textTheme.large),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Icon(LucideIcons.mapPin, size: 13, color: muted),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              project.location,
                              style: theme.textTheme.muted,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(child: ProjectsStatusBadge(status: project.status)),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  Formatters.percent(progress.progress),
                  style: theme.textTheme.h3.merge(AppTextStyles.numeric),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text('complete', style: theme.textTheme.muted),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ProjectsProgressBar(
              value: progress.progress,
              planned: progress.plannedProgress,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(LucideIcons.calendar, size: 13, color: muted),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    'Target completion ${Formatters.date(project.targetEndDate)}',
                    style: theme.textTheme.muted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
