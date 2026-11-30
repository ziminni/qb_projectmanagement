import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_radii.dart';
import '../constants/app_spacing.dart';

/// Monochrome button shapes and padding.
abstract final class AppButtonTheme {
  static const _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.lg,
    vertical: 12,
  );
  static const _shape = RoundedRectangleBorder(borderRadius: AppRadii.mdAll);
  static const _minimumSize = Size(64, 42);

  /// Primary filled button: deep ink background, white text.
  static final filled = FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.onPrimary,
      elevation: 0,
      padding: _padding,
      shape: _shape,
      minimumSize: _minimumSize,
    ),
  );

  /// Secondary dark button: black background, white text.
  static final elevated = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.brandBlack,
      foregroundColor: AppColors.brandWhite,
      padding: _padding,
      shape: _shape,
      minimumSize: _minimumSize,
      elevation: 0,
    ),
  );

  /// Outlined button: crisp 1px monochrome border.
  static final outlined = OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      backgroundColor: AppColors.cardBackground,
      foregroundColor: AppColors.textPrimary,
      side: const BorderSide(color: AppColors.borderStrong),
      padding: _padding,
      shape: _shape,
      minimumSize: _minimumSize,
    ),
  );

  /// Text button: clean neutral hover state, no heavy outline box.
  static final text = TextButtonThemeData(
    style: ButtonStyle(
      foregroundColor: const WidgetStatePropertyAll(AppColors.textPrimary),
      backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused)) {
          return AppColors.surfaceSunken;
        }
        return Colors.transparent;
      }),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
      ),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: AppRadii.smAll),
      ),
    ),
  );
}
