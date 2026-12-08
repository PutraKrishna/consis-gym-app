import 'dart:io';

import 'package:consis/models/date_only.dart';
import 'package:consis/services/database_helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' show Sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory tempDir;
  late DatabaseHelper helper;
  late Database db;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('consis_db_test');
    helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      path: p.join(tempDir.path, 'consis.db'),
    );
    db = await helper.database;
  });

  tearDown(() async {
    await helper.close();
    await tempDir.delete(recursive: true);
  });

  Future<int> insertSampleGraph() async {
    final int exerciseId = await db.insert('exercises', <String, Object?>{
      'name': 'Bench Press',
      'muscle_group': 'Dada',
      'created_at': DateTime(2026, 12, 8).toIso8601String(),
    });
    final int sessionId = await db.insert('sessions', <String, Object?>{
      'exercise_id': exerciseId,
      'date': formatDateOnly(DateTime(2026, 12, 8)),
      'created_at': DateTime(2026, 12, 8, 10).toIso8601String(),
    });
    await db.insert('sets', <String, Object?>{
      'session_id': sessionId,
      'set_index': 1,
      'weight_kg': 100.0,
      'reps': 10,
    });
    return exerciseId;
  }

  group('DatabaseHelper', () {
    test('membuat 3 tabel dan 2 index sesuai skema', () async {
      final List<Map<String, Object?>> tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table'",
      );
      final Set<String> names = tables
          .map((row) => row['name'] as String)
          .toSet();
      expect(names, containsAll(<String>['exercises', 'sessions', 'sets']));

      final List<Map<String, Object?>> indexes = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'index' "
        "AND name NOT LIKE 'sqlite_%'",
      );
      expect(
        indexes.map((row) => row['name']),
        containsAll(<String>[
          'idx_sessions_exercise_date',
          'idx_sets_session',
        ]),
      );
    });

    test('foreign key cascade menghapus sesi dan set', () async {
      final int exerciseId = await insertSampleGraph();
      expect(Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM sessions'),
      ), 1);
      expect(
        Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM sets')),
        1,
      );

      await db.delete(
        'exercises',
        where: 'id = ?',
        whereArgs: <Object?>[exerciseId],
      );

      expect(Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM sessions'),
      ), 0);
      expect(
        Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM sets')),
        0,
      );
    });

    test('nama gerakan unik case-insensitive', () async {
      await insertSampleGraph();
      await expectLater(
        db.insert('exercises', <String, Object?>{
          'name': 'bench press',
          'muscle_group': 'Dada',
          'created_at': DateTime(2026, 12, 8).toIso8601String(),
        }),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('data persist setelah database ditutup dan dibuka ulang', () async {
      await insertSampleGraph();
      final String path = p.join(tempDir.path, 'consis.db');
      await helper.close();

      helper = DatabaseHelper(factory: databaseFactoryFfi, path: path);
      db = await helper.database;
      final int count = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM exercises'),
      )!;
      expect(count, 1);
    });

    test('transaksi menyimpan sesi + set secara atomik', () async {
      final int exerciseId = await db.insert('exercises', <String, Object?>{
        'name': 'Squat',
        'muscle_group': 'Kaki',
        'created_at': DateTime(2026, 12, 8).toIso8601String(),
      });

      await db.transaction((txn) async {
        final int sessionId = await txn.insert('sessions', <String, Object?>{
          'exercise_id': exerciseId,
          'date': '2026-12-08',
          'created_at': DateTime(2026, 12, 8).toIso8601String(),
        });
        for (int i = 1; i <= 2; i++) {
          await txn.insert('sets', <String, Object?>{
            'session_id': sessionId,
            'set_index': i,
            'weight_kg': 120.0,
            'reps': 5,
          });
        }
      });

      expect(
        Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM sets')),
        2,
      );
    });

    test('CHECK menolak beban <= 0 dan repetisi di luar 1..100', () async {
      final int exerciseId = await insertSampleGraph();
      final int sessionId = Sqflite.firstIntValue(
        await db.rawQuery('SELECT id FROM sessions WHERE exercise_id = ?', <Object?>[exerciseId]),
      )!;

      await expectLater(
        db.insert('sets', <String, Object?>{
          'session_id': sessionId,
          'set_index': 2,
          'weight_kg': 0.0,
          'reps': 10,
        }),
        throwsA(isA<DatabaseException>()),
      );
      await expectLater(
        db.insert('sets', <String, Object?>{
          'session_id': sessionId,
          'set_index': 3,
          'weight_kg': 50.0,
          'reps': 101,
        }),
        throwsA(isA<DatabaseException>()),
      );
    });
  });
}
