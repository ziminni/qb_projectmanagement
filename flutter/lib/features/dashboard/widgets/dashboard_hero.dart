import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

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
    final shad = ShadTheme.maybeOf(context);
    if (shad != null) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 560;
          final buttons = [
            for (final (i, (icon, label, onTap)) in actions.indexed)
              i == 0
                  ? ShadButton(
                      size: ShadButtonSize.sm,
                      onPressed: onTap,
                      leading: Icon(icon, size: 15),
                      child: Text(label),
                    )
                  : ShadButton.outline(
                      size: ShadButtonSize.sm,
                      onPressed: onTap,
                      leading: Icon(icon, size: 15),
                      child: Text(label),
                    ),
          ];
          return ShadCard(
            padding: EdgeInsets.all(compact ? AppSpacing.lg : AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(greeting, style: shad.textTheme.h3),
                const SizedBox(height: AppSpacing.xxs),
                Text(summary, style: shad.textTheme.muted),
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

    // ponytail: fallback for isolated MaterialApp widget tests
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: AppRadii.lgAll,
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(greeting, style: textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(summary, style: textTheme.bodyMedium),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final (i, (icon, label, onTap)) in actions.indexed)
                  i == 0
                      ? FilledButton.icon(
                          onPressed: onTap,
                          icon: Icon(icon, size: 16),
                          label: Text(label),
                        )
                      : OutlinedButton.icon(
                          onPressed: onTap,
                          icon: Icon(icon, size: 16),
                          label: Text(label),
                        ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
