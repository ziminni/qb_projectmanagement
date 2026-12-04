import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radii.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../data/services/approval_inbox.dart';

/// One kind of pending work on the dashboard, opening the inbox filtered to
/// that kind.
class DashboardWaitingRow extends StatelessWidget {
  const DashboardWaitingRow({
    super.key,
    required this.kind,
    required this.count,
    required this.onTap,
  });

  final ApprovalKind kind;
  final int count;
  final VoidCallback onTap;

  static IconData iconFor(ApprovalKind kind) => switch (kind) {
    ApprovalKind.todoVerification => LucideIcons.fileCheck,
    ApprovalKind.dailyReport => LucideIcons.clipboardList,
    ApprovalKind.materialRequest => LucideIcons.package,
    ApprovalKind.equipmentRequest => LucideIcons.wrench,
    ApprovalKind.payroll => LucideIcons.wallet,
    ApprovalKind.laborerRequest => LucideIcons.hardHat,
    ApprovalKind.variationOrder => LucideIcons.gitCompare,
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hasShad = ShadTheme.maybeOf(context) != null;
    final countBadge = hasShad
        ? ShadBadge.secondary(
            child: Text('$count', style: AppTextStyles.numeric),
          )
        : Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.surfaceSunken,
              borderRadius: AppRadii.smAll,
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Text(
              '$count',
              style: AppTextStyles.numeric.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: cs.onSurface,
              ),
            ),
          );

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: Icon(iconFor(kind), size: 16, color: cs.onSurfaceVariant),
      title: Text(
        kind.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: cs.onSurface,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          countBadge,
          const SizedBox(width: 6),
          Icon(LucideIcons.chevronRight, size: 16, color: cs.onSurfaceVariant),
        ],
      ),
    );
  }
}
