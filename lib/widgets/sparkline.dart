import 'package:material_ui/material_ui.dart';

import '../core/app_colors.dart';
import '../core/dimens.dart';

/// Daily volume sparkline with a soft white glow, one point per value.
class Sparkline extends StatelessWidget {
  const Sparkline({
    super.key,
    required this.values,
    this.height = 54,
    this.semanticLabel,
  });

  final List<double> values;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Semantics(
      label: semanticLabel,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _SparklinePainter(
            values: values,
            line: colors.accent,
            grid: colors.chartGrid,
          ),
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({
    required this.values,
    required this.line,
    required this.grid,
  });

  final List<double> values;
  final Color line;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    const double padding = 6;
    final double usableHeight = size.height - padding * 2;
    double maxValue = 0;
    for (final double value in values) {
      if (value > maxValue) maxValue = value;
    }
    if (maxValue <= 0) maxValue = 1;

    final Paint gridPaint = Paint()
      ..color = grid
      ..strokeWidth = AppSize.border;
    canvas.drawLine(
      Offset(0, size.height - padding),
      Offset(size.width, size.height - padding),
      gridPaint,
    );

    final double step = values.length == 1
        ? size.width
        : size.width / (values.length - 1);
    final double firstX = values.length == 1 ? size.width / 2 : 0;
    final Path path = Path();
    for (int i = 0; i < values.length; i++) {
      final double x = values.length == 1 ? firstX : i * step;
      final double y =
          size.height - padding - (values[i] / maxValue) * usableHeight;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final Paint glow = Paint()
      ..color = line.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(path, glow);

    final Paint stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, stroke);

    final Offset last = Offset(
      values.length == 1 ? firstX : (values.length - 1) * step,
      size.height -
          padding -
          (values.last / maxValue) * usableHeight,
    );
    canvas.drawCircle(last, 4, Paint()..color = line);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.line != line ||
        oldDelegate.grid != grid;
  }
}
