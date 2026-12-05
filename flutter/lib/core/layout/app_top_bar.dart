import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../data/services/local_settings_service.dart';
import '../../data/services/session_service.dart';
import '../../routes/routes.dart';
import '../constants/app_colors.dart';
import '../constants/app_fonts.dart';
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
    final settings = context.watch<LocalSettingsService>();
    final accentColor = isDark
        ? settings.accent.light
        : settings.accent.onLightSurface;
    final subtitle = _subtitleFor(current.label, eyebrow);
    final hasSubtitle = subtitle.isNotEmpty;
    final activeRole = session.activeRole;
    final hasMultipleRoles = session.roles.length > 1;

    return Material(
      color: cs.surface,
      child: SafeArea(
        bottom: false,
        child: ClipRect(
          child: CustomPaint(
            painter: _TopBarRulerPainter(lineColor: cs.outlineVariant),
            child: Container(
              height: height,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: cs.outlineVariant, width: 1.5),
                ),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: wide ? AppSpacing.xl : AppSpacing.md,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final showRoleBadge =
                      wide && activeRole != null && constraints.maxWidth >= 860;
                  final showDate = wide && constraints.maxWidth >= 660;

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
                                borderRadius: BorderRadius.zero,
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
                                fontFamily: 'BarlowCondensed',
                                fontFamilyFallback: AppFonts.fallback,
                                fontSize: wide ? 21 : 18.5,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                                letterSpacing: 0.2,
                                height: 1.08,
                              ),
                            ),
                            if (hasSubtitle) ...[
                              const SizedBox(height: 2),
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Barlow',
                                  fontFamilyFallback: AppFonts.fallback,
                                  fontSize: 12.5,
                                  color: cs.onSurfaceVariant,
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (showRoleBadge) ...[
                        const SizedBox(width: AppSpacing.md),
                        _ActiveRoleTag(
                          roleLabel: activeRole.label,
                          accentColor: accentColor,
                          canSwitch: hasMultipleRoles,
                          onSwitch: hasMultipleRoles
                              ? () => context.go(AppRoutes.chooseRole)
                              : null,
                        ),
                      ],
                      if (showDate) ...[
                        const SizedBox(width: AppSpacing.md),
                        Container(
                          width: 1,
                          height: 20,
                          color: cs.outlineVariant,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        const _HeaderDateLabel(),
                        const SizedBox(width: AppSpacing.md),
                        Container(
                          width: 1,
                          height: 20,
                          color: cs.outlineVariant,
                        ),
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

class _ActiveRoleTag extends StatelessWidget {
  const _ActiveRoleTag({
    required this.roleLabel,
    required this.accentColor,
    required this.canSwitch,
    this.onSwitch,
  });

  final String roleLabel;
  final Color accentColor;
  final bool canSwitch;
  final VoidCallback? onSwitch;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tag = Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(border: Border.all(color: cs.outlineVariant)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 5, height: 5, color: accentColor),
          const SizedBox(width: 7),
          Text(
            roleLabel.toUpperCase(),
            style: TextStyle(
              fontFamily: 'Barlow',
              fontFamilyFallback: AppFonts.fallback,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: cs.onSurfaceVariant,
              letterSpacing: 0.9,
              height: 1.1,
            ),
          ),
          if (canSwitch) ...[
            const SizedBox(width: 6),
            Icon(
              LucideIcons.arrowLeftRight,
              size: 12,
              color: cs.onSurfaceVariant,
            ),
          ],
        ],
      ),
    );

    if (!canSwitch || onSwitch == null) return tag;

    return Tooltip(
      message: 'Switch active role',
      child: Material(
        color: Colors.transparent,
        child: InkWell(onTap: onSwitch, child: tag),
      ),
    );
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(LucideIcons.calendar, size: 13, color: cs.onSurfaceVariant),
        const SizedBox(width: 6),
        Text(
          formatted,
          maxLines: 1,
          style: TextStyle(
            fontFamily: 'Barlow',
            fontFamilyFallback: AppFonts.fallback,
            fontFeatures: const [FontFeature.tabularFigures()],
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: cs.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Subtle architectural scale ticks along the bottom edge of the top bar.
class _TopBarRulerPainter extends CustomPainter {
  const _TopBarRulerPainter({required this.lineColor});
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final tickPaint = Paint()
      ..color = lineColor.withValues(alpha: 0.45)
      ..strokeWidth = 1.0;

    final gridPaint = Paint()
      ..color = lineColor.withValues(alpha: 0.16)
      ..strokeWidth = 1.0;

    // Subtle vertical plumb lines every 128px
    for (var x = 128.0; x < size.width; x += 128.0) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    // Graduated scale ticks along the bottom border
    var i = 0;
    for (var x = 32.0; x < size.width; x += 32.0) {
      final tickH = (i % 4 == 0) ? 6.0 : 3.0;
      canvas.drawLine(
        Offset(x, size.height - tickH),
        Offset(x, size.height),
        tickPaint,
      );
      i++;
    }
  }

  @override
  bool shouldRepaint(covariant _TopBarRulerPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor;
}
