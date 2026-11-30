import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/services/progress_calculator.dart';
import '../../../shared/widgets/app_status_chip.dart';

class ScheduleCategoryStatusChip extends StatelessWidget {
  const ScheduleCategoryStatusChip({super.key, required this.status});

  final CategoryStatus status;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = switch (status) {
      CategoryStatus.notStarted => (
        AppColors.textSecondary,
        AppColors.surfaceSunken,
      ),
      CategoryStatus.inProgress => (
        AppColors.textPrimary,
        AppColors.surfaceSunken,
      ),
      CategoryStatus.completed => (
        AppColors.textPrimary,
        AppColors.surfaceSunken,
      ),
    };
    return AppStatusChip(label: status.label, foreground: fg, background: bg);
  }
}
