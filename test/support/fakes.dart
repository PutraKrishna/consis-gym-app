import 'dart:async';

import 'package:consis/models/exercise.dart';
import 'package:consis/models/user_profile.dart';
import 'package:consis/models/workout_session.dart';
import 'package:consis/services/exercise_repository.dart';
import 'package:consis/services/profile_store.dart';
import 'package:consis/services/session_repository.dart';
import 'package:consis/services/theme_store.dart';
import 'package:consis/services/timer_alert.dart';
import 'package:material_ui/material_ui.dart';

/// Test double for ExerciseRepository. Set [error] to make reads fail and
/// [gate] to keep a call pending (loading-state tests).
class FakeExerciseRepository implements ExerciseRepository {
  FakeExerciseRepository({
    List<Exercise>? exercises,
    this.error,
    this.gate,
  }) : exercises = exercises ?? <Exercise>[];

  final List<Exercise> exercises;
  final Object? error;
  final Completer<void>? gate;

  @override
  Future<List<Exercise>> getAll() async {
    if (gate != null) await gate!.future;
    if (error != null) throw error!;
    return List<Exercise>.of(exercises);
  }

  @override
  Future<Exercise?> getById(int id) async =>
      exercises.where((exercise) => exercise.id == id).firstOrNull;

  @override
  Future<Exercise> create(Exercise exercise) async => exercise;

  @override
  Future<Exercise> update(Exercise exercise) async => exercise;

  @override
  Future<void> delete(int id) async {}

  @override
  Future<int> seedExamples() async => 0;

  @override
  Future<Map<int, int>> sessionCounts() async => <int, int>{};

  @override
  Future<Map<int, int>> setCounts() async => <int, int>{};
}

/// Test double for SessionRepository.
class FakeSessionRepository implements SessionRepository {
  FakeSessionRepository({
    List<SessionWithExercise>? sessions,
    this.error,
    this.gate,
  }) : sessions = sessions ?? <SessionWithExercise>[];

  final List<SessionWithExercise> sessions;
  final Object? error;
  final Completer<void>? gate;

  @override
  Future<List<SessionWithExercise>> getAll() async {
    if (gate != null) await gate!.future;
    if (error != null) throw error!;
    return List<SessionWithExercise>.of(sessions);
  }

  @override
  Future<List<WorkoutSession>> getForExercise(int exerciseId) async {
    if (gate != null) await gate!.future;
    if (error != null) throw error!;
    return sessions
        .where((item) => item.session.exerciseId == exerciseId)
        .map((item) => item.session)
        .toList(growable: false);
  }

  @override
  Future<WorkoutSession?> getById(int sessionId) async => null;

  @override
  Future<WorkoutSession> save(WorkoutSession session) async => session;

  @override
  Future<void> delete(int sessionId) async {}

  @override
  Future<WorkoutSession?> latestForExercise(int exerciseId) async => null;
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

/// Counts alert invocations without touching audio or haptics.
class FakeTimerAlert implements TimerAlert {
  int plays = 0;
  bool disposed = false;

  @override
  Future<void> play() async => plays++;

  @override
  Future<void> dispose() async => disposed = true;
}

class MemoryProfileStore implements ProfileStore {
  MemoryProfileStore([this.saved]);

  UserProfile? saved;

  @override
  Future<UserProfile?> load() async => saved;

  @override
  Future<void> save(UserProfile profile) async {
    saved = profile;
  }
}

class MemoryThemeStore implements ThemeStore {
  MemoryThemeStore([this.saved]);

  ThemeMode? saved;

  @override
  Future<ThemeMode?> load() async => saved;

  @override
  Future<void> save(ThemeMode mode) async {
    saved = mode;
  }
}
