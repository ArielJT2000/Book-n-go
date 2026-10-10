import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Formas orgánicas para las animaciones líquidas del splash.
abstract final class LiquidBlobPath {
  static Path blob({
    required Offset center,
    required double radius,
    required double phase,
    int lobes = 5,
    double wobble = 1,
  }) {
    const points = 72;
    final path = Path();

    for (var i = 0; i <= points; i++) {
      final angle = (i / points) * math.pi * 2;
      final wave = math.sin(angle * lobes + phase * math.pi * 2) * 0.14 +
          math.sin(angle * (lobes + 2) - phase * math.pi * 1.6) * 0.08;
      final r = radius * (1 + wave * wobble);
      final point = Offset(
        center.dx + math.cos(angle) * r,
        center.dy + math.sin(angle) * r,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    return path;
  }
}

/// Recorte de "llenado líquido" con borde superior ondulado.
class LiquidWaveClipper extends CustomClipper<Path> {
  const LiquidWaveClipper({
    required this.progress,
    required this.phase,
    this.waveHeight = 10,
  });

  final double progress;
  final double phase;
  final double waveHeight;

  @override
  Path getClip(Size size) {
    final path = Path();
    final fill = size.height * progress.clamp(0.0, 1.0);
    final baseY = size.height - fill;

    path.moveTo(0, size.height);
    path.lineTo(0, baseY);

    const steps = 24;
    for (var i = 0; i <= steps; i++) {
      final x = size.width * (i / steps);
      final wave = math.sin((i / steps) * math.pi * 4 + phase * math.pi * 2) *
          waveHeight;
      path.lineTo(x, baseY + wave);
    }

    path.lineTo(size.width, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant LiquidWaveClipper oldClipper) {
    return oldClipper.progress != progress || oldClipper.phase != phase;
  }
}
