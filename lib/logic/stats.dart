import '../models/date_only.dart';
import '../models/set_entry.dart';
import '../models/workout_session.dart';
import 'one_rep_max.dart';
import 'personal_record.dart';

/// Sum of weight × reps.
double sessionVolume(Iterable<SetEntry> sets) =>
    sets.fold<double>(0, (sum, set) => sum + set.weightKg * set.reps);

/// Minimal input for weekly aggregation, kept free of repository types.
class StatSession {
  const StatSession({required this.date, required this.sets, this.hasPr = false});

  final DateTime date;
  final List<SetEntry> sets;
  final bool hasPr;

  factory StatSession.fromSession(WorkoutSession session, {bool hasPr = false}) {
    return StatSession(date: session.date, sets: session.sets, hasPr: hasPr);
  }
}

class WeeklyStats {
  const WeeklyStats({
    required this.volume,
    required this.previousVolume,
    required this.sessions,
    required this.sets,
    required this.prs,
    required this.dailyVolume,
    required this.weekStart,
    this.elapsedDays = 7,
  });

  final double volume;
  final double previousVolume;
  final int sessions;
  final int sets;
  final int prs;

  /// Seven values, Monday → Sunday, of the current week.
  final List<double> dailyVolume;
  final DateTime weekStart;

  /// Number of days of the current week that have occurred, 1 (Monday) .. 7.
  final int elapsedDays;

  /// Daily volume from Monday through today only; future days are omitted.
  List<double> get elapsedDailyVolume {
    final int days = elapsedDays < 1
        ? 1
        : (elapsedDays > dailyVolume.length ? dailyVolume.length : elapsedDays);
    return List<double>.unmodifiable(dailyVolume.take(days));
  }

  /// Null when there is no previous-week volume to compare against.
  double? get deltaPercent {
    if (previousVolume <= 0) return null;
    return ((volume - previousVolume) / previousVolume) * 100;
  }

  bool get isEmpty => sessions == 0;
}

WeeklyStats computeWeeklyStats(
  List<StatSession> sessions, {
  DateTime? now,
}) {
  final DateTime reference = dateOnly(now ?? DateTime.now());
  final DateTime weekStart = reference.subtract(
    Duration(days: reference.weekday - DateTime.monday),
  );
  final DateTime weekEnd = weekStart.add(const Duration(days: 7));
  final DateTime previousStart = weekStart.subtract(const Duration(days: 7));

  double volume = 0;
  double previousVolume = 0;
  int sessionCount = 0;
  int setCount = 0;
  int prCount = 0;
  final List<double> daily = List<double>.filled(7, 0);

  for (final StatSession session in sessions) {
    final DateTime day = dateOnly(session.date);
    final double sessionTotal = sessionVolume(session.sets);

    if (!day.isBefore(weekStart) && day.isBefore(weekEnd)) {
      volume += sessionTotal;
      sessionCount++;
      setCount += session.sets.length;
      if (session.hasPr) prCount++;
      final int index = day.difference(weekStart).inDays;
      if (index >= 0 && index < 7) daily[index] += sessionTotal;
    } else if (!day.isBefore(previousStart) && day.isBefore(weekStart)) {
      previousVolume += sessionTotal;
    }
  }

  return WeeklyStats(
    volume: volume,
    previousVolume: previousVolume,
    sessions: sessionCount,
    sets: setCount,
    prs: prCount,
    dailyVolume: List<double>.unmodifiable(daily),
    weekStart: weekStart,
    elapsedDays: reference.difference(weekStart).inDays + 1,
  );
}

/// One point per session: the best 1RM of that session.
class ChartPoint {
  const ChartPoint({
    required this.date,
    required this.oneRepMax,
    required this.isPr,
  });

  final DateTime date;
  final double oneRepMax;
  final bool isPr;
}

List<ChartPoint> buildChartPoints(List<WorkoutSession> sessions) {
  return analyzeSessions(sessions)
      .map(
        (item) => ChartPoint(
          date: item.date,
          oneRepMax: item.best1RM,
          isPr: item.hasPr,
        ),
      )
      .toList(growable: false);
}

enum ChartRange { oneMonth, threeMonths, oneYear, all }

List<ChartPoint> filterChartPoints(
  List<ChartPoint> points,
  ChartRange range, {
  DateTime? now,
}) {
  if (range == ChartRange.all || points.isEmpty) return points;
  final DateTime reference = dateOnly(now ?? DateTime.now());
  final int days = switch (range) {
    ChartRange.oneMonth => 30,
    ChartRange.threeMonths => 90,
    ChartRange.oneYear => 365,
    ChartRange.all => 0,
  };
  final DateTime cutoff = reference.subtract(Duration(days: days));
  return points
      .where((point) => !dateOnly(point.date).isBefore(cutoff))
      .toList(growable: false);
}

/// One day of the consistency heatmap.
class ConsistencyDay {
  const ConsistencyDay({
    required this.date,
    required this.sessions,
    required this.sets,
    required this.volume,
  });

  final DateTime date;
  final int sessions;
  final int sets;
  final double volume;

  bool get active => sessions > 0;

  /// 0 = rest, 1 = 1–4 set, 2 = 5–9 set, 3 = 10–14 set, 4 = 15+ set.
  int get level {
    if (sessions == 0) return 0;
    if (sets < 5) return 1;
    if (sets < 10) return 2;
    if (sets < 15) return 3;
    return 4;
  }
}

class ConsistencyData {
  const ConsistencyData({
    required this.days,
    required this.weeks,
    required this.start,
    required this.end,
  });

  /// 7 × [weeks] days, Monday first.
  final List<ConsistencyDay> days;
  final int weeks;
  final DateTime start;
  final DateTime end;

  int get activeDays => days.where((day) => day.active).length;

  int get totalSets =>
      days.fold<int>(0, (sum, day) => sum + day.sets);

  int get totalSessions =>
      days.fold<int>(0, (sum, day) => sum + day.sessions);
}

/// Builds the last [weeks] calendar weeks (Monday → Sunday) ending with the
/// current week. Days without training are included with zero counts so the
/// grid always has 7 × weeks cells.
ConsistencyData buildConsistency(
  List<StatSession> sessions, {
  DateTime? now,
  int weeks = 12,
}) {
  final DateTime reference = dateOnly(now ?? DateTime.now());
  final DateTime weekStart = reference.subtract(
    Duration(days: reference.weekday - DateTime.monday),
  );
  final DateTime end = weekStart.add(const Duration(days: 6));
  final DateTime start = weekStart.subtract(Duration(days: (weeks - 1) * 7));

  final Map<DateTime, ({int sessions, int sets, double volume})> aggregates =
      <DateTime, ({int sessions, int sets, double volume})>{};
  for (final StatSession session in sessions) {
    final DateTime day = dateOnly(session.date);
    if (day.isBefore(start) || day.isAfter(end)) continue;
    final ({int sessions, int sets, double volume})? current = aggregates[day];
    aggregates[day] = (
      sessions: (current?.sessions ?? 0) + 1,
      sets: (current?.sets ?? 0) + session.sets.length,
      volume: (current?.volume ?? 0) + sessionVolume(session.sets),
    );
  }

  final List<ConsistencyDay> days = <ConsistencyDay>[];
  for (int i = 0; i < weeks * 7; i++) {
    final DateTime date = start.add(Duration(days: i));
    final ({int sessions, int sets, double volume})? aggregate =
        aggregates[date];
    days.add(
      ConsistencyDay(
        date: date,
        sessions: aggregate?.sessions ?? 0,
        sets: aggregate?.sets ?? 0,
        volume: aggregate?.volume ?? 0,
      ),
    );
  }

  return ConsistencyData(
    days: List<ConsistencyDay>.unmodifiable(days),
    weeks: weeks,
    start: start,
    end: end,
  );
}

/// Highest 1RM across a session list, or null when empty.
double? bestOneRepMaxOfSessions(List<WorkoutSession> sessions) {
  double? best;
  for (final WorkoutSession session in sessions) {
    for (final SetEntry set in session.sets) {
      final double rm = set.oneRepMax;
      if (best == null || rm > best) best = rm;
    }
  }
  return best;
}
