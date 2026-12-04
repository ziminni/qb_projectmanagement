import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/constants/app_spacing.dart';

/// One headline figure in a [ProjectsMetricStrip].
class ProjectsMetric {
  const ProjectsMetric({
    required this.label,
    required this.value,
    this.detail,
    this.onTap,
    this.selected = false,
  });

  final String label;
  final String value;
  final String? detail;
  final VoidCallback? onTap;

  /// Marks the metric whose filter is active.
  final bool selected;
}

/// One shadcn card holding several figures split by separators — a single
/// row on wide screens, a 2-column grid on phones.
class ProjectsMetricStrip extends StatelessWidget {
  const ProjectsMetricStrip({super.key, required this.metrics});

  final List<ProjectsMetric> metrics;

  @override
  Widget build(BuildContext context) {
    final cs = ShadTheme.of(context).colorScheme;
    return ShadCard(
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final perRow = constraints.maxWidth >= 720 ? metrics.length : 2;
          final rows = <List<ProjectsMetric>>[
            for (var i = 0; i < metrics.length; i += perRow)
              metrics.sublist(i, (i + perRow).clamp(0, metrics.length)),
          ];
          return Column(
            children: [
              for (final (r, row) in rows.indexed) ...[
                if (r > 0) Divider(height: 1, color: cs.border),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < perRow; i++) ...[
                        if (i > 0)
                          VerticalDivider(
                            width: 1,
                            thickness: 1,
                            color: cs.border,
                          ),
                        Expanded(
                          child: i < row.length
                              ? _MetricCell(metric: row[i])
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
      ),
    );
  }
}

class _MetricCell extends StatelessWidget {
  const _MetricCell({required this.metric});

  final ProjectsMetric metric;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final body = Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.lg + 2,
        AppSpacing.lg,
        AppSpacing.lg + 2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  metric.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.small.copyWith(
                    color: cs.mutedForeground,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (metric.selected) ...[
                const SizedBox(width: AppSpacing.sm),
                const ShadBadge.secondary(child: Text('Filtered')),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              metric.value,
              style: tt.h3.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (metric.detail != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              metric.detail!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tt.muted.copyWith(fontSize: 12),
            ),
          ],
        ],
      ),
    );
    if (metric.onTap == null) return body;
    return Material(
      color: metric.selected ? cs.muted : Colors.transparent,
      child: InkWell(onTap: metric.onTap, hoverColor: cs.accent, child: body),
    );
  }
}
