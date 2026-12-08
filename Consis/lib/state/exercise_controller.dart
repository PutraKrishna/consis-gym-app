import 'package:flutter/foundation.dart';

import '../models/exercise.dart';
import '../services/exercise_repository.dart';
import '../services/repository_exceptions.dart';
import '../services/session_repository.dart';
import '../logic/one_rep_max.dart';
import '../logic/personal_record.dart';
import '../core/async_state.dart';

/// An exercise plus everything the list tile needs, derived from raw sets.
class ExerciseSummary {
  const ExerciseSummary({
    required this.exercise,
    required this.bestOneRepMax,
    required this.sessionCount,
  });

  final Exercise exercise;
  final double? bestOneRepMax;
  final int sessionCount;
}

class ExerciseController extends ChangeNotifier {
  ExerciseController({
    ExerciseRepository? exerciseRepository,
    SessionRepository? sessionRepository,
  }) : _exercises = exerciseRepository ?? SqliteExerciseRepository(),
       _sessions = sessionRepository ?? SqliteSessionRepository();

  final ExerciseRepository _exercises;
  final SessionRepository _sessions;

  AsyncState<List<ExerciseSummary>> _state = const AsyncLoading<List<ExerciseSummary>>();
  String _query = '';
  String? _muscleFilter;

  AsyncState<List<ExerciseSummary>> get state => _state;

  /// Summaries after search + muscle filter, newest data first.
  List<ExerciseSummary> get visible {
    final List<ExerciseSummary> all = _state.dataOrNull ?? const <ExerciseSummary>[];
    final String query = _query.trim().toLowerCase();
    return all.where((summary) {
      final bool matchesName =
          query.isEmpty || summary.exercise.name.toLowerCase().contains(query);
      final bool matchesGroup =
          _muscleFilter == null ||
          summary.exercise.muscleGroup == _muscleFilter;
      return matchesName && matchesGroup;
    }).toList(growable: false);
  }

  /// All summaries ignoring search/filter (used for stats and pickers).
  List<ExerciseSummary> get all =>
      _state.dataOrNull ?? const <ExerciseSummary>[];

  String get query => _query;
  String? get muscleFilter => _muscleFilter;

  bool get isFiltering => _query.trim().isNotEmpty || _muscleFilter != null;

  void setQuery(String value) {
    if (value == _query) return;
    _query = value;
    notifyListeners();
  }

  void setMuscleFilter(String? value) {
    if (value == _muscleFilter) return;
    _muscleFilter = value;
    notifyListeners();
  }

  void clearFilters() {
    _query = '';
    _muscleFilter = null;
    notifyListeners();
  }

  Future<void> load() async {
    _state = const AsyncLoading<List<ExerciseSummary>>();
    notifyListeners();
    try {
      final List<Exercise> exercises = await _exercises.getAll();
      final List<SessionWithExercise> allSessions = await _sessions.getAll();
      final Map<int, List<SessionWithExercise>> byExercise =
          <int, List<SessionWithExercise>>{};
      for (final SessionWithExercise item in allSessions) {
        byExercise
            .putIfAbsent(item.session.exerciseId, () => <SessionWithExercise>[])
            .add(item);
      }

      final List<ExerciseSummary> summaries = <ExerciseSummary>[];
      for (final Exercise exercise in exercises) {
        final List<SessionWithExercise> sessions =
            byExercise[exercise.id] ?? const <SessionWithExercise>[];
        double? best;
        for (final SessionWithExercise item in sessions) {
          for (final set in item.session.sets) {
            final double rm = set.oneRepMax;
            if (best == null || isPersonalRecord(rm, best)) best = rm;
          }
        }
        summaries.add(
          ExerciseSummary(
            exercise: exercise,
            bestOneRepMax: best,
            sessionCount: sessions.length,
          ),
        );
      }

      _state = AsyncData<List<ExerciseSummary>>(summaries);
    } catch (error) {
      debugPrint('ExerciseController.load: $error');
      _state = const AsyncError<List<ExerciseSummary>>(kLoadErrorMessage);
    }
    notifyListeners();
  }

  /// Returns null on success, or a field-level message (duplicate name).
  Future<String?> save(Exercise exercise) async {
    try {
      if (exercise.id == null) {
        await _exercises.create(exercise);
      } else {
        await _exercises.update(exercise);
      }
      await load();
      return null;
    } on DuplicateExerciseNameException {
      return 'Nama gerakan sudah ada';
    } catch (error) {
      debugPrint('ExerciseController.save: $error');
      return 'Gagal menyimpan gerakan. Coba lagi.';
    }
  }

  Future<bool> delete(int exerciseId) async {
    try {
      await _exercises.delete(exerciseId);
      await load();
      return true;
    } catch (error) {
      debugPrint('ExerciseController.delete: $error');
      return false;
    }
  }

  Future<int> seedExamples() async {
    try {
      final int inserted = await _exercises.seedExamples();
      await load();
      return inserted;
    } catch (error) {
      debugPrint('ExerciseController.seed: $error');
      return 0;
    }
  }

  /// Convenience for pickers: the exercise row, without stats.
  ExerciseSummary? summaryFor(int exerciseId) {
    for (final ExerciseSummary summary in all) {
      if (summary.exercise.id == exerciseId) return summary;
    }
    return null;
  }
}
