import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../data/services/local_settings_service.dart';
import '../../data/services/session_service.dart';
import '../constants/app_colors.dart';
import '../constants/app_fonts.dart';
import '../constants/app_radii.dart';
import '../constants/app_spacing.dart';
import 'app_notification_button.dart';
import 'role_navigation.dart';

/// The title the shell's header is showing, so a page's own header can
/// skip repeating it.
class AppShellTitle extends InheritedWidget {
  const AppShellTitle({super.key, required this.title, required super.child});

  final String title;

  static String? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppShellTitle>()?.title;

  @override
  bool updateShouldNotify(AppShellTitle old) => old.title != title;
}

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    required this.session,
    required this.current,
    required this.eyebrow,
    required this.isNested,
    required this.wide,
  });

  final SessionService session;
  final RoleDestination current;
  final String eyebrow;
  final bool isNested;
  final bool wide;

  static const height = 64.0;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    // Keep watching LocalSettingsService so appearance switches rebuild cleanly.
    context.watch<LocalSettingsService>();
    final subtitle = _subtitleFor(current.label, eyebrow);
    final hasSubtitle = subtitle.isNotEmpty;

    return Material(
      color: cs.surface,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: cs.outlineVariant)),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: wide ? AppSpacing.xl : AppSpacing.md,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final showDate = wide && constraints.maxWidth >= 640;
              return Row(
                children: [
                  if (!wide) ...[
                    SizedBox(
                      width: 36,
                      height: 36,
                      child: IconButton(
                        tooltip: 'Open navigation menu',
                        onPressed: () => Scaffold.of(context).openDrawer(),
                        padding: EdgeInsets.zero,
                        style: IconButton.styleFrom(
                          backgroundColor: isDark
                              ? cs.surfaceContainer
                              : AppColors.surfaceSunken,
                          foregroundColor: cs.onSurface,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadii.smAll,
                            side: BorderSide(color: cs.outlineVariant),
                          ),
                        ),
                        icon: const Icon(LucideIcons.panelLeft, size: 17),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          current.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppFonts.body,
                            fontSize: wide ? 17 : 15.5,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                            letterSpacing: -0.2,
                            height: 1.2,
                          ),
                        ),
                        if (hasSubtitle) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppFonts.body,
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (showDate) ...[
                    const SizedBox(width: AppSpacing.md),
                    const _HeaderDateLabel(),
                    const SizedBox(width: AppSpacing.md),
                    Container(width: 1, height: 18, color: cs.outlineVariant),
                    const SizedBox(width: AppSpacing.md),
                  ] else
                    const SizedBox(width: AppSpacing.sm),
                  AppNotificationButton(
                    userId: session.user!.id,
                    compact: !wide,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  static String _subtitleFor(String label, String eyebrow) {
    switch (label.toLowerCase()) {
      case 'dashboard':
        return 'Track active projects, schedules, and approvals.';
      case 'approvals':
        return 'Review and act on pending project items.';
      case 'my projects':
      case 'my sites':
        return 'Monitor project progress, schedules, and site status.';
      case 'purchasing':
        return 'Manage material requests, purchase orders, and deliveries.';
      case 'billing':
      case 'billings and payments':
      case 'billings':
        return 'Track progress billings, collections, and statements.';
      case 'variation orders':
        return 'Review scope changes and revised contract amounts.';
      case 'reports':
        return 'Single-project executive summary across schedule, DUPA costs, billing, procurement, and site activity.';
      case 'import & export':
        return 'Export blank DPWH Gantt chart and DUPA Excel templates.';
      case 'user management':
        return 'Manage staff directory, roles, and access permissions.';
      case 'equipment list':
        return 'Manage Queen Builders tools and machinery available to borrow on site.';
      case 'audit log':
        return 'Track approvals, orders, deliveries, payments, and admin changes.';
      case 'system health':
        return 'Monitor database status, storage usage, and POS sync outbox.';
      case 'backups':
        return 'Create verified snapshots, download archives, and manage retention.';
      case 'security':
        return 'Monitor active sessions, login attempts, and security policies.';
      case 'settings':
        return 'Configure workspace and device preferences.';
      default:
        return eyebrow;
    }
  }
}

class _HeaderDateLabel extends StatelessWidget {
  const _HeaderDateLabel();

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final formatted =
        '${_weekdays[now.weekday - 1]}, ${_months[now.month - 1]} ${now.day}, ${now.year}';
    return Text(
      formatted,
      maxLines: 1,
      style: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: cs.onSurfaceVariant,
      ),
    );
  }
}
