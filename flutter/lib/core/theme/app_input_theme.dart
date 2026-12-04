import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_radii.dart';

/// shadcn/ui `Input`: 1px input border, `rounded-md`, transparent-on-white
/// fill, muted placeholder and a ring-coloured border when focused. Applies
/// to every TextField, TextFormField and DropdownButtonFormField.
abstract final class AppInputTheme {
  static const _border = OutlineInputBorder(
    borderRadius: AppRadii.mdAll,
    borderSide: BorderSide(color: AppColors.border),
  );

  static final light = InputDecorationTheme(
    filled: true,
    fillColor: AppColors.cardBackground,
    isDense: false,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
    floatingLabelStyle: WidgetStateTextStyle.resolveWith(
      (states) => TextStyle(
        color: states.contains(WidgetState.error)
            ? AppColors.errorText
            : states.contains(WidgetState.focused)
            ? AppColors.textPrimary
            : AppColors.textSecondary,
        fontWeight: FontWeight.w500,
      ),
    ),
    hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
    prefixIconColor: AppColors.textSecondary,
    suffixIconColor: AppColors.textSecondary,
    helperStyle: const TextStyle(
      color: AppColors.textSecondary,
      fontSize: 12.5,
    ),
    errorStyle: const TextStyle(
      color: AppColors.errorText,
      fontSize: 12.5,
      fontWeight: FontWeight.w500,
    ),
    border: _border,
    enabledBorder: _border,
    disabledBorder: _border.copyWith(
      borderSide: BorderSide(color: AppColors.border.withValues(alpha: 0.6)),
    ),
    focusedBorder: _border.copyWith(
      borderSide: const BorderSide(color: AppColors.textSecondary, width: 1.5),
    ),
    errorBorder: _border.copyWith(
      borderSide: const BorderSide(color: AppColors.errorText),
    ),
    focusedErrorBorder: _border.copyWith(
      borderSide: const BorderSide(color: AppColors.errorText, width: 1.5),
    ),
  );
}
