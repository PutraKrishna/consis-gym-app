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
  });

  final double volume;
  final double previousVolume;
  final int sessions;
  final int sets;
  final int prs;

  /// Seven values, Monday → Sunday, of the current week.
  final List<double> dailyVolume;
  final DateTime weekStart;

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
