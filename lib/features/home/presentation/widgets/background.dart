import 'package:flutter/material.dart';

/// Decoración sin significado lingüístico; no representa un emblema cultural.
class Background extends StatelessWidget {
  const Background({super.key});
  @override
  Widget build(BuildContext context) =>
      IgnorePointer(child: CustomPaint(painter: _PastelPainter()));
}

class _PastelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, 360);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFC5B9E6), Color(0xFFDDEAD7), Color(0xFFF3EAB5)],
        ).createShader(rect),
    );
    final path = Path()
      ..moveTo(0, 165)
      ..cubicTo(size.width * .35, 40, size.width * .65, 280, size.width, 170)
      ..lineTo(size.width, 360)
      ..lineTo(0, 360)
      ..close();
    canvas.drawPath(path, Paint()..color = Colors.white.withValues(alpha: .36));
    final lower = Path()
      ..moveTo(0, 225)
      ..cubicTo(size.width * .4, 110, size.width * .6, 280, size.width, 240)
      ..lineTo(size.width, 360)
      ..lineTo(0, 360)
      ..close();
    canvas.drawPath(
      lower,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xB3F7F7FA), Color(0xFFF7F7FA)],
        ).createShader(rect),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 330, size.width, 30),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00F7F7FA), Color(0xFFF7F7FA)],
        ).createShader(Rect.fromLTWH(0, 330, size.width, 30)),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
