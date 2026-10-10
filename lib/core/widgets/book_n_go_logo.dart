import 'package:flutter/material.dart';
import 'package:book_n_go/core/constants/app_assets.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/widgets/book_n_go_logo_paths.dart';

/// Isotipo de marca (pin + flecha) sobre fondo morado.
/// Prefiere los PNG oficiales; si fallan, dibuja el vector.
class BookNGoLogo extends StatelessWidget {
  const BookNGoLogo({
    super.key,
    this.size = 120,
    this.backgroundColor,
    this.foregroundColor,
    this.showBackground = true,
    this.pinProgress = 1,
    this.arrowProgress = 1,
    this.animateArrowDraw = false,
  });

  final double size;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool showBackground;
  final double pinProgress;
  final double arrowProgress;
  final bool animateArrowDraw;

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.logoPurple;
    final fg = foregroundColor ?? AppColors.logoForeground;

    // Animación / progreso parcial → pintar vector.
    final useVector = pinProgress < 1 || arrowProgress < 1 || animateArrowDraw;

    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.22),
        child: ColoredBox(
          color: showBackground ? bg : Colors.transparent,
          child: useVector
              ? CustomPaint(
                  painter: _BookNGoLogoPainter(
                    backgroundColor: bg,
                    foregroundColor: fg,
                    showBackground: false,
                    pinProgress: pinProgress,
                    arrowProgress: arrowProgress,
                    animateArrowDraw: animateArrowDraw,
                  ),
                )
              : Padding(
                  padding: EdgeInsets.fromLTRB(
                    size * 0.18,
                    size * 0.14,
                    size * 0.18,
                    size * 0.16,
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Image.asset(
                          AppAssets.pin,
                          fit: BoxFit.contain,
                          color: fg,
                          colorBlendMode: BlendMode.srcIn,
                          errorBuilder: (_, _, _) => CustomPaint(
                            painter: _BookNGoLogoPainter(
                              backgroundColor: bg,
                              foregroundColor: fg,
                              showBackground: false,
                              pinProgress: 1,
                              arrowProgress: 0,
                              animateArrowDraw: false,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: size * 0.04),
                      Expanded(
                        flex: 1,
                        child: Image.asset(
                          AppAssets.arrow,
                          fit: BoxFit.contain,
                          color: fg,
                          colorBlendMode: BlendMode.srcIn,
                          errorBuilder: (_, _, _) => CustomPaint(
                            painter: _BookNGoLogoPainter(
                              backgroundColor: bg,
                              foregroundColor: fg,
                              showBackground: false,
                              pinProgress: 0,
                              arrowProgress: 1,
                              animateArrowDraw: false,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _BookNGoLogoPainter extends CustomPainter {
  _BookNGoLogoPainter({
    required this.backgroundColor,
    required this.foregroundColor,
    required this.showBackground,
    required this.pinProgress,
    required this.arrowProgress,
    required this.animateArrowDraw,
  });

  final Color backgroundColor;
  final Color foregroundColor;
  final bool showBackground;
  final double pinProgress;
  final double arrowProgress;
  final bool animateArrowDraw;

  @override
  void paint(Canvas canvas, Size size) {
    if (showBackground) {
      canvas.drawRect(Offset.zero & size, Paint()..color = backgroundColor);
    }

    final scale = size.width / BookNGoLogoPaths.viewBoxSize;
    canvas.save();
    canvas.scale(scale, scale);
    _paintPin(canvas);
    _paintArrow(canvas);
    canvas.restore();
  }

  void _paintPin(Canvas canvas) {
    if (pinProgress <= 0) return;

    final paint = Paint()
      ..color = foregroundColor.withValues(alpha: pinProgress)
      ..style = PaintingStyle.fill;

    canvas.save();
    const pivot = Offset(50, 36);
    canvas.translate(pivot.dx, pivot.dy);
    canvas.scale(pinProgress);
    canvas.translate(-pivot.dx, -pivot.dy);
    canvas.drawPath(BookNGoLogoPaths.pin(), paint);
    canvas.restore();
  }

  void _paintArrow(Canvas canvas) {
    if (arrowProgress <= 0) return;

    final paint = Paint()
      ..color = foregroundColor.withValues(alpha: arrowProgress)
      ..style = PaintingStyle.fill;

    if (animateArrowDraw) {
      canvas.save();
      canvas.clipPath(BookNGoLogoPaths.arrowFillMask(arrowProgress));
      canvas.drawPath(BookNGoLogoPaths.arrow(), paint);
      canvas.restore();
      return;
    }

    canvas.drawPath(BookNGoLogoPaths.arrow(), paint);
  }

  @override
  bool shouldRepaint(covariant _BookNGoLogoPainter oldDelegate) {
    return oldDelegate.pinProgress != pinProgress ||
        oldDelegate.arrowProgress != arrowProgress ||
        oldDelegate.animateArrowDraw != animateArrowDraw;
  }
}
