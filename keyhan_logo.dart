import 'package:flutter/material.dart';
import '../core/theme/keyhan_colors.dart';

class KeyhanLogo extends StatelessWidget {
  final double size;
  final bool showGlow;

  const KeyhanLogo({
    super.key,
    this.size = 64,
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: KeyhanColors.brandGradient,
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: KeyhanColors.cosmicBlue.withValues(alpha: 0.38),
                  blurRadius: size * 0.35,
                  offset: Offset(0, size * 0.1),
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: _KeyhanLogoPainter(),
      ),
    );
  }
}

class _KeyhanLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.28;

    final orbitPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.045
      ..strokeCap = StrokeCap.round;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.45);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: radius * 2.35, height: radius * 1.15),
      orbitPaint,
    );
    canvas.restore();

    final bubblePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: center, width: radius * 1.35, height: radius * 1.05),
          Radius.circular(radius * 0.35),
        ),
      );
    path.moveTo(center.dx - radius * 0.35, center.dy + radius * 0.45);
    path.lineTo(center.dx - radius * 0.62, center.dy + radius * 0.72);
    path.lineTo(center.dx - radius * 0.08, center.dy + radius * 0.50);
    path.close();

    canvas.drawPath(path, bubblePaint);

    final starPaint = Paint()..color = KeyhanColors.nebulaPurple;
    canvas.drawCircle(Offset(center.dx - radius * 0.28, center.dy), radius * 0.09, starPaint);
    canvas.drawCircle(center, radius * 0.09, starPaint);
    canvas.drawCircle(Offset(center.dx + radius * 0.28, center.dy), radius * 0.09, starPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
