import 'package:flutter/material.dart';

/// Colour tokens for the Queen Builders CPMS, mapped 1:1 to the shadcn/ui
/// zinc palette (background, foreground, muted, border, destructive…).
///
/// Widgets should prefer `Theme.of(context).colorScheme`; use these directly
/// only for status slots the scheme does not define.
abstract final class AppColors {
  AppColors._();

  static const Color brandBlack = Color(0xFF09090B);
  static const Color brandGold = Color(0xFF18181B);
  static const Color brandGoldLight = Color(0xFFF4F4F5);
  static const Color brandGoldText = Color(0xFF27272A);
  static const Color brandWhite = Color(0xFFFFFFFF);

  static const Color background = Color(0xFFFAFAFA);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF09090B); // foreground
  static const Color textSecondary = Color(0xFF71717A); // muted-foreground
  static const Color disabled = Color(0xFFA1A1AA);
  static const Color selected = Color(0xFFF4F4F5);

  static const Color border = Color(0xFFE4E4E7); // border / input

  static const Color surfaceSunken = Color(0xFFF4F4F5);
  static const Color surfaceMuted = Color(0xFFE4E4E7);
  static const Color tableHeader = Color(0xFFF4F4F5);

  static const Color chrome = Color(0xFF09090B);
  static const Color chromeRaised = Color(0xFF171717);
  static const Color chromeBorder = Color(0xFF27272A);
  static const Color chromeText = Color(0xFFA1A1AA);

  static const Color successText = Color(0xFF18181B);
  static const Color successTint = Color(0xFFF4F4F5);
  static const Color warningText = Color(0xFF3F3F46);
  static const Color warningTint = Color(0xFFF4F4F5);
  static const Color errorText = Color(0xFFDC2626); // destructive
  static const Color errorTint = Color(0xFFFEF2F2);

  static const Color primary = brandGold;
  static const Color primaryDark = brandBlack;
  static const Color onPrimary = brandWhite;
  static const Color primaryContainer = brandGoldLight;
  static const Color onPrimaryContainer = brandBlack;

  static const Color accent = brandGold;
  static const Color onAccent = brandWhite;
  static const Color accentContainer = selected;

  static const Color sidebar = chrome;
  static const Color sidebarRaised = chromeRaised;
  static const Color sidebarActive = selected;
  static const Color sidebarText = chromeText;
  static const Color sidebarTextActive = brandWhite;
  static const Color sidebarDivider = chromeBorder;

  static const Color success = successText;
  static const Color successContainer = successTint;
  static const Color warning = warningText;
  static const Color warningContainer = warningTint;
  static const Color error = errorText;
  static const Color errorContainer = errorTint;

  static const Color info = brandGoldText;
  static const Color infoContainer = selected;

  static const Color surface = cardBackground;
  static const Color textDisabled = disabled;
  static const Color borderStrong = Color(0xFFD4D4D8);

  static const Color progressTrack = surfaceMuted;
  static const Color progressFill = Color(0xFF18181B);
  static const Color progressPending = surfaceMuted;
  static const Color plannedMarker = Color(0xFF71717A);

  /// Subtle monochrome gradient kept for backward compatibility.
  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF27272A), Color(0xFF0A0A0A)],
    tileMode: TileMode.clamp,
  );
}
