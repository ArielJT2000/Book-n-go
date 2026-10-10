import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:book_n_go/core/constants/app_assets.dart';
import 'package:book_n_go/core/theme/app_colors.dart';

/// Proporciones del logo principal.
abstract final class BrandLogoLayout {
  static const aspectRatio = 2518 / 1423;
}

/// Animación de entrada del logo oficial (asset compuesto).
class AnimatedBrandLogo extends StatelessWidget {
  const AnimatedBrandLogo({
    super.key,
    required this.progress,
    required this.wobblePhase,
    this.width = 280,
    this.color = AppColors.lavender,
  });

  /// Línea de tiempo de entrada, 0 → 1.
  final double progress;

  /// Fase continua (0 → 1 en loop) para el flotado suave.
  final double wobblePhase;

  final double width;
  final Color color;

  double get height => width / BrandLogoLayout.aspectRatio;

  @override
  Widget build(BuildContext context) {
    final enter = Curves.easeOutBack
        .transform(((progress - 0.05) / 0.55).clamp(0.0, 1.0));
    final fade = Curves.easeOut
        .transform(((progress - 0.02) / 0.35).clamp(0.0, 1.0));
    final settled = ((progress - 0.65) / 0.35).clamp(0.0, 1.0);
    final float = math.sin(wobblePhase * math.pi * 2) * 4 * settled;

    return SizedBox(
      width: width,
      height: height,
      child: Opacity(
        opacity: fade,
        child: Transform.translate(
          offset: Offset(0, float + (1 - enter) * 18),
          child: Transform.scale(
            scale: 0.86 + 0.14 * enter,
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
              child: Image.asset(
                AppAssets.logo,
                width: width,
                height: height,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
