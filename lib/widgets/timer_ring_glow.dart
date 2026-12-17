import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Soft monochrome glow drawn along the moving progress arc of the rest timer
/// ring. When the timer completes ([progress] = 1) the arc covers the whole
/// ring; when paused the screen fades [intensity] to 0.
class TimerRingGlow extends StatelessWidget {
  const TimerRingGlow({
    super.key,
    required this.color,
    required this.intensity,
    required this.progress,
    this.size = 268,
    this.strokeWidth = 10,
  });

  final Color color;

  /// 0 (off) to 1 (full glow), animated by the timer screen.
  final double intensity;

  /// 0 to 1 fraction of the ring currently elapsed.
  final double progress;
  final double size;

  /// Matches the progress ring stroke width.
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: TimerRingGlowPainter(
          color: color,
          intensity: intensity,
          progress: progress,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class TimerRingGlowPainter extends CustomPainter {
  const TimerRingGlowPainter({
    required this.color,
    required this.intensity,
    required this.progress,
    this.strokeWidth = 10,
  });

  final Color color;
  final double intensity;
  final double progress;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final double sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    if (intensity <= 0.001 || sweep <= 0.0005) return;

    final Offset center = size.center(Offset.zero);
    final double radius = (size.shortestSide - strokeWidth) / 2;
    final Rect arcRect = Rect.fromCircle(center: center, radius: radius);
    const double startAngle = -math.pi / 2;

    // Subtle halo only on the moving arc (full ring once completed).
    final Paint tight = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.24 * intensity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    canvas.drawArc(arcRect, startAngle, sweep, false, tight);

    final Paint wide = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 4
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.08 * intensity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawArc(arcRect, startAngle, sweep, false, wide);
  }

  @override
  bool shouldRepaint(covariant TimerRingGlowPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.intensity != intensity ||
        oldDelegate.progress != progress ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
