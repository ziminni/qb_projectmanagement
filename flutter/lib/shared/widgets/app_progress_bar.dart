import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radii.dart';

/// Horizontal progress bar with an optional planned-progress marker. Values
/// are 0–1 and should come from `computeProjectProgress`.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    this.planned,
    this.height = 10,
    this.color = AppColors.progressFill,
    this.semanticsLabel,
  });

  final double value;
  final double? planned;
  final double height;
  final Color color;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0).toDouble();
    final clampedPlanned = planned?.clamp(0.0, 1.0).toDouble();
    // CustomPaint instead of LayoutBuilder so cards containing AppProgressBar
    // can participate in IntrinsicHeight rows without throwing.
    return Semantics(
      label: semanticsLabel,
      value: '${(clamped * 100).round()}%',
      child: SizedBox(
        height: height + (clampedPlanned != null ? 6 : 0),
        width: double.infinity,
        child: CustomPaint(
          painter: _ProgressBarPainter(
            value: clamped,
            planned: clampedPlanned,
            barHeight: height,
            fillColor: color,
          ),
        ),
      ),
    );
  }
}

class _ProgressBarPainter extends CustomPainter {
  const _ProgressBarPainter({
    required this.value,
    required this.planned,
    required this.barHeight,
    required this.fillColor,
  });

  final double value;
  final double? planned;
  final double barHeight;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final top = (size.height - barHeight) / 2;
    final radius = Radius.circular(AppRadii.pill);

    final trackRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, top, size.width, barHeight),
      radius,
    );
    canvas.drawRRect(trackRect, Paint()..color = AppColors.progressTrack);

    if (value > 0) {
      final fillRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(0, top, size.width * value, barHeight),
        radius,
      );
      canvas.drawRRect(fillRect, Paint()..color = fillColor);
    }

    if (planned != null) {
      final left = (size.width * planned! - 1.5).clamp(0.0, size.width - 3.0);
      final markerRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, 0, 3, size.height),
        radius,
      );
      canvas.drawRRect(markerRect, Paint()..color = AppColors.plannedMarker);
    }
  }

  @override
  bool shouldRepaint(_ProgressBarPainter old) =>
      old.value != value ||
      old.planned != planned ||
      old.barHeight != barHeight ||
      old.fillColor != fillColor;
}
