import 'package:flutter/material.dart';

class CloudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..style = PaintingStyle.fill;

    // Draw several clouds at different positions
    _drawCloud(canvas, paint, size, 0.2, 0.3, 0.3);
    _drawCloud(canvas, paint, size, 0.7, 0.2, 0.25);
    _drawCloud(canvas, paint, size, 0.4, 0.6, 0.35);
    _drawCloud(canvas, paint, size, 0.8, 0.7, 0.2);
  }

  void _drawCloud(
    Canvas canvas,
    Paint paint,
    Size size,
    double x,
    double y,
    double scale,
  ) {
    final center = Offset(size.width * x, size.height * y);

    // Draw multiple circles to form a cloud shape
    canvas.drawCircle(center + Offset(-20 * scale, 0), 30 * scale, paint);
    canvas.drawCircle(center + Offset(0, -15 * scale), 25 * scale, paint);
    canvas.drawCircle(center, 35 * scale, paint);
    canvas.drawCircle(center + Offset(20 * scale, 0), 30 * scale, paint);
    canvas.drawCircle(
      center + Offset(10 * scale, 15 * scale),
      20 * scale,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
