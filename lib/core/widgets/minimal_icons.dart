import 'package:flutter/material.dart';
import 'package:book_n_go/core/theme/app_colors.dart';

/// Trazos finos para correo, lugar y horario.
class MinimalIcon extends StatelessWidget {
  const MinimalIcon(this.kind, {super.key, this.size = 22});

  final MinimalIconKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _MinimalIconPainter(kind, AppColors.textPrimary),
    );
  }
}

enum MinimalIconKind { mail, pin, clock, phone }

class _MinimalIconPainter extends CustomPainter {
  _MinimalIconPainter(this.kind, this.color);

  final MinimalIconKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.07
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final scale = size.width / 24;
    canvas.scale(scale);

    switch (kind) {
      case MinimalIconKind.mail:
        final rect = RRect.fromRectAndRadius(
          const Rect.fromLTWH(2.5, 5, 19, 14),
          const Radius.circular(2),
        );
        canvas.drawRRect(rect, paint);
        final flap = Path()
          ..moveTo(3.2, 6.2)
          ..lineTo(12, 13)
          ..lineTo(20.8, 6.2);
        canvas.drawPath(flap, paint);
      case MinimalIconKind.pin:
        final pin = Path()
          ..moveTo(12, 21.5)
          ..cubicTo(12, 21.5, 5, 14.2, 5, 9.2)
          ..cubicTo(5, 5.3, 8.1, 2.5, 12, 2.5)
          ..cubicTo(15.9, 2.5, 19, 5.3, 19, 9.2)
          ..cubicTo(19, 14.2, 12, 21.5, 12, 21.5)
          ..close();
        canvas.drawPath(pin, paint);
        canvas.drawCircle(const Offset(12, 9.2), 2.1, paint);
      case MinimalIconKind.clock:
        canvas.drawCircle(const Offset(12, 12), 8.2, paint);
        canvas.drawLine(const Offset(12, 12), const Offset(12, 7.4), paint);
        canvas.drawLine(const Offset(12, 12), const Offset(15.4, 14.2), paint);
      case MinimalIconKind.phone:
        final phone = Path()
          ..moveTo(8, 4.5)
          ..lineTo(10.2, 4.5)
          ..lineTo(11.4, 7.6)
          ..lineTo(9.6, 8.8)
          ..cubicTo(10.6, 11.2, 12.8, 13.4, 15.2, 14.4)
          ..lineTo(16.4, 12.6)
          ..lineTo(19.5, 13.8)
          ..lineTo(19.5, 16)
          ..cubicTo(19.5, 17.6, 18.2, 19.2, 16.4, 19.2)
          ..cubicTo(10.2, 18.6, 5.4, 13.8, 4.8, 7.6)
          ..cubicTo(4.8, 5.8, 6.4, 4.5, 8, 4.5)
          ..close();
        canvas.drawPath(phone, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MinimalIconPainter oldDelegate) {
    return oldDelegate.kind != kind || oldDelegate.color != color;
  }
}
