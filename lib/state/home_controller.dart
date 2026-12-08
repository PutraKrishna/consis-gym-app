import 'package:flutter/foundation.dart';

import '../core/async_state.dart';
import '../logic/one_rep_max.dart';
import '../logic/personal_record.dart';
import '../logic/stats.dart';
import '../models/exercise.dart';
import '../models/set_entry.dart';
import '../models/workout_session.dart';
import '../services/exercise_repository.dart';
import '../services/session_repository.dart';

class PrHighlight {
  const PrHighlight({
    required this.exerciseId,
    required this.exerciseName,
    required this.oneRepMax,
    required this.date,
  });

  final int exerciseId;
  final String exerciseName;
  final double oneRepMax;
  final DateTime date;
}

class RecentSessionSummary {
  const RecentSessionSummary({
    required this.session,
    required this.exerciseName,
    required this.bestOneRepMax,
    required this.hasPr,
  });

  final WorkoutSession session;
  final String exerciseName;
  final double bestOneRepMax;
  final bool hasPr;
}

class HomeData {
  const HomeData({
    required this.weekly,
    required this.consistency,
    required this.latestPr,
    required this.recentSessions,
    required this.exerciseCount,
    required this.hasSessions,
  });

  final WeeklyStats weekly;
  final ConsistencyData consistency;
  final PrHighlight? latestPr;
  final List<RecentSessionSummary> recentSessions;
  final int exerciseCount;
  final bool hasSessions;

  bool get isEmpty => !hasSessions;
}

class HomeController extends ChangeNotifier {
  HomeController({
    ExerciseRepository? exerciseRepository,
    SessionRepository? sessionRepository,
  }) : _exercises = exerciseRepository ?? SqliteExerciseRepository(),
       _sessions = sessionRepository ?? SqliteSessionRepository();

  final ExerciseRepository _exercises;
  final SessionRepository _sessions;

  AsyncState<HomeData> _state = const AsyncLoading<HomeData>();

  AsyncState<HomeData> get state => _state;

  Future<void> load() async {
    _state = const AsyncLoading<HomeData>();
    notifyListeners();
    try {
      final List<Exercise> exercises = await _exercises.getAll();
      final List<SessionWithExercise> all = await _sessions.getAll();

      final Map<int, List<WorkoutSession>> byExercise =
          <int, List<WorkoutSession>>{};
      final Map<int, Exercise> exerciseById = <int, Exercise>{
        for (final Exercise exercise in exercises)
          if (exercise.id != null) exercise.id!: exercise,
      };
      for (final SessionWithExercise item in all) {
        byExercise
            .putIfAbsent(item.session.exerciseId, () => <WorkoutSession>[])
            .add(item.session);
      }

      final List<StatSession> statSessions = <StatSession>[];
      final Map<int, bool> prBySession = <int, bool>{};
      PrHighlight? latestPr;
      DateTime? latestPrDate;

      for (final MapEntry<int, List<WorkoutSession>> entry in byExercise.entries) {
        final List<WorkoutSession> sessions = entry.value
          ..sort((a, b) {
            final int byDate = a.date.compareTo(b.date);
            if (byDate != 0) return byDate;
            return a.createdAt.compareTo(b.createdAt);
          });
        final Exercise? exercise = exerciseById[entry.key];
        if (exercise == null) continue;

        final List<SetEntryWithDate> rawSets = <SetEntryWithDate>[];
        for (final WorkoutSession session in sessions) {
          for (final SetEntry set in session.sets) {
            rawSets.add(
              SetEntryWithDate(
                entry: set,
                date: session.date,
                createdAt: session.createdAt,
              ),
            );
          }
        }
        final List<SetPerformance> prs = prTimeline(rawSets);
        for (final SetPerformance pr in prs) {
          final DateTime stamp = pr.date;
          if (latestPrDate == null || !stamp.isBefore(latestPrDate)) {
            latestPrDate = stamp;
            latestPr = PrHighlight(
              exerciseId: exercise.id!,
              exerciseName: exercise.name,
              oneRepMax: pr.oneRepMax,
              date: pr.date,
            );
          }
        }

        final List<SessionPerformance> analysed = analyzeSessions(sessions);
        for (final SessionPerformance performance in analysed) {
          final int? id = performance.session.id;
          if (id != null) prBySession[id] = performance.hasPr;
          statSessions.add(
            StatSession.fromSession(
              performance.session,
              hasPr: performance.hasPr,
            ),
          );
        }
      }

      final List<RecentSessionSummary> recent = <RecentSessionSummary>[];
      for (final SessionWithExercise item in all.take(3)) {
        double best = 0;
        for (final SetEntry set in item.session.sets) {
          final double rm = set.oneRepMax;
          if (rm > best) best = rm;
        }
        recent.add(
          RecentSessionSummary(
            session: item.session,
            exerciseName: item.exerciseName,
            bestOneRepMax: best,
            hasPr: prBySession[item.session.id] ?? false,
          ),
        );
      }

      _state = AsyncData<HomeData>(
        HomeData(
          weekly: computeWeeklyStats(statSessions),
          consistency: buildConsistency(statSessions, weeks: 52),
          latestPr: latestPr,
          recentSessions: List<RecentSessionSummary>.unmodifiable(recent),
          exerciseCount: exercises.length,
          hasSessions: all.isNotEmpty,
        ),
      );
    } catch (error) {
      debugPrint('HomeController.load: $error');
      _state = const AsyncError<HomeData>(kLoadErrorMessage);
    }
    notifyListeners();
  }
}
