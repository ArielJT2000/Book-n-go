import 'package:flutter/material.dart';
import 'package:book_n_go/core/constants/app_assets.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/widgets/animated_brand_logo.dart';

/// Lockup estático del logo principal.
class BrandLogoLockup extends StatelessWidget {
  const BrandLogoLockup({
    super.key,
    this.width = 220,
    this.color = AppColors.secondary,
  });

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final height = width / BrandLogoLayout.aspectRatio;
    return ColorFiltered(
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      child: Image.asset(
        AppAssets.logo,
        width: width,
        height: height,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}

/// Isotipo compacto (pin + flecha) para login / avatares.
class BrandLogoMark extends StatelessWidget {
  const BrandLogoMark({
    super.key,
    this.size = 96,
    this.color = AppColors.lavender,
    this.backgroundColor = AppColors.primary,
    this.showBackground = true,
  });

  final double size;
  final Color color;
  final Color backgroundColor;
  final bool showBackground;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.22),
        child: ColoredBox(
          color: showBackground ? backgroundColor : Colors.transparent,
          child: Padding(
            padding: EdgeInsets.all(size * 0.14),
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Align(
                    alignment: const Alignment(0.35, -0.35),
                    child: FractionallySizedBox(
                      widthFactor: 0.48,
                      heightFactor: 0.68,
                      child: Image.asset(
                        AppAssets.pin,
                        fit: BoxFit.contain,
                        alignment: Alignment.topCenter,
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(-0.1, 0.9),
                    child: FractionallySizedBox(
                      widthFactor: 0.85,
                      heightFactor: 0.32,
                      child: Image.asset(
                        AppAssets.arrow,
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
