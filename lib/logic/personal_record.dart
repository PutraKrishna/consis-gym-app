import '../models/set_entry.dart';
import '../models/workout_session.dart';
import 'one_rep_max.dart';

/// A raw set joined with the date of its session, ready for chronological
/// analysis. `createdAt` breaks same-date ties deterministically.
class SetEntryWithDate {
  const SetEntryWithDate({
    required this.entry,
    required this.date,
    this.createdAt,
    this.exerciseId,
  });

  final SetEntry entry;
  final DateTime date;
  final DateTime? createdAt;
  final int? exerciseId;
}

/// A set with its derived 1RM and whether it set a new record.
class SetPerformance {
  const SetPerformance({
    required this.setEntryId,
    required this.sessionId,
    required this.date,
    required this.setIndex,
    required this.weightKg,
    required this.reps,
    required this.oneRepMax,
    required this.isPr,
  });

  final int? setEntryId;
  final int? sessionId;
  final DateTime date;
  final int setIndex;
  final double weightKg;
  final int reps;
  final double oneRepMax;
  final bool isPr;

  SetEntry get entry => SetEntry(
    id: setEntryId,
    sessionId: sessionId,
    setIndex: setIndex,
    weightKg: weightKg,
    reps: reps,
  );
}

/// Best set of one session, used for the 1RM chart (one point per session).
class SessionPerformance {
  const SessionPerformance({
    required this.session,
    required this.best1RM,
    required this.bestSet,
    required this.hasPr,
    required this.totalVolume,
    required this.setCount,
  });

  final WorkoutSession session;
  final double best1RM;
  final SetEntry bestSet;

  /// The session contains at least one PR set.
  final bool hasPr;
  final double totalVolume;
  final int setCount;

  DateTime get date => session.date;
}

/// Strict comparison: tying the previous best is not a record.
bool isPersonalRecord(double oneRepMax, double previousBest) =>
    oneRepMax > previousBest;

/// Marks PR sets in chronological order: date → created_at → set_index.
///
/// A PR is the first set ever (baseline) or any set whose 1RM is strictly
/// greater than every earlier 1RM. Must only receive sets of one exercise.
List<SetPerformance> analyzePerformance(List<SetEntryWithDate> sets) {
  final List<SetEntryWithDate> ordered = List<SetEntryWithDate>.of(sets)
    ..sort(_compare);

  double? best;
  final List<SetPerformance> result = <SetPerformance>[];
  for (final SetEntryWithDate item in ordered) {
    final double rm = item.entry.oneRepMax;
    final bool pr = best == null || isPersonalRecord(rm, best);
    if (pr) best = rm;
    result.add(
      SetPerformance(
        setEntryId: item.entry.id,
        sessionId: item.entry.sessionId,
        date: item.date,
        setIndex: item.entry.setIndex,
        weightKg: item.entry.weightKg,
        reps: item.entry.reps,
        oneRepMax: rm,
        isPr: pr,
      ),
    );
  }
  return result;
}

/// Performs the analysis per session so the chart gets one point per session
/// and the badge can show on sessions containing a PR.
List<SessionPerformance> analyzeSessions(List<WorkoutSession> sessions) {
  final List<WorkoutSession> ordered = List<WorkoutSession>.of(sessions)
    ..sort((a, b) {
      final int byDate = a.date.compareTo(b.date);
      if (byDate != 0) return byDate;
      return a.createdAt.compareTo(b.createdAt);
    });

  final List<SessionPerformance> result = <SessionPerformance>[];
  double? runningBest;
  for (final WorkoutSession session in ordered) {
    if (session.sets.isEmpty) continue;

    final List<SetEntry> orderedSets = List<SetEntry>.of(session.sets)
      ..sort((a, b) => a.setIndex.compareTo(b.setIndex));

    SetEntry? bestSet;
    double bestRm = 0;
    bool hasPr = false;
    for (final SetEntry set in orderedSets) {
      final double rm = set.oneRepMax;
      if (runningBest == null || isPersonalRecord(rm, runningBest)) {
        runningBest = rm;
        hasPr = true;
      }
      if (bestSet == null ||
          rm > bestRm ||
          (rm == bestRm && set.weightKg > bestSet.weightKg)) {
        bestSet = set;
        bestRm = rm;
      }
    }

    result.add(
      SessionPerformance(
        session: session,
        best1RM: bestRm,
        bestSet: bestSet!,
        hasPr: hasPr,
        totalVolume: session.volume,
        setCount: session.sets.length,
      ),
    );
  }
  return result;
}

/// All PR sets in chronological order, newest last.
List<SetPerformance> prTimeline(List<SetEntryWithDate> sets) =>
    analyzePerformance(sets).where((item) => item.isPr).toList(growable: false);

/// Best 1RM ever recorded for the supplied sets, or null when empty.
double? bestOneRepMax(List<SetEntryWithDate> sets) {
  double? best;
  for (final SetEntryWithDate item in sets) {
    final double rm = item.entry.oneRepMax;
    if (best == null || isPersonalRecord(rm, best)) best = rm;
  }
  return best;
}

int _compare(SetEntryWithDate a, SetEntryWithDate b) {
  final int byDate = a.date.compareTo(b.date);
  if (byDate != 0) return byDate;

  final DateTime? aCreated = a.createdAt;
  final DateTime? bCreated = b.createdAt;
  if (aCreated != null && bCreated != null) {
    final int byCreated = aCreated.compareTo(bCreated);
    if (byCreated != 0) return byCreated;
  } else if (aCreated != null) {
    return 1;
  } else if (bCreated != null) {
    return -1;
  }

  return a.entry.setIndex.compareTo(b.entry.setIndex);
}
