import 'package:material_ui/material_ui.dart';

/// Monochrome halo drawn behind the rest timer ring while it runs.
///
/// [intensity] runs from 0 (off) to 1 (full glow) and is animated by the
/// timer screen so pausing fades the glow out.
class TimerRingGlow extends StatelessWidget {
  const TimerRingGlow({
    super.key,
    required this.color,
    required this.intensity,
    this.size = 268,
    this.strokeWidth = 10,
  });

  final Color color;
  final double intensity;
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
    this.strokeWidth = 10,
  });

  final Color color;
  final double intensity;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (intensity <= 0.001) return;
    final Offset center = size.center(Offset.zero);
    final double radius = (size.shortestSide - strokeWidth) / 2;

    final Paint tight = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = color.withValues(alpha: 0.55 * intensity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(center, radius, tight);

    final Paint wide = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 4
      ..color = color.withValues(alpha: 0.22 * intensity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22);
    canvas.drawCircle(center, radius, wide);
  }

  @override
  bool shouldRepaint(covariant TimerRingGlowPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.intensity != intensity ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
