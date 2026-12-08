import 'package:material_ui/material_ui.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../core/dimens.dart';
import '../core/formatters.dart';
import '../logic/stats.dart';

/// GitHub-style consistency grid: 12 week columns, Monday → Sunday rows.
/// Intensity is monochrome (accent opacity) and based on sets per day.
class ConsistencyHeatmap extends StatelessWidget {
  const ConsistencyHeatmap({super.key, required this.data});

  final ConsistencyData data;

  static const double _labelWidth = 24;
  static const double _gap = 3;

  Color _color(AppColors colors, int level) {
    return switch (level) {
      0 => colors.surfaceAlt,
      1 => colors.accent.withValues(alpha: 0.18),
      2 => colors.accent.withValues(alpha: 0.38),
      3 => colors.accent.withValues(alpha: 0.62),
      _ => colors.accent,
    };
  }

  String _key(DateTime date) =>
      'consistency-${date.year}-${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final List<String> weekdayLabels = <String>[
      'S',
      'S',
      'R',
      'K',
      'J',
      'S',
      'M',
    ];
    final double cell = ((MediaQuery.sizeOf(context).width -
                AppSpacing.screen * 2 -
                AppSpacing.card * 2 -
                _labelWidth -
                (_gap * (data.weeks - 1))) /
            data.weeks)
        .floorToDouble()
        .clamp(12, 24);

    final Widget grid = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ClipRect(
          child: Row(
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
                          child: Text(
                            weekdayLabels[weekday],
                            style: context.type.caption.copyWith(
                              fontSize: 11,
                              color: colors.textMuted,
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
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '${data.activeDays} hari · ${data.totalSets} set',
          style: context.type.caption.copyWith(color: colors.textMuted),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Wrap(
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
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: _color(colors, level),
                  borderRadius: BorderRadius.circular(2),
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
        const SizedBox(height: AppSpacing.xxs),
        Text(
          '${Formatters.dateShort(data.start)} – ${Formatters.dateShort(data.end)}',
          style: context.type.caption.copyWith(
            fontSize: 11,
            color: colors.textMuted,
          ),
        ),
      ],
    );

    return Semantics(
      container: true,
      label:
          'Kalender konsistensi ${data.weeks} minggu: '
          '${data.activeDays} hari latihan, ${data.totalSets} set',
      child: ExcludeSemantics(child: grid),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({super.key, required this.day, required this.size, required this.color});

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
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }
}
