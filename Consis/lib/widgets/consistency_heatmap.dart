import 'package:material_ui/material_ui.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../core/dimens.dart';
import '../core/formatters.dart';
import '../logic/stats.dart';

/// GitHub-style consistency grid: week columns Monday → Sunday, month labels
/// on top, day labels on the left. Intensity stays monochrome (accent opacity)
/// and is based on sets per day.
class ConsistencyHeatmap extends StatelessWidget {
  const ConsistencyHeatmap({super.key, required this.data});

  final ConsistencyData data;

  static const double _labelWidth = 34;
  static const double _gap = 3;

  Color _color(AppColors colors, int level) {
    return switch (level) {
      0 => colors.surfaceAlt,
      1 => colors.accent.withValues(alpha: 0.22),
      2 => colors.accent.withValues(alpha: 0.45),
      3 => colors.accent.withValues(alpha: 0.7),
      _ => colors.accent,
    };
  }

  String _key(DateTime date) =>
      'consistency-${date.year}-${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    const List<String> weekdayLabels = <String>[
      'Sen',
      '',
      'Rab',
      '',
      'Jum',
      '',
      '',
    ];

    final Widget grid = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double rawCell =
            (constraints.maxWidth -
                _labelWidth -
                (_gap * (data.weeks - 1))) /
            data.weeks;
        final double cell = rawCell.clamp(12.0, 26.0);
        final double width =
            _labelWidth + (cell * data.weeks) + (_gap * (data.weeks - 1));

        DateTime? previousWeek;
        final List<Widget> monthCells = <Widget>[];
        for (int week = 0; week < data.weeks; week++) {
          final DateTime weekDate = data.days[week * 7].date;
          final bool showLabel =
              previousWeek == null || previousWeek.month != weekDate.month;
          monthCells.add(
            SizedBox(
              width: cell + (week == data.weeks - 1 ? 0 : _gap),
              height: 16,
              child: showLabel
                  ? OverflowBox(
                      alignment: Alignment.centerLeft,
                      maxWidth: 48,
                      child: Text(
                        Formatters.monthShort(weekDate),
                        maxLines: 1,
                        style: context.type.caption.copyWith(
                          fontSize: 10,
                          color: colors.textMuted,
                        ),
                      ),
                    )
                  : null,
            ),
          );
          previousWeek = weekDate;
        }

        return SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const SizedBox(width: _labelWidth),
                  ...monthCells,
                ],
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: _labelWidth,
                    child: Column(
                      children: <Widget>[
                        for (int weekday = 0; weekday < 7; weekday++)
                          SizedBox(
                            height: cell + _gap,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: weekdayLabels[weekday].isEmpty
                                  ? null
                                  : FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        weekdayLabels[weekday],
                                        style: context.type.caption.copyWith(
                                          fontSize: 11,
                                          color: colors.textMuted,
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  for (int week = 0; week < data.weeks; week++)
                    Padding(
                      padding: EdgeInsets.only(
                        right: week == data.weeks - 1 ? 0 : _gap,
                      ),
                      child: Column(
                        children: <Widget>[
                          for (int weekday = 0; weekday < 7; weekday++)
                            _DayCell(
                              key: Key(
                                _key(data.days[week * 7 + weekday].date),
                              ),
                              day: data.days[week * 7 + weekday],
                              size: cell,
                              color: _color(
                                colors,
                                data.days[week * 7 + weekday].level,
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );

    final Widget body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        grid,
        const SizedBox(height: AppSpacing.sm),
        Text(
          '${data.activeDays} hari · ${data.totalSets} set',
          style: context.type.caption.copyWith(color: colors.textMuted),
        ),
        const SizedBox(height: 2),
        Text(
          '${Formatters.dateShort(data.start)} – ${Formatters.dateShort(data.end)}',
          style: context.type.caption.copyWith(
            fontSize: 11,
            color: colors.textMuted,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Align(
          alignment: Alignment.centerRight,
          child: Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: <Widget>[
              Text(
                'Sedikit',
                style: context.type.caption.copyWith(
                  fontSize: 11,
                  color: colors.textMuted,
                ),
              ),
              for (int level = 1; level <= 4; level++)
                Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: _color(colors, level),
                    borderRadius: BorderRadius.circular(2.5),
                  ),
                ),
              Text(
                'Banyak',
                style: context.type.caption.copyWith(
                  fontSize: 11,
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    return Semantics(
      container: true,
      label:
          'Kalender konsistensi ${data.weeks} minggu: '
          '${data.activeDays} hari latihan, ${data.totalSets} set',
      child: ExcludeSemantics(child: body),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    super.key,
    required this.day,
    required this.size,
    required this.color,
  });

  final ConsistencyDay day;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: ConsistencyHeatmap._gap),
      child: Tooltip(
        message: day.active
            ? '${Formatters.dateLong(day.date)} · ${day.sets} set'
            : '${Formatters.dateLong(day.date)} · tidak ada latihan',
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2.5),
          ),
        ),
      ),
    );
  }
}
