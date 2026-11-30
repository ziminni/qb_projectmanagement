import 'package:flutter/material.dart';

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
    ApprovalKind.todoVerification => Icons.fact_check_outlined,
    ApprovalKind.dailyReport => Icons.edit_note_outlined,
    ApprovalKind.materialRequest => Icons.inventory_2_outlined,
    ApprovalKind.equipmentRequest => Icons.handyman_outlined,
    ApprovalKind.payroll => Icons.badge_outlined,
    ApprovalKind.laborerRequest => Icons.engineering_outlined,
    ApprovalKind.variationOrder => Icons.difference_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: Icon(iconFor(kind), size: 18, color: cs.onSurfaceVariant),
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.surfaceSunken,
              borderRadius: AppRadii.smAll,
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Text(
              '$count',
              style: AppTextStyles.numeric.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: cs.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: cs.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
