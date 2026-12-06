import 'dart:math';
import 'package:flutter/material.dart';
import '../../domain/entities/celebration_effect.dart';

/// Paints stamped celebratory particles (confetti, sparkles, hearts) directly
/// onto the image canvas so they are captured during RepaintBoundary export.
class CelebrationStampPainter extends CustomPainter {
  CelebrationStampPainter({required this.stamps});

  final List<CelebrationStamp> stamps;

  static const List<Color> _palette = [
    Color(0xFFFF5252),
    Color(0xFFFFD740),
    Color(0xFF40C4FF),
    Color(0xFF69F0AE),
    Color(0xFFE040FB),
    Color(0xFFFF6E40),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (stamps.isEmpty) return;

    for (final stamp in stamps) {
      final rng = Random(stamp.seed);
      final count = 28;
      for (var i = 0; i < count; i++) {
        final dx = rng.nextDouble() * size.width;
        final dy = rng.nextDouble() * size.height;
        final radius = 4.0 + rng.nextDouble() * 8.0;
        final color = _palette[rng.nextInt(_palette.length)].withValues(
          alpha: 0.88,
        );
        final paint = Paint()..color = color;

        switch (stamp.type) {
          case CelebrationType.confetti:
            canvas.save();
            canvas.translate(dx, dy);
            canvas.rotate(rng.nextDouble() * pi);
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromCenter(
                  center: Offset.zero,
                  width: radius * 1.6,
                  height: radius * 0.85,
                ),
                const Radius.circular(2),
              ),
              paint,
            );
            canvas.restore();
          case CelebrationType.sparkles:
            _drawSparkle(canvas, Offset(dx, dy), radius * 1.2, paint);
          case CelebrationType.hearts:
            _drawHeart(canvas, Offset(dx, dy), radius * 1.4, paint);
        }
      }
    }
  }

  void _drawSparkle(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawHeart(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path();
    final x = center.dx;
    final y = center.dy;
    path.moveTo(x, y + size * 0.35);
    path.cubicTo(
      x - size * 0.75,
      y - size * 0.25,
      x - size * 0.35,
      y - size * 0.85,
      x,
      y - size * 0.3,
    );
    path.cubicTo(
      x + size * 0.35,
      y - size * 0.85,
      x + size * 0.75,
      y - size * 0.25,
      x,
      y + size * 0.35,
    );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CelebrationStampPainter oldDelegate) {
    return oldDelegate.stamps != stamps;
  }
}
