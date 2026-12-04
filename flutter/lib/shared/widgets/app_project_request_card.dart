import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/project.dart';
import 'app_info_row.dart';

/// A project request sent to a site engineer or client, with Accept and
/// Decline, and Request changes when [onRequestChanges] is set (clients).
/// [showAmount] is set for the client, who agrees to the price; site
/// engineers never see it.
class AppProjectRequestCard extends StatelessWidget {
  const AppProjectRequestCard({
    super.key,
    required this.project,
    required this.showAmount,
    required this.busy,
    required this.onAccept,
    required this.onDecline,
    this.onRequestChanges,
  });

  final Project project;
  final bool showAmount;
  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final VoidCallback? onRequestChanges;

  @override
  Widget build(BuildContext context) {
    final shad = ShadTheme.of(context);
    final cs = shad.colorScheme;
    return ShadCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShadBadge.outline(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(LucideIcons.mail, size: 13),
                const SizedBox(width: AppSpacing.xs),
                const Text('New project request'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(project.name, style: shad.textTheme.large),
          const SizedBox(height: 2),
          Text(
            '${project.code} · ${project.location}',
            style: shad.textTheme.muted,
          ),
          const SizedBox(height: AppSpacing.md),
          const ShadSeparator.horizontal(margin: EdgeInsets.zero),
          const SizedBox(height: AppSpacing.md),
          AppInfoRow(
            label: 'Schedule',
            value: Formatters.dateRange(
              project.startDate,
              project.targetEndDate,
            ),
          ),
          if (showAmount)
            AppInfoRow(
              label: 'Contract amount',
              value: Formatters.peso(project.contractAmount),
            ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ShadButton(
                size: ShadButtonSize.sm,
                enabled: !busy,
                onPressed: onAccept,
                leading: const Icon(LucideIcons.check, size: 15),
                child: const Text('Accept'),
              ),
              if (onRequestChanges != null)
                ShadButton.outline(
                  size: ShadButtonSize.sm,
                  enabled: !busy,
                  onPressed: onRequestChanges,
                  leading: const Icon(LucideIcons.filePenLine, size: 15),
                  child: const Text('Request changes'),
                ),
              ShadButton.ghost(
                size: ShadButtonSize.sm,
                enabled: !busy,
                foregroundColor: cs.destructive,
                hoverForegroundColor: cs.destructive,
                onPressed: onDecline,
                leading: Icon(LucideIcons.x, size: 15, color: cs.destructive),
                child: const Text('Decline'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
