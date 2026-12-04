import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/layout/project_tabs.dart';
import '../../../routes/routes.dart';

/// Shortcuts for the site engineer's most frequent jobs on a site: four
/// equal shadcn ghost buttons (icon over label) in the card footer —
/// thumb-sized on Android, compact on desktop.
class ProjectsSiteActions extends StatelessWidget {
  const ProjectsSiteActions({super.key, required this.projectId});

  final int projectId;

  @override
  Widget build(BuildContext context) {
    final actions = <(IconData, String, String)>[
      (
        LucideIcons.notebookPen,
        'Daily report',
        '${AppRoutes.dailyReportNew}?projectId=$projectId',
      ),
      (
        LucideIcons.listChecks,
        'To-dos',
        AppRoutes.projectTab(projectId, ProjectTab.schedule),
      ),
      (
        LucideIcons.idCard,
        'Attendance',
        '${AppRoutes.attendance}?projectId=$projectId',
      ),
      (
        LucideIcons.package,
        'Materials',
        '${AppRoutes.materialRequestNew}?projectId=$projectId',
      ),
    ];
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: Row(
        children: [
          for (final (icon, label, path) in actions)
            Expanded(
              child: _ShortcutTile(
                icon: icon,
                label: label,
                onTap: () => context.go(path),
              ),
            ),
        ],
      ),
    );
  }
}

/// Ghost-button-like tile whose label can shrink in narrow columns.
class _ShortcutTile extends StatefulWidget {
  const _ShortcutTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  State<_ShortcutTile> createState() => _ShortcutTileState();
}

class _ShortcutTileState extends State<_ShortcutTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final cs = theme.colorScheme;
    return Semantics(
      button: true,
      label: widget.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            decoration: BoxDecoration(
              color: _hover ? cs.accent : null,
              borderRadius: theme.radius,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icon, size: 18, color: cs.foreground),
                const SizedBox(height: AppSpacing.xs + 2),
                Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.small.copyWith(
                    fontSize: 12,
                    color: cs.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
