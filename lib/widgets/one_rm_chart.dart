import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../core/dimens.dart';
import '../core/formatters.dart';
import '../logic/stats.dart';

/// 1RM line chart: one point per session, PR points ringed, Y axis labelled
/// in kg and the last point annotated directly.
class OneRmChart extends StatelessWidget {
  const OneRmChart({
    super.key,
    required this.points,
    required this.exerciseName,
    this.height = 220,
  });

  final List<ChartPoint> points;
  final String exerciseName;
  final double height;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    if (points.length < 2) {
      return SizedBox(
        height: 120,
        child: Center(
          child: Text(
            'Butuh minimal 2 sesi untuk grafik',
            style: context.type.caption,
          ),
        ),
      );
    }

    double minValue = points.first.oneRepMax;
    double maxValue = points.first.oneRepMax;
    for (final ChartPoint point in points) {
      if (point.oneRepMax < minValue) minValue = point.oneRepMax;
      if (point.oneRepMax > maxValue) maxValue = point.oneRepMax;
    }
    final double spread = maxValue - minValue;
    final double pad = spread * 0.12 > 1 ? spread * 0.12 : 1;
    final double rawMin = minValue - pad;
    final double rawMax = maxValue + pad;
    const List<double> steps = <double>[
      1,
      2,
      5,
      10,
      20,
      25,
      50,
      100,
      200,
      250,
      500,
      1000,
    ];
    double step = steps.last;
    for (final double candidate in steps) {
      if ((rawMax - rawMin) / candidate <= 3) {
        step = candidate;
        break;
      }
    }
    final double yMin = (rawMin / step).floorToDouble() * step;
    final double yMax = (rawMax / step).ceilToDouble() * step;
    final double interval = step;

    final List<FlSpot> spots = <FlSpot>[
      for (int i = 0; i < points.length; i++)
        FlSpot(i.toDouble(), points[i].oneRepMax),
    ];
    final ChartPoint last = points.last;

    return Semantics(
      label:
          'Grafik 1RM $exerciseName, ${points.length} sesi, '
          'terakhir ${Formatters.oneDecimal(last.oneRepMax)} kilogram',
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            const double left = 60;
            const double bottom = 24;
            const double top = 10;
            const double right = 12;
            const double plotWidth = 0;
            final double width =
                constraints.maxWidth - left - right - plotWidth;
            final double chartHeight = height - top - bottom;

            return Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: LineChart(
                    LineChartData(
                      minX: 0,
                      maxX: (points.length - 1).toDouble(),
                      minY: yMin,
                      maxY: yMax,
                      clipData: const FlClipData.none(),
                      borderData: FlBorderData(show: false),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: interval,
                        getDrawingHorizontalLine: (_) => FlLine(
                          color: colors.chartGrid,
                          strokeWidth: AppSize.border,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: left,
                            interval: interval,
                            getTitlesWidget: (double value, TitleMeta meta) {
                              return SideTitleWidget(
                                meta: meta,
                                child: Text(
                                  '${value.round()} kg',
                                  maxLines: 1,
                                  softWrap: false,
                                  style: context.type.caption.copyWith(
                                    fontSize: 11,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: bottom,
                            interval: (points.length - 1).toDouble(),
                            getTitlesWidget: (double value, TitleMeta meta) {
                              final int index = value.round();
                              if (index < 0 || index >= points.length) {
                                return const SizedBox.shrink();
                              }
                              return SideTitleWidget(
                                meta: meta,
                                fitInside: SideTitleFitInsideData.fromTitleMeta(
                                  meta,
                                ),
                                child: Text(
                                  Formatters.dateShort(points[index].date),
                                  maxLines: 1,
                                  softWrap: false,
                                  style: context.type.caption.copyWith(
                                    fontSize: 11,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      lineTouchData: LineTouchData(
                        touchSpotThreshold: 24,
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipColor: (_) => colors.surfaceAlt,
                          getTooltipItems: (List<LineBarSpot> touched) {
                            return touched.map((LineBarSpot spot) {
                              final ChartPoint point = points[spot.x.toInt()];
                              return LineTooltipItem(
                                '${Formatters.weight(point.oneRepMax)}\n',
                                context.type.bodyStrong.copyWith(
                                  color: colors.text,
                                ),
                                children: <TextSpan>[
                                  TextSpan(
                                    text: Formatters.dateShort(point.date),
                                    style: context.type.caption.copyWith(
                                      color: colors.textMuted,
                                    ),
                                  ),
                                ],
                              );
                            }).toList(growable: false);
                          },
                        ),
                      ),
                      lineBarsData: <LineChartBarData>[
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          curveSmoothness: 0.22,
                          barWidth: 2,
                          color: colors.accent,
                          shadow: Shadow(
                            color: colors.accent.withValues(alpha: 0.45),
                            blurRadius: 8,
                          ),
                          dotData: FlDotData(
                            show: true,
                            getDotPainter:
                                (FlSpot spot, double percent, LineChartBarData bar, int index) {
                              final bool pr = points[index].isPr;
                              return FlDotCirclePainter(
                                radius: pr ? 5 : 3,
                                color: colors.accent,
                                strokeWidth: pr ? 4 : 0,
                                strokeColor: colors.bg,
                              );
                            },
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: <Color>[
                                colors.accent.withValues(alpha: 0.18),
                                colors.accent.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    duration: AppDurations.chart,
                  ),
                ),
                Positioned(
                  left: (left +
                          ((points.length - 1) / (points.length - 1)) * width -
                          32)
                      .clamp(0, constraints.maxWidth - 64),
                  top: (top +
                          (1 -
                                  ((last.oneRepMax - yMin) / (yMax - yMin))) *
                              chartHeight -
                          26)
                      .clamp(0, height - 20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceElevated,
                      borderRadius: BorderRadius.circular(AppRadius.badge),
                      border: Border.all(
                        color: colors.border,
                        width: AppSize.border,
                      ),
                    ),
                    child: Text(
                      Formatters.oneDecimal(last.oneRepMax),
                      style: context.type.caption.copyWith(
                        color: colors.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
