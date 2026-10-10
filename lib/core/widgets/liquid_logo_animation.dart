import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/widgets/book_n_go_logo.dart';
import 'package:book_n_go/core/widgets/liquid_blob_path.dart';

/// Revelado líquido del logo vectorial (llenado de abajo hacia arriba).
class LiquidLogoAnimation extends StatelessWidget {
  const LiquidLogoAnimation({
    super.key,
    required this.progress,
    required this.wobblePhase,
    this.size = 148,
  });

  final double progress;
  final double wobblePhase;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fillT = Curves.easeOutCubic
        .transform(((progress - 0.08) / 0.72).clamp(0.0, 1.0));
    final pinT = Curves.elasticOut
        .transform(((progress - 0.22) / 0.55).clamp(0.0, 1.0));
    final arrowT = Curves.easeInOutCubic
        .transform(((progress - 0.42) / 0.45).clamp(0.0, 1.0));

    return SizedBox(
      width: size,
      height: size,
      child: ClipPath(
        clipper: LiquidWaveClipper(
          progress: fillT,
          phase: wobblePhase,
          waveHeight: size * 0.07,
        ),
        child: BookNGoLogo(
          size: size,
          pinProgress: pinT,
          arrowProgress: arrowT,
          animateArrowDraw: true,
        ),
      ),
    );
  }
}

/// Blobs morados de fondo con movimiento lento y continuo.
class AmbientLiquidBackground extends StatelessWidget {
  const AmbientLiquidBackground({super.key, required this.phase});

  final double phase;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _AmbientLiquidPainter(phase: phase),
      size: Size.infinite,
    );
  }
}

class _AmbientLiquidPainter extends CustomPainter {
  const _AmbientLiquidPainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (cx, cy, r, p, alpha) in [
      (0.15, 0.2, 0.28, phase, 0.06),
      (0.85, 0.75, 0.32, phase + 0.35, 0.05),
      (0.5, 0.9, 0.22, phase + 0.7, 0.12),
    ]) {
      final drift = Offset(
        math.sin(p * math.pi * 2) * 12,
        math.cos(p * math.pi * 2) * 10,
      );
      final path = LiquidBlobPath.blob(
        center: Offset(size.width * cx, size.height * cy) + drift,
        radius: size.width * r,
        phase: p,
        lobes: 4,
        wobble: 0.9,
      );
      canvas.drawPath(
        path,
        Paint()..color = AppColors.lavender.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AmbientLiquidPainter oldDelegate) {
    return oldDelegate.phase != phase;
  }
}
