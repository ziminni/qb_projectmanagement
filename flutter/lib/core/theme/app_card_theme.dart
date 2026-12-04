import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_radii.dart';

/// shadcn/ui `Card`: card background, 1px border, `rounded-lg`, no
/// Material elevation tint.
abstract final class AppCardTheme {
  static const light = CardThemeData(
    color: AppColors.cardBackground,
    surfaceTintColor: Colors.transparent,
    shadowColor: Color(0x0D000000),
    elevation: 0.5,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: AppRadii.lgAll,
      side: BorderSide(color: AppColors.border),
    ),
  );
}
