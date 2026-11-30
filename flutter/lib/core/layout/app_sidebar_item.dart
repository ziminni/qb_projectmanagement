import 'package:flutter/material.dart';

import '../../data/services/local_settings_service.dart';
import '../constants/app_fonts.dart';
import '../constants/app_radii.dart';
import '../constants/app_spacing.dart';

/// Monochrome destination row in [AppSidebar]: full border + subtle surface
/// fill when selected (no one-sided decorative accent bars or halos).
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

    final selectedFill = isLight
        ? Colors.black.withValues(alpha: 0.06)
        : Colors.white.withValues(alpha: 0.09);
    final selectedBorder = finish.divider;
    final hoverFill = isLight
        ? Colors.black.withValues(alpha: 0.04)
        : Colors.white.withValues(alpha: 0.05);
    final activeTextColor = finish.selectedText;
    final foreground = selected || _hovered ? activeTextColor : finish.text;
    final iconColor = selected
        ? activeTextColor
        : _hovered
        ? activeTextColor
        : finish.text.withValues(alpha: 0.85);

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
                    borderRadius: AppRadii.smAll,
                    side: selected
                        ? BorderSide(color: selectedBorder)
                        : BorderSide.none,
                  ),
                  child: InkWell(
                    borderRadius: AppRadii.smAll,
                    onTap: widget.onTap,
                    hoverColor: hoverFill,
                    child: SizedBox(
                      height: 40,
                      child: Center(
                        child: Icon(widget.icon, size: 19, color: iconColor),
                      ),
                    ),
                  ),
                ),
              ),
              if (badgeCount > 0)
                Positioned(
                  top: -2,
                  right: -2,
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
        padding: const EdgeInsets.only(bottom: 2),
        child: Material(
          color: selected ? selectedFill : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadii.smAll,
            side: selected
                ? BorderSide(color: selectedBorder)
                : BorderSide.none,
          ),
          child: ListTile(
            dense: true,
            selected: selected,
            selectedColor: activeTextColor,
            selectedTileColor: Colors.transparent,
            hoverColor: hoverFill,
            minTileHeight: 38,
            shape: const RoundedRectangleBorder(borderRadius: AppRadii.smAll),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
            ),
            horizontalTitleGap: 10,
            leading: Icon(widget.icon, size: 18, color: iconColor),
            title: Text(
              widget.label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: AppFonts.body,
                fontSize: 13,
                color: foreground,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            trailing: badgeCount > 0
                ? _MarkerCount(
                    count: badgeCount,
                    accent: accent,
                    sidebarBg: finish.background,
                  )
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
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: accent.primary,
        borderRadius: AppRadii.pillAll,
        border: onRail ? Border.all(color: sidebarBg, width: 1.5) : null,
      ),
      child: Text(
        '$count',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: AppFonts.body,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: accent.onPrimary,
          height: 1.2,
        ),
      ),
    );
  }
}
