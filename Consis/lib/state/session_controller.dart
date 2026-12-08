import 'package:flutter/foundation.dart';

import '../core/async_state.dart';
import '../logic/one_rep_max.dart';
import '../logic/personal_record.dart';
import '../logic/stats.dart';
import '../models/exercise.dart';
import '../models/set_entry.dart';
import '../models/workout_session.dart';
import '../services/session_repository.dart';

class ExerciseHistory {
  const ExerciseHistory({
    required this.exercise,
    required this.sessions,
    required this.performances,
    required this.chartPoints,
    required this.prEvents,
    required this.bestOneRepMax,
    required this.totalVolume,
  });

  final Exercise exercise;
  final List<WorkoutSession> sessions;
  final List<SessionPerformance> performances;
  final List<ChartPoint> chartPoints;

  /// All PR sets, oldest first.
  final List<SetPerformance> prEvents;
  final double? bestOneRepMax;
  final double totalVolume;

  bool get hasEnoughForChart => chartPoints.length >= 2;

  SessionPerformance? get latestPerformance =>
      performances.isEmpty ? null : performances.last;
}

class SessionSaveResult {
  const SessionSaveResult({
    required this.prImproved,
    required this.bestOneRepMax,
    required this.exerciseId,
  });

  final bool prImproved;
  final double? bestOneRepMax;
  final int exerciseId;
}

class SessionController extends ChangeNotifier {
  SessionController({SessionRepository? repository})
    : _repository = repository ?? SqliteSessionRepository();

  final SessionRepository _repository;

  AsyncState<ExerciseHistory> _state =
      const AsyncLoading<ExerciseHistory>();
  Exercise? _exercise;
  int? _loadedExerciseId;

  AsyncState<ExerciseHistory> get state => _state;
  Exercise? get exercise => _exercise;

  Future<void> loadHistory(Exercise exercise) async {
    _exercise = exercise;
    _loadedExerciseId = exercise.id;
    _state = const AsyncLoading<ExerciseHistory>();
    notifyListeners();

    try {
      final List<WorkoutSession> sessions = await _repository.getForExercise(
        exercise.id!,
      );
      _state = AsyncData<ExerciseHistory>(_build(exercise, sessions));
    } catch (error) {
      debugPrint('SessionController.loadHistory: $error');
      _state = const AsyncError<ExerciseHistory>(kLoadErrorMessage);
    }
    notifyListeners();
  }

  Future<void> reload() async {
    final Exercise? exercise = _exercise;
    if (exercise != null) await loadHistory(exercise);
  }

  Future<WorkoutSession?> latest(int exerciseId) async {
    try {
      return await _repository.latestForExercise(exerciseId);
    } catch (error) {
      debugPrint('SessionController.latest: $error');
      return null;
    }
  }

  /// Saves a session and reports whether it raised the exercise's all-time
  /// best. PRs are recomputed from raw sets before and after the write.
  Future<SessionSaveResult> save(WorkoutSession session) async {
    final double? before = await _bestFor(
      session.exerciseId,
      excludeSessionId: session.id,
    );

    await _repository.save(session);

    final double? after = await _bestFor(session.exerciseId);
    final bool improved =
        after != null && (before == null || isPersonalRecord(after, before));

    if (_loadedExerciseId == session.exerciseId) {
      await reload();
    }

    return SessionSaveResult(
      prImproved: improved,
      bestOneRepMax: after,
      exerciseId: session.exerciseId,
    );
  }

  Future<bool> delete(int sessionId) async {
    try {
      await _repository.delete(sessionId);
      await reload();
      return true;
    } catch (error) {
      debugPrint('SessionController.delete: $error');
      return false;
    }
  }

  /// Public view of the record to beat, used by the session form while the
  /// user types. Excludes the session being edited.
  Future<double?> bestExcluding(int exerciseId, int? excludeSessionId) =>
      _bestFor(exerciseId, excludeSessionId: excludeSessionId);

  /// Highest 1RM already recorded, optionally excluding the session being
  /// edited so its own sets are not compared against themselves.
  Future<double?> _bestFor(
    int exerciseId, {
    int? excludeSessionId,
  }) async {
    final List<WorkoutSession> sessions = await _repository.getForExercise(
      exerciseId,
    );
    double? best;
    for (final WorkoutSession session in sessions) {
      if (excludeSessionId != null && session.id == excludeSessionId) {
        continue;
      }
      for (final SetEntry set in session.sets) {
        final double rm = set.oneRepMax;
        if (best == null || rm > best) best = rm;
      }
    }
    return best;
  }

  /// Whether [sets] would beat the current record. [excludeSessionId] is set
  /// when editing. Returns the value to show in the potential-PR strip.
  Future<double?> potentialPrValue(
    int exerciseId,
    Iterable<SetEntry> sets, {
    int? excludeSessionId,
  }) async {
    final double? best = await _bestFor(
      exerciseId,
      excludeSessionId: excludeSessionId,
    );
    double? candidate;
    for (final SetEntry set in sets) {
      final double rm = set.oneRepMax;
      if (candidate == null || rm > candidate) candidate = rm;
    }
    if (candidate == null) return null;
    if (best == null || candidate > best) return candidate;
    return null;
  }

  ExerciseHistory _build(Exercise exercise, List<WorkoutSession> sessions) {
    final List<SessionPerformance> performances = analyzeSessions(sessions);
    final List<SetEntryWithDate> entries = <SetEntryWithDate>[];
    for (final WorkoutSession session in sessions) {
      for (final SetEntry set in session.sets) {
        entries.add(
          SetEntryWithDate(
            entry: set,
            date: session.date,
            createdAt: session.createdAt,
            exerciseId: session.exerciseId,
          ),
        );
      }
    }

    double totalVolume = 0;
    for (final WorkoutSession session in sessions) {
      totalVolume += session.volume;
    }

    return ExerciseHistory(
      exercise: exercise,
      sessions: sessions,
      performances: performances,
      chartPoints: buildChartPoints(sessions),
      prEvents: prTimeline(entries),
      bestOneRepMax: bestOneRepMax(entries),
      totalVolume: totalVolume,
    );
  }
}
