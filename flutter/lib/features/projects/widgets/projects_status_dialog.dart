import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../data/models/project.dart';
import 'projects_ui.dart';

/// Picks the next project status from the allowed transitions in a shadcn
/// dialog: each option is a tile that spells out its consequence; the
/// irreversible "Closed" is marked destructive.
class ProjectsStatusDialog extends StatelessWidget {
  const ProjectsStatusDialog({
    super.key,
    required this.current,
    required this.options,
  });

  final ProjectStatus current;
  final List<ProjectStatus> options;

  static Future<ProjectStatus?> show(
    BuildContext context, {
    required ProjectStatus current,
    required List<ProjectStatus> options,
  }) => showShadDialog<ProjectStatus>(
    context: context,
    builder: (_) => ProjectsStatusDialog(current: current, options: options),
  );

  String _hint(ProjectStatus s) => switch (s) {
    ProjectStatus.ongoing => 'Site reports, requests and billings open up.',
    ProjectStatus.onHold => 'Pause work; it can return to Ongoing.',
    ProjectStatus.completed => 'Work is done; retention can be released.',
    ProjectStatus.closed => 'Closeout finished. This cannot be undone.',
    ProjectStatus.requested ||
    ProjectStatus.changesRequested ||
    ProjectStatus.siteEngineerPending ||
    ProjectStatus.accepted => '',
  };

  @override
  Widget build(BuildContext context) {
    final tt = ShadTheme.of(context).textTheme;
    return ShadDialog(
      constraints: const BoxConstraints(maxWidth: 460),
      title: const Text('Change status'),
      description: Row(
        children: [
          Text('Currently', style: tt.muted),
          const SizedBox(width: AppSpacing.sm),
          Flexible(child: ProjectsStatusBadge(status: current)),
        ],
      ),
      actions: [
        ShadButton.outline(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final s in options) ...[
              _Option(
                label: s.label,
                hint: _hint(s),
                destructive: s == ProjectStatus.closed,
                onTap: () => Navigator.of(context).pop(s),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}

class _Option extends StatefulWidget {
  const _Option({
    required this.label,
    required this.hint,
    required this.destructive,
    required this.onTap,
  });

  final String label;
  final String hint;
  final bool destructive;
  final VoidCallback onTap;

  @override
  State<_Option> createState() => _OptionState();
}

class _OptionState extends State<_Option> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final accent = widget.destructive ? cs.destructive : cs.foreground;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md + 2,
          ),
          decoration: BoxDecoration(
            color: _hover ? cs.accent : null,
            borderRadius: theme.radius,
            border: Border.all(
              color: widget.destructive
                  ? cs.destructive.withValues(alpha: 0.5)
                  : cs.border,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label,
                      style: tt.small.copyWith(fontSize: 14, color: accent),
                    ),
                    if (widget.hint.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(widget.hint, style: tt.muted.copyWith(fontSize: 13)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Icon(LucideIcons.arrowRight, size: 16, color: cs.mutedForeground),
            ],
          ),
        ),
      ),
    );
  }
}
