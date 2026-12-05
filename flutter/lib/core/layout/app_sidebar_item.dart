import 'package:flutter/material.dart';

import '../../data/services/local_settings_service.dart';
import '../constants/app_fonts.dart';
import '../constants/app_spacing.dart';

/// Architectural destination row in [AppSidebar]: crisp square geometry,
/// elevated surface fill + 1px perimeter rule when selected, and square
/// tabular badge counter.
class AppSidebarItem extends StatefulWidget {
  const AppSidebarItem({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.compact,
    required this.onTap,
    this.finish = SidebarFinish.obsidian,
    this.accent = AppAccentPalette.gold,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;
  final SidebarFinish finish;
  final AppAccentPalette accent;
  final int badgeCount;

  @override
  State<AppSidebarItem> createState() => _AppSidebarItemState();
}

class _AppSidebarItemState extends State<AppSidebarItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    final compact = widget.compact;
    final finish = widget.finish;
    final accent = widget.accent;
    final badgeCount = widget.badgeCount;
    final isLight = !finish.isDark;

    final selectedFill = finish.raised;
    final selectedBorder = isLight
        ? accent.onLightSurface.withValues(alpha: 0.32)
        : Colors.white.withValues(alpha: 0.18);
    final hoverFill = isLight
        ? Colors.black.withValues(alpha: 0.045)
        : Colors.white.withValues(alpha: 0.055);
    final activeTextColor = finish.selectedText;
    final foreground = selected || _hovered ? activeTextColor : finish.text;
    final iconAccent = finish.isDark ? accent.light : accent.onLightSurface;
    final iconColor = selected
        ? iconAccent
        : _hovered
        ? activeTextColor
        : finish.text.withValues(alpha: 0.88);

    if (compact) {
      return MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Tooltip(
                message: widget.label,
                preferBelow: false,
                child: Material(
                  color: selected ? selectedFill : Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                    side: selected
                        ? BorderSide(color: selectedBorder, width: 1)
                        : _hovered
                        ? BorderSide(color: finish.divider, width: 1)
                        : BorderSide.none,
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.zero,
                    onTap: widget.onTap,
                    hoverColor: hoverFill,
                    child: SizedBox(
                      height: 40,
                      child: Center(
                        child: Icon(widget.icon, size: 18, color: iconColor),
                      ),
                    ),
                  ),
                ),
              ),
              if (badgeCount > 0)
                Positioned(
                  top: -3,
                  right: -3,
                  child: _MarkerCount(
                    count: badgeCount,
                    accent: accent,
                    sidebarBg: finish.background,
                    onRail: true,
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: Material(
          color: selected ? selectedFill : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
            side: selected
                ? BorderSide(color: selectedBorder, width: 1)
                : _hovered
                ? BorderSide(color: finish.divider, width: 1)
                : BorderSide.none,
          ),
          child: ListTile(
            dense: true,
            selected: selected,
            selectedColor: activeTextColor,
            selectedTileColor: Colors.transparent,
            hoverColor: hoverFill,
            minTileHeight: 38,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
            ),
            horizontalTitleGap: 10,
            leading: Icon(widget.icon, size: 17, color: iconColor),
            title: Text(
              widget.label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Barlow',
                fontFamilyFallback: AppFonts.fallback,
                fontSize: 13.5,
                color: foreground,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                letterSpacing: 0.1,
              ),
            ),
            trailing: badgeCount > 0
                ? _MarkerCount(
                    count: badgeCount,
                    accent: accent,
                    sidebarBg: finish.background,
                  )
                : selected
                ? Container(width: 5, height: 5, color: iconAccent)
                : null,
            onTap: widget.onTap,
          ),
        ),
      ),
    );
  }
}

class _MarkerCount extends StatelessWidget {
  const _MarkerCount({
    required this.count,
    required this.accent,
    required this.sidebarBg,
    this.onRail = false,
  });

  final int count;
  final AppAccentPalette accent;
  final Color sidebarBg;
  final bool onRail;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 18),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: accent.primary,
        border: onRail ? Border.all(color: sidebarBg, width: 1.5) : null,
      ),
      child: Text(
        '$count',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Barlow',
          fontFamilyFallback: AppFonts.fallback,
          fontFeatures: const [FontFeature.tabularFigures()],
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: accent.onPrimary,
          height: 1.15,
        ),
      ),
    );
  }
}
