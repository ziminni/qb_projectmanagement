import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radii.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/utils/page_padding.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../viewmodels/notifications_viewmodel.dart';
import '../widgets/dashboard_notification_tile.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NotificationsViewModel(
        session: getIt(),
        notifications: getIt(),
        service: getIt(),
      )..load(),
      builder: (context, _) {
        final vm = context.watch<NotificationsViewModel>();
        if (vm.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (vm.items.isEmpty) {
          return const AppEmptyState(
            message: 'No notifications yet.',
            icon: Icons.notifications_none,
          );
        }
        final theme = Theme.of(context);
        final cs = theme.colorScheme;
        final unreadCount = vm.items.where((n) => !n.isRead).length;

        return LayoutBuilder(
          builder: (context, constraints) {
            final pad = pagePadding(context);
            final compact = (constraints.maxWidth - pad.horizontal) < 480;
            final summaryText = Text(
              unreadCount == 0
                  ? '${vm.items.length} notification${vm.items.length == 1 ? '' : 's'} · all read'
                  : '$unreadCount unread of ${vm.items.length}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            );
            final markReadButton = TextButton.icon(
              onPressed: vm.hasUnread ? vm.markAllRead : null,
              icon: const Icon(Icons.done_all, size: 16),
              label: const Text('Mark all as read'),
            );

            return ListView(
              padding: pad,
              children: [
                Material(
                  color: cs.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadii.mdAll,
                    side: BorderSide(color: cs.outlineVariant),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSunken,
                          border: Border(
                            bottom: BorderSide(color: cs.outlineVariant),
                          ),
                        ),
                        child: compact
                            ? Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: AppSpacing.sm,
                                runSpacing: AppSpacing.xs,
                                children: [summaryText, markReadButton],
                              )
                            : Row(
                                children: [
                                  Expanded(child: summaryText),
                                  markReadButton,
                                ],
                              ),
                      ),
                      for (final (i, n) in vm.items.indexed) ...[
                        if (i > 0) Divider(height: 1, color: cs.outlineVariant),
                        DashboardNotificationTile(
                          notification: n,
                          onTap: () async {
                            await vm.markRead(n);
                            if (n.link != null && context.mounted) {
                              context.go(n.link!);
                            }
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
