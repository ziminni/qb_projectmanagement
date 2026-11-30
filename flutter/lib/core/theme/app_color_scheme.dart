import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Clean monochrome ColorScheme.
abstract final class AppColorScheme {
  AppColorScheme._();

  static ColorScheme light() {
    return ColorScheme.fromSeed(
      seedColor: AppColors.brandBlack,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.surfaceSunken,
      onPrimaryContainer: AppColors.textPrimary,

      secondary: AppColors.brandBlack,
      onSecondary: AppColors.brandWhite,
      secondaryContainer: AppColors.surfaceSunken,
      onSecondaryContainer: AppColors.textPrimary,

      tertiary: AppColors.textSecondary,
      onTertiary: AppColors.brandWhite,
      tertiaryContainer: AppColors.surfaceSunken,
      onTertiaryContainer: AppColors.textPrimary,

      surface: AppColors.cardBackground,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,

      surfaceContainerLowest: AppColors.background,
      surfaceContainerLow: AppColors.surfaceSunken,
      surfaceContainer: AppColors.surfaceSunken,
      surfaceContainerHigh: AppColors.surfaceMuted,
      surfaceContainerHighest: AppColors.surfaceMuted,

      outline: AppColors.borderStrong,
      outlineVariant: AppColors.border,

      error: AppColors.errorText,
      onError: AppColors.brandWhite,
      errorContainer: AppColors.errorTint,
      onErrorContainer: AppColors.errorText,

      inverseSurface: AppColors.brandBlack,
      onInverseSurface: AppColors.brandWhite,
      inversePrimary: AppColors.surfaceMuted,

      surfaceTint: Colors.transparent,
      shadow: Colors.transparent,
      scrim: AppColors.brandBlack,
    );
  }
}
