import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';

/// Monochrome section card: clean typographic header, optional trailing
/// control, and 1px hairline border — no decorative colored icon boxes.
class AppSectionCard extends StatelessWidget {
  const AppSectionCard({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    required this.child,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(20, 4, 20, 20),
  });

  final String title;
  final String? subtitle;

  /// Accepted for API compatibility; omitted visually to strip icon clutter.
  final IconData? icon;
  final Widget child;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final flush = padding == EdgeInsets.zero;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final headerText = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: textTheme.bodySmall),
                    ],
                  ],
                );
                if (trailing == null) return headerText;
                if (constraints.maxWidth < 420) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      headerText,
                      const SizedBox(height: AppSpacing.sm),
                      trailing!,
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: headerText),
                    const SizedBox(width: AppSpacing.md),
                    trailing!,
                  ],
                );
              },
            ),
          ),
          if (flush) const Divider(height: 1),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}
