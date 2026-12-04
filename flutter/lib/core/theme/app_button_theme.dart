import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_fonts.dart';
import '../constants/app_radii.dart';

/// Material button themes mapped to shadcn/ui button variants, so every
/// existing Material button in the app renders as its shadcn counterpart:
///
/// | Material         | shadcn/ui variant |
/// |------------------|-------------------|
/// | FilledButton     | default (primary) |
/// | ElevatedButton   | secondary         |
/// | OutlinedButton   | outline           |
/// | TextButton       | ghost             |
///
/// Sizing follows shadcn `size="default"`: 40px tall, 16px horizontal
/// padding, 14px medium label, `rounded-md`.
abstract final class AppButtonTheme {
  static const _padding = WidgetStatePropertyAll(
    EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  );
  static const _shape = WidgetStatePropertyAll(
    RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
  );
  static const _minimumSize = WidgetStatePropertyAll(Size(40, 40));
  static const _textStyle = WidgetStatePropertyAll(
    TextStyle(
      fontFamily: AppFonts.body,
      fontFamilyFallback: AppFonts.fallback,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
    ),
  );
  static const _iconSize = WidgetStatePropertyAll(16.0);
  static const _noElevation = WidgetStatePropertyAll(0.0);

  static Color _disabled(Color c) => c.withValues(alpha: 0.5);

  /// Background that darkens slightly on hover/press, like `hover:bg-x/90`.
  static WidgetStateProperty<Color?> _bg(Color base, {Color? hover}) =>
      WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) return _disabled(base);
        if (s.contains(WidgetState.pressed) ||
            s.contains(WidgetState.hovered)) {
          return hover ?? base.withValues(alpha: 0.9);
        }
        return base;
      });

  static WidgetStateProperty<Color?> _fg(Color base) =>
      WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) ? _disabled(base) : base,
      );

  /// Focus ring: `focus-visible:ring-2 ring-ring`.
  static WidgetStateProperty<BorderSide?> _side(Color? idle) =>
      WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.focused)) {
          return const BorderSide(color: AppColors.textSecondary, width: 2);
        }
        return idle == null ? BorderSide.none : BorderSide(color: idle);
      });

  /// shadcn `default`: primary background, primary-foreground text.
  static ButtonStyle primary(Color background, Color foreground) => ButtonStyle(
    backgroundColor: _bg(background),
    foregroundColor: _fg(foreground),
    iconColor: _fg(foreground),
    overlayColor: const WidgetStatePropertyAll(Colors.transparent),
    side: _side(null),
    elevation: _noElevation,
    padding: _padding,
    shape: _shape,
    minimumSize: _minimumSize,
    textStyle: _textStyle,
    iconSize: _iconSize,
  );

  static final filled = FilledButtonThemeData(
    style: primary(AppColors.primary, AppColors.onPrimary),
  );

  /// shadcn `secondary`: muted background, foreground text.
  static final elevated = ElevatedButtonThemeData(
    style: ButtonStyle(
      backgroundColor: _bg(
        AppColors.surfaceSunken,
        hover: AppColors.surfaceMuted,
      ),
      foregroundColor: _fg(AppColors.textPrimary),
      iconColor: _fg(AppColors.textPrimary),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      shadowColor: const WidgetStatePropertyAll(Colors.transparent),
      side: _side(null),
      elevation: _noElevation,
      padding: _padding,
      shape: _shape,
      minimumSize: _minimumSize,
      textStyle: _textStyle,
      iconSize: _iconSize,
    ),
  );

  /// shadcn `outline`: background fill, input border, accent on hover.
  static final outlined = OutlinedButtonThemeData(
    style: ButtonStyle(
      backgroundColor: _bg(AppColors.surface, hover: AppColors.surfaceSunken),
      foregroundColor: _fg(AppColors.textPrimary),
      iconColor: _fg(AppColors.textPrimary),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      side: _side(AppColors.border),
      elevation: _noElevation,
      padding: _padding,
      shape: _shape,
      minimumSize: _minimumSize,
      textStyle: _textStyle,
      iconSize: _iconSize,
    ),
  );

  /// shadcn `ghost`: transparent, accent background on hover.
  static final text = TextButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (s) =>
            s.contains(WidgetState.hovered) || s.contains(WidgetState.pressed)
            ? AppColors.surfaceSunken
            : Colors.transparent,
      ),
      foregroundColor: _fg(AppColors.textPrimary),
      iconColor: _fg(AppColors.textPrimary),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      side: _side(null),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      shape: _shape,
      minimumSize: const WidgetStatePropertyAll(Size(36, 36)),
      textStyle: _textStyle,
      iconSize: _iconSize,
    ),
  );

  /// shadcn ghost icon button (`size="icon"`, 36px).
  static final icon = IconButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (s) =>
            s.contains(WidgetState.hovered) || s.contains(WidgetState.pressed)
            ? AppColors.surfaceSunken
            : Colors.transparent,
      ),
      foregroundColor: _fg(AppColors.textPrimary),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      shape: _shape,
      minimumSize: const WidgetStatePropertyAll(Size(36, 36)),
      iconSize: const WidgetStatePropertyAll(18.0),
    ),
  );
}
