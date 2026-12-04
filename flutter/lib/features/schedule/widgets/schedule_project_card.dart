import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/project.dart';
import '../../../data/services/progress_calculator.dart';
import '../../projects/widgets/projects_ui.dart';

class ScheduleProjectCard extends StatelessWidget {
  const ScheduleProjectCard({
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
    final awaiting = progress.categories.fold<int>(
      0,
      (s, c) => s + c.awaitingVerification,
    );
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
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(project.code, style: theme.textTheme.muted),
                          ProjectsStatusBadge(status: project.status),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(project.name, style: theme.textTheme.large),
                      const SizedBox(height: 2),
                      Text(project.location, style: theme.textTheme.muted),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Text(
                  Formatters.percent(progress.progress),
                  style: theme.textTheme.h3.merge(AppTextStyles.numeric),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ProjectsProgressBar(
              value: progress.progress,
              planned: progress.plannedProgress,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              [
                Formatters.dateRange(project.startDate, project.targetEndDate),
                '${progress.categories.length} categories',
                if (awaiting > 0) '$awaiting awaiting verification',
              ].join(' · '),
              style: theme.textTheme.muted,
            ),
          ],
        ),
      ),
    );
  }
}
