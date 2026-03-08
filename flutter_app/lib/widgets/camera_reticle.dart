// lib/widgets/camera_reticle.dart

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Subtle targeting reticle painted over the live camera feed.
/// Drawn with [CustomPaint] for zero widget-tree overhead.
class CameraReticle extends StatelessWidget {
  const CameraReticle({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _ReticlePainter(),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _ReticlePainter extends CustomPainter {
  static final Paint _circlePaint = Paint()
    ..color = AppTheme.primary.withOpacity(0.25)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;

  static final Paint _crossPaint = Paint()
    ..color = AppTheme.primary.withOpacity(0.35)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Outer ring
    canvas.drawCircle(center, 64, _circlePaint);
    // Inner ring
    canvas.drawCircle(center, 32, _circlePaint..color = AppTheme.primary.withOpacity(0.40));

    const tickLength = 14.0;
    const gap = 36.0; // gap from centre before tick starts

    // Vertical ticks
    canvas.drawLine(
      center.translate(0, -gap),
      center.translate(0, -(gap + tickLength)),
      _crossPaint,
    );
    canvas.drawLine(
      center.translate(0, gap),
      center.translate(0, gap + tickLength),
      _crossPaint,
    );

    // Horizontal ticks
    canvas.drawLine(
      center.translate(-gap, 0),
      center.translate(-(gap + tickLength), 0),
      _crossPaint,
    );
    canvas.drawLine(
      center.translate(gap, 0),
      center.translate(gap + tickLength, 0),
      _crossPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
