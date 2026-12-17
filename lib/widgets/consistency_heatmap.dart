import 'package:material_ui/material_ui.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../core/dimens.dart';
import '../core/formatters.dart';
import '../logic/stats.dart';

/// GitHub-style consistency grid: 7 rows (Monday → Sunday) × one column per
/// week. A full year is scrollable horizontally and starts at the newest week.
/// Intensity stays monochrome (accent opacity) and is based on sets per day.
class ConsistencyHeatmap extends StatefulWidget {
  const ConsistencyHeatmap({super.key, required this.data});

  final ConsistencyData data;

  @override
  State<ConsistencyHeatmap> createState() => _ConsistencyHeatmapState();
}

class _ConsistencyHeatmapState extends State<ConsistencyHeatmap> {
  static const double _labelWidth = 34;
  static const double _cell = 14;
  static const double _gap = 3;

  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scheduleJumpToNewest();
  }

  @override
  void didUpdateWidget(covariant ConsistencyHeatmap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) _scheduleJumpToNewest();
  }

  void _scheduleJumpToNewest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Color _color(AppColors colors, int level) {
    return switch (level) {
      0 => colors.surfaceElevated,
      1 => colors.accent.withValues(alpha: 0.3),
      2 => colors.accent.withValues(alpha: 0.5),
      3 => colors.accent.withValues(alpha: 0.75),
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
      'Min',
    ];
    final int weeks = widget.data.weeks;
    final double gridWidth = (weeks * (_cell + _gap)) - _gap;

    DateTime? previousWeek;
    final List<Widget> monthCells = <Widget>[];
    for (int week = 0; week < weeks; week++) {
      final DateTime weekDate = widget.data.days[week * 7].date;
      final bool showLabel =
          previousWeek == null || previousWeek.month != weekDate.month;
      monthCells.add(
        SizedBox(
          width: _cell + (week == weeks - 1 ? 0 : _gap),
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

    final Widget grid = SizedBox(
      width: gridWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(children: monthCells),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int week = 0; week < weeks; week++)
                Padding(
                  padding: EdgeInsets.only(
                    right: week == weeks - 1 ? 0 : _gap,
                  ),
                  child: Column(
                    children: <Widget>[
                      for (int weekday = 0; weekday < 7; weekday++)
                        _DayCell(
                          key: Key(
                            _key(widget.data.days[week * 7 + weekday].date),
                          ),
                          day: widget.data.days[week * 7 + weekday],
                          size: _cell,
                          color: _color(
                            colors,
                            widget.data.days[week * 7 + weekday].level,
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

    final Widget body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: _labelWidth,
              child: Column(
                children: <Widget>[
                  const SizedBox(height: 20),
                  for (int weekday = 0; weekday < 7; weekday++)
                    SizedBox(
                      height: _cell + _gap,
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
            Expanded(
              child: SingleChildScrollView(
                controller: _scroll,
                scrollDirection: Axis.horizontal,
                child: Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: grid,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '${widget.data.activeDays} hari · ${widget.data.totalSets} set',
          style: context.type.caption.copyWith(color: colors.textMuted),
        ),
        const SizedBox(height: 2),
        Text(
          '${Formatters.dateShort(widget.data.start)} – '
          '${Formatters.dateShort(widget.data.end)}',
          style: context.type.caption.copyWith(
            fontSize: 11,
            color: colors.textMuted,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: <Widget>[
            Icon(Icons.swipe_left, size: 13, color: colors.textMuted),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                'Geser untuk melihat minggu sebelumnya',
                style: context.type.caption.copyWith(
                  fontSize: 11,
                  color: colors.textMuted,
                ),
              ),
            ),
          ],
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
          'Kalender konsistensi ${widget.data.weeks} minggu: '
          '${widget.data.activeDays} hari latihan, ${widget.data.totalSets} set',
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
    final AppColors colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: _ConsistencyHeatmapState._gap),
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
            border: day.level == 0
                ? Border.all(color: colors.borderStrong, width: AppSize.border)
                : null,
          ),
        ),
      ),
    );
  }
}
