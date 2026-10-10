import 'package:flutter/material.dart';

/// Trazados vectoriales normalizados (viewBox 100×100).
/// Respaldo si los PNG de marca no cargan.
abstract final class BookNGoLogoPaths {
  static const viewBoxSize = 100.0;

  static Path pin() {
    final outer = Path()
      ..moveTo(50, 11)
      ..cubicTo(66.5, 11, 69.5, 24, 69.5, 28)
      ..cubicTo(69.5, 38, 58, 52, 50, 62)
      ..cubicTo(42, 52, 30.5, 38, 30.5, 28)
      ..cubicTo(30.5, 24, 33.5, 11, 50, 11)
      ..close();

    final hole = Path()
      ..addOval(Rect.fromCircle(center: const Offset(50, 27), radius: 7.2));

    return Path.combine(PathOperation.difference, outer, hole);
  }

  static Path arrow() {
    return Path()
      ..moveTo(29.5, 71.3)
      ..cubicTo(33.2, 73.8, 37.8, 74.6, 41.5, 74.1)
      ..cubicTo(47.2, 73.6, 53.4, 72.2, 57.9, 71.3)
      ..cubicTo(58.7, 67.8, 59.4, 64.2, 61.6, 62.3)
      ..cubicTo(65.8, 62.3, 69.8, 63.4, 72.9, 64.7)
      ..cubicTo(73.2, 66.1, 72.7, 68.4, 71.5, 70.3)
      ..cubicTo(70.1, 73.2, 68.2, 75.8, 66.7, 77.4)
      ..cubicTo(54.5, 77.1, 40.5, 76.4, 29.5, 72.2)
      ..close();
  }

  static Path arrowFillMask(double progress) {
    final clamped = progress.clamp(0.0, 1.0);
    if (clamped <= 0) return Path();

    final bounds = arrow().getBounds();
    final height = bounds.height * clamped;
    return Path()
      ..addRect(
        Rect.fromLTWH(
          bounds.left - 2,
          bounds.bottom - height,
          bounds.width + 4,
          height + 2,
        ),
      );
  }
}
