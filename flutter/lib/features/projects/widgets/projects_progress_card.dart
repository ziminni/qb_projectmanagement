import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/services/progress_calculator.dart';
import '../../../shared/widgets/app_s_curve_chart.dart';
import 'projects_ui.dart';

/// Actual vs. planned progress as one bar with a legend, then the S-curve.
class ProjectsProgressCard extends StatelessWidget {
  const ProjectsProgressCard({
    super.key,
    required this.progress,
    required this.sCurve,
    required this.isBehind,
  });

  final ProjectProgress progress;
  final List<SCurvePoint> sCurve;
  final bool isBehind;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    const tabular = [FontFeature.tabularFigures()];

    Widget legend(Widget swatch, String label, String value) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        swatch,
        const SizedBox(width: AppSpacing.sm),
        Text(label, style: tt.muted.copyWith(fontSize: 13)),
        const SizedBox(width: AppSpacing.xs + 2),
        Text(value, style: tt.small.copyWith(fontFeatures: tabular)),
      ],
    );

    return ProjectsSectionCard(
      title: 'Progress',
      description: 'Actual against the planned schedule',
      trailing: isBehind
          ? ShadBadge.destructive(
              child: Text(
                '${Formatters.percent(progress.scheduleVariance)} behind plan',
              ),
            )
          : const ShadBadge.secondary(child: Text('On schedule')),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProjectsProgressBar(
            value: progress.progress,
            planned: progress.plannedProgress,
            height: 8,
            semanticsLabel: 'Project progress',
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xl,
            runSpacing: AppSpacing.xs,
            children: [
              legend(
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: cs.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                'Actual',
                Formatters.percent(progress.progress),
              ),
              legend(
                Container(width: 2, height: 12, color: cs.mutedForeground),
                'Planned by today',
                Formatters.percent(progress.plannedProgress),
              ),
            ],
          ),
          const ShadSeparator.horizontal(
            margin: EdgeInsets.symmetric(vertical: AppSpacing.xl),
          ),
          Text('S-curve', style: tt.small),
          const SizedBox(height: AppSpacing.md),
          AppSCurveChart(points: sCurve),
        ],
      ),
    );
  }
}
