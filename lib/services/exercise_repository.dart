import 'package:sqflite/sqflite.dart';

import '../core/constants.dart';
import '../models/date_only.dart';
import '../models/exercise.dart';
import 'database_helper.dart';
import 'repository_exceptions.dart';

/// Data access for movements. No 1RM/PR logic here: only rows.
abstract class ExerciseRepository {
  Future<List<Exercise>> getAll();

  Future<Exercise?> getById(int id);

  Future<Exercise> create(Exercise exercise);

  Future<Exercise> update(Exercise exercise);

  Future<void> delete(int id);

  /// Inserts the six demo movements, skipping names that already exist.
  Future<int> seedExamples();

  /// Number of sessions recorded per exercise id.
  Future<Map<int, int>> sessionCounts();

  /// Total sets recorded per exercise id.
  Future<Map<int, int>> setCounts();
}

class SqliteExerciseRepository implements ExerciseRepository {
  SqliteExerciseRepository({DatabaseHelper? helper})
    : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  @override
  Future<List<Exercise>> getAll() async {
    final Database db = await _helper.database;
    final List<Map<String, Object?>> rows = await db.query(
      'exercises',
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(Exercise.fromMap).toList(growable: false);
  }

  @override
  Future<Exercise?> getById(int id) async {
    final Database db = await _helper.database;
    final List<Map<String, Object?>> rows = await db.query(
      'exercises',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Exercise.fromMap(rows.first);
  }

  @override
  Future<Exercise> create(Exercise exercise) async {
    final Database db = await _helper.database;
    try {
      final int id = await db.insert('exercises', <String, Object?>{
        'name': exercise.name.trim(),
        'muscle_group': exercise.muscleGroup,
        'created_at': formatTimestamp(exercise.createdAt),
      });
      return exercise.copyWith(id: id, name: exercise.name.trim());
    } on DatabaseException catch (error) {
      throw _mapDuplicate(error, exercise.name) ?? error;
    }
  }

  @override
  Future<Exercise> update(Exercise exercise) async {
    final int? id = exercise.id;
    if (id == null) {
      throw const RepositoryException('Gerakan belum tersimpan.');
    }
    final Database db = await _helper.database;
    try {
      await db.update(
        'exercises',
        <String, Object?>{
          'name': exercise.name.trim(),
          'muscle_group': exercise.muscleGroup,
        },
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
      return exercise.copyWith(name: exercise.name.trim());
    } on DatabaseException catch (error) {
      throw _mapDuplicate(error, exercise.name) ?? error;
    }
  }

  @override
  Future<void> delete(int id) async {
    final Database db = await _helper.database;
    await db.delete('exercises', where: 'id = ?', whereArgs: <Object?>[id]);
  }

  @override
  Future<int> seedExamples() async {
    final Database db = await _helper.database;
    int inserted = 0;
    await db.transaction((txn) async {
      for (final ({String name, String muscleGroup}) example
          in kExampleExercises) {
        final int id = await txn.insert(
          'exercises',
          <String, Object?>{
            'name': example.name,
            'muscle_group': example.muscleGroup,
            'created_at': formatTimestamp(DateTime.now()),
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
        if (id != 0) inserted++;
      }
    });
    return inserted;
  }

  @override
  Future<Map<int, int>> sessionCounts() async {
    final Database db = await _helper.database;
    final List<Map<String, Object?>> rows = await db.rawQuery(
      'SELECT exercise_id, COUNT(*) AS total FROM sessions GROUP BY exercise_id',
    );
    return <int, int>{
      for (final Map<String, Object?> row in rows)
        row['exercise_id'] as int: row['total'] as int,
    };
  }

  @override
  Future<Map<int, int>> setCounts() async {
    final Database db = await _helper.database;
    final List<Map<String, Object?>> rows = await db.rawQuery('''
      SELECT s.exercise_id AS exercise_id, COUNT(st.id) AS total
      FROM sessions s
      JOIN sets st ON st.session_id = s.id
      GROUP BY s.exercise_id
    ''');
    return <int, int>{
      for (final Map<String, Object?> row in rows)
        row['exercise_id'] as int: row['total'] as int,
    };
  }

  DuplicateExerciseNameException? _mapDuplicate(
    DatabaseException error,
    String name,
  ) {
    final String message = error.toString().toLowerCase();
    if (message.contains('unique') && message.contains('exercises.name')) {
      return DuplicateExerciseNameException(name);
    }
    return null;
  }
}
