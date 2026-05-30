import 'dart:ui';
import 'package:flutter/material.dart';

class LogoPainter extends CustomPainter {
  final double progress;
  final ValueChanged<Offset>? onTipCalculated;
  final Color primaryColor;
  final Color accentColor;

  LogoPainter({
    required this.progress,
    this.onTipCalculated,
    this.primaryColor = const Color(0xFFD946EF), // Neon Fuchsia/Pink
    this.accentColor = const Color(0xFF06B6D4),  // Neon Cyan
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double cy = size.height / 2;
    final double scale = size.width / 200; // design is based on a 200x200 canvas

    final Path fullPath = Path();

    // Inner bowl ('a' shape circle)
    final double r = 32 * scale;
    fullPath.moveTo(cx + r, cy);

    // Inner circle (drawn counter-clockwise for natural flow)
    fullPath.cubicTo(
      cx + r, cy - r * 0.552,
      cx + r * 0.552, cy - r,
      cx, cy - r,
    );
    fullPath.cubicTo(
      cx - r * 0.552, cy - r,
      cx - r, cy - r * 0.552,
      cx - r, cy,
    );
    fullPath.cubicTo(
      cx - r, cy + r * 0.552,
      cx - r * 0.552, cy + r,
      cx, cy + r,
    );
    fullPath.cubicTo(
      cx + r * 0.552, cy + r,
      cx + r, cy + r * 0.552,
      cx + r, cy,
    );

    // Stem of the 'a' going down
    final double stemBottom = cy + r * 0.55;
    fullPath.lineTo(cx + r, stemBottom);

    // Outer spiral wrapper (wrapping around the circle)
    // Wrap down and right
    fullPath.cubicTo(
      cx + r, stemBottom + r * 0.45,
      cx + r * 1.5, cy + r * 1.5,
      cx + r * 1.6, cy + r * 1.5,
    );

    // Wrap bottom
    fullPath.cubicTo(
      cx + r * 1.8, cy + r * 1.5,
      cx, cy + r * 2.3,
      cx, cy + r * 2.3,
    );

    // Wrap left
    fullPath.cubicTo(
      cx - r * 2.3, cy + r * 2.3,
      cx - r * 2.3, cy - r * 1.8,
      cx - r * 2.3, cy - r * 1.8,
    );

    // Wrap top
    fullPath.cubicTo(
      cx - r * 2.3, cy - r * 2.5,
      cx, cy - r * 2.5,
      cx, cy - r * 2.5,
    );

    // Wrap right and curve back down
    fullPath.cubicTo(
      cx + r * 2.3, cy - r * 2.5,
      cx + r * 2.3, cy - r * 0.5,
      cx + r * 2.3, cy - r * 0.5,
    );

    // Dynamic tail ending
    fullPath.cubicTo(
      cx + r * 2.3, cy + r * 1.2,
      cx + r * 1.6, cy + r * 1.7,
      cx + r * 2.5, cy + r * 2.0,
    );

    // Extract path segment based on progress
    final Path currentPath = Path();
    Offset tipPosition = Offset(cx + r, cy); // default start position

    final List<PathMetric> metrics = fullPath.computeMetrics().toList();
    if (metrics.isNotEmpty) {
      final PathMetric metric = metrics.first;
      final double totalLength = metric.length;
      final double extractLength = totalLength * progress;

      currentPath.addPath(metric.extractPath(0.0, extractLength), Offset.zero);

      final Tangent? tangent = metric.getTangentForOffset(extractLength);
      if (tangent != null) {
        tipPosition = tangent.position;
        // Schedule callback to send tip position back
        if (onTipCalculated != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            onTipCalculated!(tipPosition);
          });
        }
      }
    }

    // Gradient Shader for the strokes
    final Rect rect = Rect.fromCircle(center: Offset(cx, cy), radius: r * 2.5);
    final Gradient strokeGradient = LinearGradient(
      colors: [primaryColor, accentColor, primaryColor],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
    final Shader shader = strokeGradient.createShader(rect);

    // Draw Glow Pass 1 (Deep large blur)
    final Paint glowPaint1 = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22.0 * scale
      ..strokeCap = StrokeCap.round
      ..shader = shader
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 18.0 * scale);
    canvas.drawPath(currentPath, glowPaint1);

    // Draw Glow Pass 2 (Slightly sharper neon core glow)
    final Paint glowPaint2 = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10.0 * scale
      ..strokeCap = StrokeCap.round
      ..shader = shader
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6.0 * scale);
    canvas.drawPath(currentPath, glowPaint2);

    // Draw Inner Core Line (Solid bright lines)
    final Paint corePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5 * scale
      ..strokeCap = StrokeCap.round
      ..color = Colors.white; // Bright white core for realistic neon
    canvas.drawPath(currentPath, corePaint);
  }

  @override
  bool shouldRepaint(covariant LogoPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor;
  }
}
