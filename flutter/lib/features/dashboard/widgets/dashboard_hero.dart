import 'package:flutter/material.dart';

import '../../../core/constants/app_radii.dart';
import '../../../core/constants/app_spacing.dart';

/// The dashboard's greeting banner with summary and quick actions.
class DashboardHero extends StatelessWidget {
  const DashboardHero({
    super.key,
    required this.greeting,
    required this.summary,
    required this.actions,
  });

  final String greeting;
  final String summary;

  /// (icon, label, onTap); the first is the primary action.
  final List<(IconData, String, VoidCallback)> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 560;
        final buttons = [
          for (final (i, (icon, label, onTap)) in actions.indexed)
            i == 0
                ? FilledButton.icon(
                    onPressed: onTap,
                    icon: Icon(icon, size: 18),
                    label: Text(label),
                  )
                : OutlinedButton.icon(
                    onPressed: onTap,
                    icon: Icon(icon, size: 18),
                    label: Text(label),
                  ),
        ];

        return Container(
          padding: EdgeInsets.all(compact ? AppSpacing.lg : AppSpacing.xl),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: AppRadii.mdAll,
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: textTheme.headlineSmall?.copyWith(color: cs.onSurface),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                summary,
                style: textTheme.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
              if (buttons.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: buttons,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
