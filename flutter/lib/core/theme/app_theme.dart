import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../data/services/local_settings_service.dart';
import '../constants/app_colors.dart';
import '../constants/app_fonts.dart';
import '../constants/app_radii.dart';
import '../constants/app_text_styles.dart';
import 'app_button_theme.dart';
import 'app_card_theme.dart';
import 'app_color_scheme.dart';
import 'app_input_theme.dart';
import 'app_motion.dart';
import 'app_text_theme.dart';

abstract final class AppTheme {
  static ShadThemeData shadForSettings(
    LocalSettingsService settings,
    Brightness brightness,
  ) {
    final palette = settings.accent;
    final customAccent = palette != AppAccentPalette.gold;
    final colorScheme = brightness == Brightness.dark
        ? (customAccent
              ? const ShadZincColorScheme.dark().copyWith(
                  primary: palette.primary,
                  primaryForeground: palette.onPrimary,
                  ring: palette.primary,
                )
              : const ShadZincColorScheme.dark())
        : const ShadZincColorScheme.light().copyWith(
            background: settings.appearance == AppAppearanceMode.light
                ? const Color(0xFFF6F7F9)
                : AppColors.background,
            primary: palette.primary,
            primaryForeground: palette.onPrimary,
            ring: palette.primary,
          );
    return ShadThemeData(
      brightness: brightness,
      colorScheme: colorScheme,
      textTheme: ShadTextTheme(family: AppFonts.body),
      radius: AppRadii.lgAll,
    );
  }

  static ThemeData forSettings(LocalSettingsService settings) {
    final palette = settings.accent;
    final accent = palette.primary;
    final onAccent = palette.onPrimary;
    final density = settings.displayComfort.density;

    if (settings.appearance == AppAppearanceMode.dark) {
      // shadcn/ui zinc (dark).
      const darkBg = Color(0xFF09090B);
      const darkSurface = Color(0xFF09090B);
      const darkSurfaceRaised = Color(0xFF18181B);
      const darkBorder = Color(0xFF27272A);
      const darkText = Color(0xFFFAFAFA);
      const darkMuted = Color(0xFFA1A1AA);

      final darkScheme = ColorScheme.dark(
        primary: accent,
        onPrimary: onAccent,
        primaryContainer: accent.withValues(alpha: 0.24),
        onPrimaryContainer: palette.light,
        secondary: palette.light,
        onSecondary: AppColors.brandBlack,
        surface: darkSurface,
        onSurface: darkText,
        onSurfaceVariant: darkMuted,
        outline: const Color(0xFF3F3F46),
        outlineVariant: darkBorder,
        surfaceContainerLowest: darkBg,
        surfaceContainerLow: darkSurface,
        surfaceContainer: darkSurfaceRaised,
        surfaceContainerHighest: const Color(0xFF27272A),
      );

      return ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: AppFonts.body,
        fontFamilyFallback: AppFonts.fallback,
        colorScheme: darkScheme,
        scaffoldBackgroundColor: darkBg,
        dividerColor: darkBorder,
        dividerTheme: const DividerThemeData(
          color: darkBorder,
          thickness: 1,
          space: 1,
        ),
        visualDensity: density,
        pageTransitionsTheme: light.pageTransitionsTheme,
        cardTheme: CardThemeData(
          color: darkSurface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadii.lgAll,
            side: const BorderSide(color: darkBorder),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: darkSurfaceRaised,
          border: OutlineInputBorder(
            borderRadius: AppRadii.mdAll,
            borderSide: const BorderSide(color: darkBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: AppRadii.mdAll,
            borderSide: const BorderSide(color: darkBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: AppRadii.mdAll,
            borderSide: BorderSide(color: accent, width: 1.5),
          ),
          labelStyle: const TextStyle(color: darkMuted),
          hintStyle: const TextStyle(color: darkMuted),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: AppButtonTheme.primary(
            accent == AppColors.primary ? darkText : accent,
            accent == AppColors.primary ? darkSurfaceRaised : onAccent,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: AppButtonTheme.elevated.style!.copyWith(
            backgroundColor: const WidgetStatePropertyAll(darkBorder),
            foregroundColor: const WidgetStatePropertyAll(darkText),
            iconColor: const WidgetStatePropertyAll(darkText),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: AppButtonTheme.outlined.style!.copyWith(
            backgroundColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.hovered) ? darkBorder : darkBg,
            ),
            foregroundColor: const WidgetStatePropertyAll(darkText),
            iconColor: const WidgetStatePropertyAll(darkText),
            side: const WidgetStatePropertyAll(BorderSide(color: darkBorder)),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: AppButtonTheme.text.style!.copyWith(
            backgroundColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.hovered)
                  ? darkBorder
                  : Colors.transparent,
            ),
            foregroundColor: const WidgetStatePropertyAll(darkText),
            iconColor: const WidgetStatePropertyAll(darkText),
          ),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: AppButtonTheme.icon.style!.copyWith(
            backgroundColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.hovered)
                  ? darkBorder
                  : Colors.transparent,
            ),
            foregroundColor: const WidgetStatePropertyAll(darkText),
          ),
        ),
        textTheme: AppTextTheme.light.apply(
          bodyColor: darkText,
          displayColor: darkText,
        ),
        chipTheme: ChipThemeData(
          backgroundColor: darkSurfaceRaised,
          selectedColor: accent.withValues(alpha: 0.24),
          side: const BorderSide(color: darkBorder),
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.pillAll),
          labelStyle: const TextStyle(
            fontFamily: AppFonts.body,
            color: darkText,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        ),
        dialogTheme: const DialogThemeData(
          backgroundColor: darkSurface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadii.xlAll,
            side: BorderSide(color: darkBorder),
          ),
          titleTextStyle: TextStyle(
            fontFamily: AppFonts.body,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: darkText,
          ),
        ),
        popupMenuTheme: const PopupMenuThemeData(
          color: darkSurfaceRaised,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadii.mdAll,
            side: BorderSide(color: darkBorder),
          ),
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? darkBg : darkMuted,
          ),
          trackColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? darkText : darkBorder,
          ),
          trackOutlineColor: WidgetStateProperty.resolveWith(
            (s) => Colors.transparent,
          ),
        ),
        snackBarTheme: light.snackBarTheme,
      );
    }

    final base = switch (settings.appearance) {
      AppAppearanceMode.warm => light,
      AppAppearanceMode.light => light.copyWith(
        scaffoldBackgroundColor: const Color(0xFFF6F7F9),
      ),
      AppAppearanceMode.dark => light,
    };
    return base.copyWith(
      visualDensity: density,
      colorScheme: base.colorScheme.copyWith(
        primary: accent,
        onPrimary: onAccent,
        primaryContainer: accent.withValues(alpha: 0.16),
        onPrimaryContainer: palette.onLightSurface,
        secondary: palette.light,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: AppButtonTheme.primary(accent, onAccent),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => AppColors.surface),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? accent
              : AppColors.surfaceMuted,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (_) => Colors.transparent,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accent,
        linearTrackColor: AppColors.progressTrack,
      ),
    );
  }

  static final light = ThemeData(
    useMaterial3: true,
    fontFamily: AppFonts.body,
    fontFamilyFallback: AppFonts.fallback,
    colorScheme: AppColorScheme.light(),
    textTheme: AppTextTheme.light,
    scaffoldBackgroundColor: AppColors.background,
    dividerColor: AppColors.border,
    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      thickness: 1,
      space: 1,
    ),
    visualDensity: VisualDensity.standard,
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final p in TargetPlatform.values)
          p: const AppPageTransitionsBuilder(),
      },
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      toolbarHeight: 64,
      titleSpacing: 24,
      titleTextStyle: TextStyle(
        fontFamily: AppFonts.display,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
        color: AppColors.textPrimary,
      ),
      shape: Border(bottom: BorderSide(color: AppColors.border)),
    ),
    cardTheme: AppCardTheme.light,
    inputDecorationTheme: AppInputTheme.light,
    filledButtonTheme: AppButtonTheme.filled,
    elevatedButtonTheme: AppButtonTheme.elevated,
    outlinedButtonTheme: AppButtonTheme.outlined,
    textButtonTheme: AppButtonTheme.text,
    iconButtonTheme: AppButtonTheme.icon,
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      iconColor: AppColors.textSecondary,
      titleTextStyle: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
      ),
      subtitleTextStyle: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: 13,
        height: 1.4,
        color: AppColors.textSecondary,
      ),
    ),
    tabBarTheme: const TabBarThemeData(
      labelColor: AppColors.brandBlack,
      unselectedLabelColor: AppColors.textSecondary,
      indicatorColor: AppColors.textPrimary,
      indicatorSize: TabBarIndicatorSize.label,
      overlayColor: WidgetStatePropertyAll(Colors.transparent),
      dividerColor: AppColors.border,
      labelStyle: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      unselectedLabelStyle: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      tabAlignment: TabAlignment.start,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primary,
      secondarySelectedColor: AppColors.primary,
      checkmarkColor: AppColors.onPrimary,
      side: const BorderSide(color: AppColors.border),
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
      labelStyle: WidgetStateTextStyle.resolveWith(
        (s) => AppTextStyles.labelLarge.copyWith(
          fontFamily: AppFonts.body,
          fontSize: 13,
          color: s.contains(WidgetState.selected)
              ? AppColors.onPrimary
              : AppColors.textPrimary,
        ),
      ),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: AppColors.surfaceSunken,
        foregroundColor: AppColors.textSecondary,
        selectedBackgroundColor: AppColors.surface,
        selectedForegroundColor: AppColors.textPrimary,
        side: const BorderSide(color: AppColors.border),
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
        textStyle: const TextStyle(
          fontFamily: AppFonts.body,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    // shadcn Dialog: bordered, rounded-lg, shadow-lg, semibold title,
    // muted description.
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: Color(0x26000000),
      barrierColor: Color(0x80000000),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.xlAll,
        side: BorderSide(color: AppColors.border),
      ),
      titleTextStyle: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
        color: AppColors.textPrimary,
      ),
      contentTextStyle: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: 14,
        height: 1.45,
        color: AppColors.textSecondary,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: AppColors.surfaceMuted,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
    ),
    // shadcn Table: muted header text, hairline rows, muted hover.
    dataTableTheme: DataTableThemeData(
      headingTextStyle: const TextStyle(
        fontFamily: AppFonts.body,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
      ),
      dataTextStyle: const TextStyle(
        fontFamily: AppFonts.body,
        fontSize: 14,
        color: AppColors.textPrimary,
      ),
      headingRowHeight: 44,
      dividerThickness: 1,
      horizontalMargin: 16,
      columnSpacing: 24,
      dataRowColor: WidgetStateProperty.resolveWith(
        (s) =>
            s.contains(WidgetState.hovered) || s.contains(WidgetState.selected)
            ? AppColors.surfaceSunken.withValues(alpha: 0.6)
            : null,
      ),
    ),
    // shadcn Sonner/Toast: white card, border, soft shadow, dark text.
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.surface,
      elevation: 6,
      actionTextColor: AppColors.textPrimary,
      closeIconColor: AppColors.textSecondary,
      contentTextStyle: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: 14,
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.mdAll,
        side: BorderSide(color: AppColors.border),
      ),
      width: 400,
    ),
    tooltipTheme: const TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: AppRadii.smAll,
      ),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      textStyle: TextStyle(
        fontFamily: AppFonts.body,
        color: AppColors.onPrimary,
        fontSize: 12,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(AppColors.surface),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.primary
            : AppColors.surfaceMuted,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    // shadcn Checkbox: 16px, rounded-sm, primary border and fill.
    checkboxTheme: CheckboxThemeData(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
      side: const BorderSide(color: AppColors.primary),
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.primary
            : Colors.transparent,
      ),
      checkColor: const WidgetStatePropertyAll(AppColors.onPrimary),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.primary
            : AppColors.borderStrong,
      ),
    ),
    // shadcn DropdownMenu / Popover.
    popupMenuTheme: const PopupMenuThemeData(
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      shadowColor: Color(0x1A000000),
      menuPadding: EdgeInsets.all(4),
      textStyle: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: 14,
        color: AppColors.textPrimary,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.mdAll,
        side: BorderSide(color: AppColors.border),
      ),
    ),
    menuTheme: const MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(AppColors.surface),
        surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
        elevation: WidgetStatePropertyAll(6),
        shadowColor: WidgetStatePropertyAll(Color(0x1A000000)),
        padding: WidgetStatePropertyAll(EdgeInsets.all(4)),
        side: WidgetStatePropertyAll(BorderSide(color: AppColors.border)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
        ),
      ),
    ),
    navigationRailTheme: const NavigationRailThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.surfaceSunken,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.progressFill,
      linearTrackColor: AppColors.progressTrack,
    ),
  );
}
