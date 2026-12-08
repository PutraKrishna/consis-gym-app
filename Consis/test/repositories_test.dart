import 'dart:io';

import 'package:consis/models/date_only.dart';
import 'package:consis/models/exercise.dart';
import 'package:consis/models/set_entry.dart';
import 'package:consis/models/workout_session.dart';
import 'package:consis/services/database_helper.dart';
import 'package:consis/services/exercise_repository.dart';
import 'package:consis/services/repository_exceptions.dart';
import 'package:consis/services/session_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory tempDir;
  late DatabaseHelper helper;
  late SqliteExerciseRepository exercises;
  late SqliteSessionRepository sessions;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('consis_repo_test');
    helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      path: p.join(tempDir.path, 'consis.db'),
    );
    exercises = SqliteExerciseRepository(helper: helper);
    sessions = SqliteSessionRepository(helper: helper);
  });

  tearDown(() async {
    await helper.close();
    await tempDir.delete(recursive: true);
  });

  Future<Exercise> createExercise([String name = 'Bench Press']) {
    return exercises.create(
      Exercise(
        name: name,
        muscleGroup: 'Dada',
        createdAt: DateTime(2026, 12, 8),
      ),
    );
  }

  Future<WorkoutSession> createSession(
    Exercise exercise, {
    DateTime? date,
    List<SetEntry>? sets,
  }) {
    return sessions.save(
      WorkoutSession(
        exerciseId: exercise.id!,
        date: date ?? DateTime(2026, 12, 8),
        sets:
            sets ??
            const <SetEntry>[
              SetEntry(setIndex: 1, weightKg: 100, reps: 10),
              SetEntry(setIndex: 2, weightKg: 100, reps: 8),
            ],
        createdAt: DateTime(2026, 12, 8, 10),
      ),
    );
  }

  group('ExerciseRepository', () {
    test('create, update, delete dan getById', () async {
      final Exercise created = await createExercise();
      expect(created.id, isNotNull);

      final Exercise? loaded = await exercises.getById(created.id!);
      expect(loaded, created);

      final Exercise renamed = created.copyWith(name: 'Bench Press Incline');
      await exercises.update(renamed);
      expect((await exercises.getById(created.id!))!.name, 'Bench Press Incline');

      await exercises.delete(created.id!);
      expect(await exercises.getById(created.id!), isNull);
    });

    test('nama duplikat case-insensitive melempar exception typed', () async {
      await createExercise();
      await expectLater(
        createExercise('bench press'),
        throwsA(isA<DuplicateExerciseNameException>()),
      );
    });

    test('seedExamples idempotent dan mengisi 6 gerakan contoh', () async {
      expect(await exercises.seedExamples(), 6);
      expect(await exercises.seedExamples(), 0);
      expect((await exercises.getAll()).length, 6);
    });

    test('sessionCounts dan setCounts menghitung per gerakan', () async {
      final Exercise bench = await createExercise();
      final Exercise squat = await createExercise('Squat');
      await createSession(bench);
      await createSession(squat, date: DateTime(2026, 12, 9));

      expect(await exercises.sessionCounts(), <int, int>{
        bench.id!: 1,
        squat.id!: 1,
      });
      expect(await exercises.setCounts(), <int, int>{
        bench.id!: 2,
        squat.id!: 2,
      });
    });
  });

  group('SessionRepository', () {
    test('save menyimpan sesi + set dengan index 1..n', () async {
      final Exercise exercise = await createExercise();
      final WorkoutSession saved = await createSession(exercise);

      expect(saved.id, isNotNull);
      expect(saved.sets.length, 2);
      expect(saved.sets.map((set) => set.setIndex), <int>[1, 2]);
      expect(saved.sets.every((set) => set.sessionId == saved.id), isTrue);
    });

    test('edit sesi mengganti set lama tanpa duplikasi', () async {
      final Exercise exercise = await createExercise();
      final WorkoutSession saved = await createSession(exercise);

      final WorkoutSession edited = await sessions.save(
        saved.copyWith(
          note: 'PR hari ini',
          sets: const <SetEntry>[
            SetEntry(setIndex: 1, weightKg: 105, reps: 5),
          ],
        ),
      );

      final WorkoutSession? reloaded = await sessions.getById(edited.id!);
      expect(reloaded!.note, 'PR hari ini');
      expect(reloaded.sets.length, 1);
      expect(reloaded.sets.single.weightKg, 105);
    });

    test('getForExercise terurut lama → baru', () async {
      final Exercise exercise = await createExercise();
      await createSession(exercise, date: DateTime(2026, 12, 10));
      await createSession(exercise, date: DateTime(2026, 12, 8));
      await createSession(exercise, date: DateTime(2026, 12, 9));

      final List<WorkoutSession> history = await sessions.getForExercise(
        exercise.id!,
      );
      expect(
        history.map((session) => formatDateOnly(session.date)),
        <String>['2026-12-08', '2026-12-09', '2026-12-10'],
      );
    });

    test('getAll mengembalikan sesi terbaru dulu beserta nama gerakan', () async {
      final Exercise bench = await createExercise();
      final Exercise squat = await createExercise('Squat');
      await createSession(bench, date: DateTime(2026, 12, 8));
      await createSession(squat, date: DateTime(2026, 12, 10));

      final List<SessionWithExercise> all = await sessions.getAll();
      expect(all.length, 2);
      expect(all.first.exerciseName, 'Squat');
      expect(all.first.session.sets.length, 2);
    });

    test('latestForExercise mengembalikan sesi terakhir dengan set', () async {
      final Exercise exercise = await createExercise();
      await createSession(exercise, date: DateTime(2026, 12, 8));
      final WorkoutSession last = await createSession(
        exercise,
        date: DateTime(2026, 12, 9),
      );

      final WorkoutSession? latest = await sessions.latestForExercise(
        exercise.id!,
      );
      expect(latest!.id, last.id);
      expect(latest.sets.length, 2);
    });

    test('hapus sesi menghapus set, hapus gerakan menghapus semua', () async {
      final Exercise exercise = await createExercise();
      final WorkoutSession saved = await createSession(exercise);

      await sessions.delete(saved.id!);
      expect(await sessions.getForExercise(exercise.id!), isEmpty);

      await createSession(exercise);
      await exercises.delete(exercise.id!);
      expect(await sessions.getAll(), isEmpty);
    });

    test('menolak sesi tanpa set', () async {
      final Exercise exercise = await createExercise();
      await expectLater(
        sessions.save(
          WorkoutSession(
            exerciseId: exercise.id!,
            date: DateTime(2026, 12, 8),
            createdAt: DateTime(2026, 12, 8),
          ),
        ),
        throwsA(isA<RepositoryException>()),
      );
    });
  });
}
