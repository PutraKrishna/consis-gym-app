import 'package:sqflite/sqflite.dart';

import '../models/date_only.dart';
import '../models/set_entry.dart';
import '../models/workout_session.dart';
import 'database_helper.dart';
import 'repository_exceptions.dart';

/// A session plus a snapshot of the movements it belongs to, used by Beranda
/// and by the history screen without extra queries per row.
class SessionWithExercise {
  const SessionWithExercise({
    required this.session,
    required this.exerciseName,
    required this.muscleGroup,
  });

  final WorkoutSession session;
  final String exerciseName;
  final String muscleGroup;
}

/// Data access for sessions and their sets.
abstract class SessionRepository {
  /// All sessions, newest first, each with its sets.
  Future<List<SessionWithExercise>> getAll();

  /// Sessions of one exercise ordered oldest → newest (chart order).
  Future<List<WorkoutSession>> getForExercise(int exerciseId);

  Future<WorkoutSession?> getById(int sessionId);

  /// Saves in one transaction. Insert when [session.id] is null, otherwise
  /// replace the session row and all of its sets.
  Future<WorkoutSession> save(WorkoutSession session);

  Future<void> delete(int sessionId);

  Future<WorkoutSession?> latestForExercise(int exerciseId);
}

class SqliteSessionRepository implements SessionRepository {
  SqliteSessionRepository({DatabaseHelper? helper})
    : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  @override
  Future<List<SessionWithExercise>> getAll() async {
    final Database db = await _helper.database;
    final List<Map<String, Object?>> rows = await db.rawQuery('''
      SELECT s.id AS id, s.exercise_id AS exercise_id, s.date AS date,
             s.note AS note, s.created_at AS created_at,
             e.name AS exercise_name, e.muscle_group AS muscle_group
      FROM sessions s
      JOIN exercises e ON e.id = s.exercise_id
      ORDER BY s.date DESC, s.created_at DESC
    ''');
    final Map<int, List<SetEntry>> setsBySession = await _setsBySession();
    return rows.map((row) {
      final WorkoutSession session = WorkoutSession.fromMap(
        row,
        sets: setsBySession[row['id'] as int] ?? const <SetEntry>[],
      );
      return SessionWithExercise(
        session: session,
        exerciseName: row['exercise_name'] as String? ?? '',
        muscleGroup: row['muscle_group'] as String? ?? '',
      );
    }).toList(growable: false);
  }

  @override
  Future<List<WorkoutSession>> getForExercise(int exerciseId) async {
    final Database db = await _helper.database;
    final List<Map<String, Object?>> rows = await db.query(
      'sessions',
      where: 'exercise_id = ?',
      whereArgs: <Object?>[exerciseId],
      orderBy: 'date ASC, created_at ASC',
    );
    if (rows.isEmpty) return const <WorkoutSession>[];
    final Map<int, List<SetEntry>> setsBySession = await _setsBySession(
      sessionIds: rows.map((row) => row['id'] as int).toList(growable: false),
    );
    return rows
        .map(
          (row) => WorkoutSession.fromMap(
            row,
            sets: setsBySession[row['id'] as int] ?? const <SetEntry>[],
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<WorkoutSession?> getById(int sessionId) async {
    final Database db = await _helper.database;
    final List<Map<String, Object?>> rows = await db.query(
      'sessions',
      where: 'id = ?',
      whereArgs: <Object?>[sessionId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final List<SetEntry> sets = await _readSets(db, sessionId);
    return WorkoutSession.fromMap(rows.first, sets: sets);
  }

  @override
  Future<WorkoutSession> save(WorkoutSession session) async {
    if (session.sets.isEmpty) {
      throw const RepositoryException('Tambahkan minimal 1 set.');
    }
    final Database db = await _helper.database;
    return db.transaction((Transaction txn) async {
      final Map<String, Object?> values = <String, Object?>{
        'exercise_id': session.exerciseId,
        'date': formatDateOnly(session.date),
        'note': session.note,
        'created_at': formatTimestamp(session.createdAt),
      };

      int sessionId;
      if (session.id == null) {
        sessionId = await txn.insert('sessions', values);
      } else {
        sessionId = session.id!;
        await txn.update(
          'sessions',
          values,
          where: 'id = ?',
          whereArgs: <Object?>[sessionId],
        );
        await txn.delete(
          'sets',
          where: 'session_id = ?',
          whereArgs: <Object?>[sessionId],
        );
      }

      final List<SetEntry> savedSets = <SetEntry>[];
      for (int i = 0; i < session.sets.length; i++) {
        final SetEntry set = session.sets[i];
        final int setId = await txn.insert('sets', <String, Object?>{
          'session_id': sessionId,
          'set_index': i + 1,
          'weight_kg': set.weightKg,
          'reps': set.reps,
        });
        savedSets.add(set.copyWith(id: setId, sessionId: sessionId, setIndex: i + 1));
      }

      return session.copyWith(id: sessionId, sets: savedSets);
    });
  }

  @override
  Future<void> delete(int sessionId) async {
    final Database db = await _helper.database;
    await db.delete('sessions', where: 'id = ?', whereArgs: <Object?>[sessionId]);
  }

  @override
  Future<WorkoutSession?> latestForExercise(int exerciseId) async {
    final Database db = await _helper.database;
    final List<Map<String, Object?>> rows = await db.query(
      'sessions',
      where: 'exercise_id = ?',
      whereArgs: <Object?>[exerciseId],
      orderBy: 'date DESC, created_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final int id = rows.first['id'] as int;
    return WorkoutSession.fromMap(rows.first, sets: await _readSets(db, id));
  }

  Future<Map<int, List<SetEntry>>> _setsBySession({
    List<int>? sessionIds,
  }) async {
    final Database db = await _helper.database;
    final String where;
    final List<Object?> args;
    if (sessionIds == null || sessionIds.isEmpty) {
      where = '';
      args = const <Object?>[];
    } else {
      where = 'WHERE session_id IN (${List<String>.filled(sessionIds.length, '?').join(',')})';
      args = sessionIds;
    }
    final List<Map<String, Object?>> rows = await db.rawQuery(
      'SELECT * FROM sets $where ORDER BY session_id ASC, set_index ASC',
      args,
    );
    final Map<int, List<SetEntry>> grouped = <int, List<SetEntry>>{};
    for (final Map<String, Object?> row in rows) {
      final SetEntry set = SetEntry.fromMap(row);
      final int key = set.sessionId ?? 0;
      grouped.putIfAbsent(key, () => <SetEntry>[]).add(set);
    }
    return grouped;
  }

  Future<List<SetEntry>> _readSets(Database db, int sessionId) async {
    final List<Map<String, Object?>> rows = await db.query(
      'sets',
      where: 'session_id = ?',
      whereArgs: <Object?>[sessionId],
      orderBy: 'set_index ASC',
    );
    return rows.map(SetEntry.fromMap).toList(growable: false);
  }
}
