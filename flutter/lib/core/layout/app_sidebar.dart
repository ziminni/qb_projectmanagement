import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/models/app_role.dart';
import '../../data/models/progress_billing.dart';
import '../../data/models/user.dart';
import '../../data/models/variation_order.dart';
import '../../data/repositories/billing_repository.dart';
import '../../data/repositories/project_repository.dart';
import '../../data/services/approval_inbox.dart';
import '../../data/services/local_settings_service.dart';
import '../../data/services/notification_preferences_service.dart';
import '../../data/services/notification_service.dart';
import '../../features/auth/widgets/profile_dialog.dart';
import '../../routes/routes.dart';
import '../../shared/widgets/qb_logo.dart';
import '../constants/app_fonts.dart';
import '../constants/app_spacing.dart';
import '../di/service_locator.dart';
import 'app_sidebar_item.dart';
import 'app_top_bar.dart';
import 'role_navigation.dart';

/// Architectural navigation sidebar for Queen Builders CPMS:
/// subtle drafting grid + graduated rail ticks, 64px square-plaqued brand
/// header aligned with [AppTopBar], ruled section headings, pinned Settings
/// row, and chamfered-stamp user dossier footer.
class AppSidebar extends StatefulWidget {
  const AppSidebar({
    super.key,
    required this.destinations,
    required this.selected,
    required this.onSelect,
    required this.user,
    required this.role,
    this.compact = false,
    this.finish = SidebarFinish.obsidian,
    this.accent = AppAccentPalette.gold,
    this.onExpand,
    this.onCollapse,
    this.onSignOut,
  });

  final List<RoleDestination> destinations;
  final int selected;
  final ValueChanged<int> onSelect;
  final User user;
  final AppRole role;
  final bool compact;
  final SidebarFinish finish;
  final AppAccentPalette accent;
  final VoidCallback? onExpand;
  final VoidCallback? onCollapse;
  final VoidCallback? onSignOut;

  static const fullWidth = 260.0;
  static const compactWidth = 76.0;

  @override
  State<AppSidebar> createState() => _AppSidebarState();
}

class _AppSidebarState extends State<AppSidebar> {
  final _prefs = getIt<NotificationPreferencesService>();
  final _notifications = getIt<NotificationService>();
  Map<String, int> _badges = const {};

  @override
  void initState() {
    super.initState();
    _prefs.addListener(_onChanged);
    _notifications.addListener(_onChanged);
    _refreshBadges();
  }

  @override
  void didUpdateWidget(AppSidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.role != widget.role ||
        oldWidget.user.id != widget.user.id ||
        oldWidget.selected != widget.selected) {
      _refreshBadges();
    }
  }

  @override
  void dispose() {
    _prefs.removeListener(_onChanged);
    _notifications.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() => _refreshBadges();

  Future<void> _refreshBadges() async {
    if (!_prefs.showSidebarRequestBadges) {
      if (_badges.isNotEmpty && mounted) setState(() => _badges = const {});
      return;
    }
    if (widget.role == AppRole.owner) {
      try {
        final items = await getIt<ApprovalInbox>().pendingFor(
          widget.user.id,
          widget.role,
        );
        final materialRequests = items
            .where((i) => i.kind == ApprovalKind.materialRequest)
            .length;
        if (!mounted) return;
        setState(() {
          _badges = {
            AppRoutes.approvals: items.length,
            AppRoutes.requestQueue: materialRequests,
          };
        });
      } catch (_) {
        // Keep existing counts on transient load errors.
      }
      return;
    }
    if (widget.role == AppRole.client) {
      try {
        final projects = await getIt<ProjectRepository>().getProjectsFor(
          widget.user.id,
          AppRole.client,
        );
        final projectIds = projects.map((p) => p.id).toList();
        if (projectIds.isEmpty) {
          if (_badges.isNotEmpty && mounted) setState(() => _badges = const {});
          return;
        }
        final billing = getIt<BillingRepository>();
        final results = await Future.wait([
          billing.getVariationOrders(
            projectIds: projectIds,
            statuses: const [VariationOrderStatus.pendingClient],
          ),
          billing.getBillings(
            projectIds: projectIds,
            statuses: const [BillingStatus.pendingClient],
          ),
        ]);
        final pendingVos = (results[0] as List<VariationOrder>).length;
        final pendingBillings = (results[1] as List<ProgressBilling>).length;
        if (!mounted) return;
        setState(() {
          _badges = {
            AppRoutes.clientVariationOrders: pendingVos,
            AppRoutes.clientBillings: pendingBillings,
          };
        });
      } catch (_) {
        // Keep existing counts on transient load errors.
      }
      return;
    }
    if (_badges.isNotEmpty && mounted) setState(() => _badges = const {});
  }

  @override
  Widget build(BuildContext context) {
    final compact = widget.compact;
    final destinations = widget.destinations;
    final selected = widget.selected;
    final user = widget.user;
    final role = widget.role;
    final onSelect = widget.onSelect;
    final finish = widget.finish;
    final accent = widget.accent;
    final settingsIndex = destinations.indexWhere(
      (d) => d.path == AppRoutes.settings || d.path == AppRoutes.adminSettings,
    );
    final mainIndices = [
      for (var i = 0; i < destinations.length; i++)
        if (i != settingsIndex) i,
    ];
    final headingAccent = finish.isDark
        ? accent.light.withValues(alpha: 0.82)
        : accent.onLightSurface;

    return ClipRect(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOutCubic,
        width: compact ? AppSidebar.compactWidth : AppSidebar.fullWidth,
        decoration: BoxDecoration(
          color: finish.background,
          border: Border(right: BorderSide(color: finish.divider, width: 1)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final showCompact = compact || constraints.maxWidth < 180;
            return Material(
              color: finish.background,
              child: SafeArea(
                right: false,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    IgnorePointer(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _SidebarGridPainter(
                            divider: finish.divider,
                            isLight: !finish.isDark,
                          ),
                        ),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SidebarBrandHeader(
                          collapsed: showCompact,
                          roleLabel: role.label,
                          finish: finish,
                          accent: accent,
                          onExpand: widget.onExpand,
                          onCollapse: widget.onCollapse,
                        ),
                        Expanded(
                          child: GestureDetector(
                            key: const ValueKey('sidebar-free-space'),
                            behavior: HitTestBehavior.translucent,
                            onTap: compact ? widget.onExpand : null,
                            child: ScrollConfiguration(
                              behavior: ScrollConfiguration.of(
                                context,
                              ).copyWith(scrollbars: false),
                              child: ListView(
                                padding: showCompact
                                    ? const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.md,
                                        vertical: AppSpacing.md,
                                      )
                                    : const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.md,
                                        vertical: AppSpacing.lg,
                                      ),
                                children: [
                                  for (
                                    var pos = 0;
                                    pos < mainIndices.length;
                                    pos++
                                  ) ...[
                                    if (destinations[mainIndices[pos]].group !=
                                            null &&
                                        (pos == 0 ||
                                            destinations[mainIndices[pos - 1]]
                                                    .group !=
                                                destinations[mainIndices[pos]]
                                                    .group))
                                      showCompact
                                          ? (pos == 0
                                                ? const SizedBox.shrink()
                                                : Padding(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          vertical:
                                                              AppSpacing.sm,
                                                        ),
                                                    child: Divider(
                                                      height: 1,
                                                      color: finish.divider,
                                                    ),
                                                  ))
                                          : _GroupHeading(
                                              destinations[mainIndices[pos]]
                                                  .group!,
                                              first: pos == 0,
                                              color: headingAccent,
                                              ruleColor: finish.divider,
                                            ),
                                    AppSidebarItem(
                                      icon: destinations[mainIndices[pos]].icon,
                                      label:
                                          destinations[mainIndices[pos]].label,
                                      selected: mainIndices[pos] == selected,
                                      compact: showCompact,
                                      finish: finish,
                                      accent: accent,
                                      badgeCount:
                                          _prefs.showSidebarRequestBadges
                                          ? (_badges[destinations[mainIndices[pos]]
                                                    .path] ??
                                                0)
                                          : 0,
                                      onTap: () => onSelect(mainIndices[pos]),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (settingsIndex != -1) ...[
                          Divider(color: finish.divider, height: 1),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.md,
                              AppSpacing.sm,
                              AppSpacing.md,
                              AppSpacing.sm,
                            ),
                            child: AppSidebarItem(
                              key: const ValueKey('sidebar-pinned-settings'),
                              icon: destinations[settingsIndex].icon,
                              label: destinations[settingsIndex].label,
                              selected: settingsIndex == selected,
                              compact: showCompact,
                              finish: finish,
                              accent: accent,
                              onTap: () => onSelect(settingsIndex),
                            ),
                          ),
                        ],
                        Divider(color: finish.divider, height: 1),
                        _SidebarUserFooter(
                          user: user,
                          role: role,
                          compact: showCompact,
                          finish: finish,
                          accent: accent,
                          onSignOut: widget.onSignOut,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SidebarBrandHeader extends StatelessWidget {
  const _SidebarBrandHeader({
    required this.collapsed,
    required this.roleLabel,
    required this.finish,
    required this.accent,
    this.onExpand,
    this.onCollapse,
  });

  final bool collapsed;
  final String roleLabel;
  final SidebarFinish finish;
  final AppAccentPalette accent;
  final VoidCallback? onExpand;
  final VoidCallback? onCollapse;

  @override
  Widget build(BuildContext context) {
    final markerColor = finish.isDark ? accent.light : accent.onLightSurface;
    final logoPlaque = Container(
      width: 36,
      height: 36,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF8F5),
        border: Border.all(color: finish.divider, width: 1),
      ),
      child: Image.asset(
        QbLogo.asset,
        width: 28,
        height: 28,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        semanticLabel: 'Queen Builders logo',
      ),
    );

    final brandContent = Padding(
      padding: EdgeInsets.symmetric(horizontal: collapsed ? 4 : 6, vertical: 4),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: collapsed ? Alignment.center : Alignment.centerLeft,
        child: collapsed
            ? logoPlaque
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  logoPlaque,
                  const SizedBox(width: 10),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'QUEEN BUILDERS',
                        style: TextStyle(
                          fontFamily: 'BarlowCondensed',
                          fontFamilyFallback: AppFonts.fallback,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: finish.selectedText,
                          letterSpacing: 0.9,
                          height: 1.05,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(width: 4, height: 4, color: markerColor),
                          const SizedBox(width: 6),
                          Text(
                            roleLabel.toUpperCase(),
                            style: TextStyle(
                              fontFamily: 'Barlow',
                              fontFamilyFallback: AppFonts.fallback,
                              color: finish.text,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.9,
                              height: 1.15,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );

    final Widget interactiveBrand = collapsed
        ? Tooltip(
            message: 'Expand sidebar',
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                key: const ValueKey('sidebar-logo-expand'),
                onTap: onExpand,
                hoverColor: finish.isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.black.withValues(alpha: 0.05),
                child: brandContent,
              ),
            ),
          )
        : brandContent;

    return Container(
      height: AppTopBar.height,
      decoration: BoxDecoration(
        color: finish.background,
        border: Border(
          bottom: BorderSide(color: finish.divider, width: 1.5),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: collapsed ? 8 : AppSpacing.sm + 2,
      ),
      child: collapsed
          ? Align(alignment: Alignment.center, child: interactiveBrand)
          : Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: interactiveBrand,
                  ),
                ),
                if (onCollapse != null) ...[
                  const SizedBox(width: 6),
                  _ChromeIconButton(
                    key: const ValueKey('sidebar-collapse-btn'),
                    tooltip: 'Collapse sidebar',
                    icon: Icons.chevron_left_rounded,
                    finish: finish,
                    accent: accent,
                    onPressed: onCollapse!,
                  ),
                ],
              ],
            ),
    );
  }
}

class _SidebarUserFooter extends StatelessWidget {
  const _SidebarUserFooter({
    required this.user,
    required this.role,
    required this.compact,
    required this.finish,
    required this.accent,
    this.onSignOut,
  });

  final User user;
  final AppRole role;
  final bool compact;
  final SidebarFinish finish;
  final AppAccentPalette accent;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final name = user.fullName.trim().isEmpty ? user.email : user.fullName;
    final initials = _initials(name);
    final onAccent = accent.onPrimary;
    final activeTextColor = finish.isDark
        ? accent.light
        : accent.onLightSurface;

    if (compact) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md + 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Tooltip(
              message: '$name · ${role.label}',
              child: InkWell(
                onTap: () => showProfileDialog(context),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    border: Border.all(color: finish.divider, width: 1),
                  ),
                  child: CircleAvatar(
                    radius: 15,
                    backgroundColor: finish.raised,
                    foregroundColor: activeTextColor,
                    child: Text(
                      initials,
                      style: TextStyle(
                        fontFamily: 'BarlowCondensed',
                        fontFamilyFallback: AppFonts.fallback,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: activeTextColor,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (onSignOut != null)
              _ChromeIconButton(
                icon: Icons.logout_rounded,
                tooltip: 'Log out',
                finish: finish,
                accent: accent,
                onPressed: onSignOut!,
              ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Material(
        color: finish.raised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: finish.divider, width: 1),
        ),
        child: ListTile(
          dense: true,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          contentPadding: const EdgeInsets.fromLTRB(10, 4, 6, 4),
          horizontalTitleGap: 10,
          onTap: () => showProfileDialog(context),
          leading: ClipPath(
            clipper: const ChamferedSquareClipper(),
            child: Container(
              width: 34,
              height: 34,
              color: accent.primary,
              alignment: Alignment.center,
              child: Text(
                initials,
                style: TextStyle(
                  fontFamily: 'BarlowCondensed',
                  fontFamilyFallback: AppFonts.fallback,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: onAccent,
                ),
              ),
            ),
          ),
          title: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Barlow',
              fontFamilyFallback: AppFonts.fallback,
              color: finish.selectedText,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
          subtitle: Text(
            role.label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Barlow',
              fontFamilyFallback: AppFonts.fallback,
              color: finish.text,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.7,
              height: 1.35,
            ),
          ),
          trailing: onSignOut == null
              ? null
              : _ChromeIconButton(
                  icon: Icons.logout_rounded,
                  tooltip: 'Log out',
                  finish: finish,
                  accent: accent,
                  onPressed: onSignOut!,
                ),
        ),
      ),
    );
  }
}

class _ChromeIconButton extends StatelessWidget {
  const _ChromeIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.finish,
    required this.accent,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final SidebarFinish finish;
  final AppAccentPalette accent;
  final VoidCallback onPressed;

  static const double _size = 30;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _size,
      height: _size,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: _size, height: _size),
        style: IconButton.styleFrom(
          backgroundColor: finish.raised,
          foregroundColor: finish.text,
          hoverColor: finish.isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.06),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
            side: BorderSide(color: finish.divider, width: 1),
          ),
        ),
        icon: Icon(icon, size: 16),
      ),
    );
  }
}

class _SidebarGridPainter extends CustomPainter {
  const _SidebarGridPainter({required this.divider, required this.isLight});

  final Color divider;
  final bool isLight;

  static const double _minorStep = 32;
  static const double _majorStep = 128;

  @override
  void paint(Canvas canvas, Size size) {
    final minor = Paint()
      ..color = divider.withValues(alpha: isLight ? 0.24 : 0.30)
      ..strokeWidth = 1;
    final major = Paint()
      ..color = divider.withValues(alpha: isLight ? 0.45 : 0.55)
      ..strokeWidth = 1;

    for (double x = _minorStep; x < size.width; x += _minorStep) {
      final isMajor = (x % _majorStep) < 0.5;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        isMajor ? major : minor,
      );
    }
    for (double y = _minorStep; y < size.height; y += _minorStep) {
      final isMajor = (y % _majorStep) < 0.5;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        isMajor ? major : minor,
      );
    }

    // Graduated architectural ruler ticks along the inner right border
    for (double y = 16; y < size.height; y += 32) {
      final isMajor = (y % 128) == 16;
      final tickLen = isMajor ? 7.0 : 3.5;
      canvas.drawLine(
        Offset(size.width - tickLen, y),
        Offset(size.width, y),
        isMajor ? major : minor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SidebarGridPainter oldDelegate) =>
      oldDelegate.divider != divider || oldDelegate.isLight != isLight;
}

/// Architectural chamfered-corner square stamp for the expanded user avatar.
class ChamferedSquareClipper extends CustomClipper<Path> {
  const ChamferedSquareClipper({this.cut = 6.0});
  final double cut;

  @override
  Path getClip(Size size) {
    final c = math.min(cut, math.min(size.width, size.height) * 0.25);
    return Path()
      ..moveTo(c, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - c)
      ..lineTo(size.width - c, size.height)
      ..lineTo(0, size.height)
      ..lineTo(0, c)
      ..close();
  }

  @override
  bool shouldReclip(covariant ChamferedSquareClipper oldClipper) =>
      oldClipper.cut != cut;
}

class HexagonClipper extends CustomClipper<Path> {
  const HexagonClipper();

  @override
  Path getClip(Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = math.min(cx, cy);
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final angle = (math.pi / 3) * i - (math.pi / 2);
      final x = cx + r * math.cos(angle);
      final y = cy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

String _initials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) {
    final word = parts.first;
    return word.substring(0, math.min(2, word.length)).toUpperCase();
  }
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}

class _GroupHeading extends StatelessWidget {
  const _GroupHeading(
    this.label, {
    required this.first,
    required this.color,
    required this.ruleColor,
  });

  final String label;
  final bool first;
  final Color color;
  final Color ruleColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        8,
        first ? 0 : AppSpacing.md + 4,
        8,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Container(width: 8, height: 1.5, color: color),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Barlow',
                fontFamilyFallback: AppFonts.fallback,
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Container(height: 1, color: ruleColor)),
        ],
      ),
    );
  }
}
