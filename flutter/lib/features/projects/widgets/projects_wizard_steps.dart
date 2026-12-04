import 'package:flutter/material.dart';

import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/constants/app_spacing.dart';

/// One step of the project wizard.
typedef WizardStep = ({String title, String subtitle, IconData icon});

/// Horizontal stepper above the form. Wide screens show each step's title
/// joined by hairlines; phones show numbered dots and the current title.
/// Finished steps can be tapped to go back.
class ProjectsWizardSteps extends StatelessWidget {
  const ProjectsWizardSteps({
    super.key,
    required this.steps,
    required this.current,
    required this.onTap,
    this.compact = false,
  });

  final List<WizardStep> steps;
  final int current;
  final ValueChanged<int> onTap;
  final bool compact;

  Widget _dot(BuildContext context, int i) {
    final cs = ShadTheme.of(context).colorScheme;
    final done = i < current;
    final active = i == current;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done || active ? cs.primary : cs.background,
        border: Border.all(color: done || active ? cs.primary : cs.border),
      ),
      child: done
          ? Icon(LucideIcons.check, size: 14, color: cs.primaryForeground)
          : Text(
              '${i + 1}',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: active ? cs.primaryForeground : cs.mutedForeground,
              ),
            ),
    );
  }

  Widget _line(BuildContext context, int i) {
    final cs = ShadTheme.of(context).colorScheme;
    return Expanded(
      child: Container(
        height: 1,
        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        color: i <= current ? cs.primary : cs.border,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;

    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (final (i, _) in steps.indexed) ...[
                if (i > 0) _line(context, i),
                InkWell(
                  customBorder: const CircleBorder(),
                  onTap: i < current ? () => onTap(i) : null,
                  child: _dot(context, i),
                ),
              ],
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        for (final (i, s) in steps.indexed) ...[
          if (i > 0) _line(context, i),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: i < current ? () => onTap(i) : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _dot(context, i),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    s.title,
                    style: textTheme.small.copyWith(
                      fontWeight: i == current
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: i > current ? cs.mutedForeground : cs.foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
