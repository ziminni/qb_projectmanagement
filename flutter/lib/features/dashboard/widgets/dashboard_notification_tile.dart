import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/app_notification.dart';

class DashboardNotificationTile extends StatelessWidget {
  const DashboardNotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final n = notification;
    return Material(
      color: n.isRead ? Colors.transparent : AppColors.surfaceSunken,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 4,
        ),
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: n.isRead ? Colors.transparent : cs.onSurface,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Icon(
              Icons.notifications_none_rounded,
              size: 18,
              color: n.isRead ? cs.onSurfaceVariant : cs.onSurface,
            ),
          ],
        ),
        title: Text(
          n.message,
          style: TextStyle(
            fontSize: 14,
            fontWeight: n.isRead ? FontWeight.w400 : FontWeight.w600,
            color: cs.onSurface,
          ),
        ),
        subtitle: n.createdAt == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  Formatters.dateTime(n.createdAt!.toLocal()),
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
              ),
        trailing: n.link == null
            ? null
            : Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: cs.onSurfaceVariant,
              ),
      ),
    );
  }
}
