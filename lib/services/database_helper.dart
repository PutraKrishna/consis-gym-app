import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Opens and owns the single Consis database (schema v1).
///
/// Repositories share one instance; the [factory] and [path] seams exist so
/// tests can run against `sqflite_common_ffi` without touching a device.
class DatabaseHelper {
  DatabaseHelper({DatabaseFactory? factory, String? path})
    : _factoryOverride = factory,
      _pathOverride = path;

  static const String databaseName = 'consis.db';
  static const int schemaVersion = 1;

  static final DatabaseHelper instance = DatabaseHelper();

  final DatabaseFactory? _factoryOverride;
  final String? _pathOverride;

  Database? _database;
  Future<Database>? _opening;

  DatabaseFactory get _factory => _factoryOverride ?? databaseFactory;

  /// The open database, opening it once and caching the future.
  Future<Database> get database {
    final Database? open = _database;
    if (open != null) return Future<Database>.value(open);
    return _opening ??= _open();
  }

  Future<Database> _open() async {
    final String path =
        _pathOverride ??
        p.join(await _factory.getDatabasesPath(), databaseName);
    final Database db = await _factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onConfigure: onConfigure,
        onCreate: onCreate,
      ),
    );
    _database = db;
    _opening = null;
    return db;
  }

  Future<void> close() async {
    final Database? open = _database;
    _database = null;
    _opening = null;
    if (open != null) await open.close();
  }

  /// Foreign keys are OFF by default in SQLite; enable per connection.
  static Future<void> onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  static Future<void> onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE exercises (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        name         TEXT NOT NULL COLLATE NOCASE UNIQUE,
        muscle_group TEXT NOT NULL,
        created_at   TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE sessions (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        exercise_id INTEGER NOT NULL REFERENCES exercises(id) ON DELETE CASCADE,
        date        TEXT NOT NULL,
        note        TEXT,
        created_at  TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE sets (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id INTEGER NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
        set_index  INTEGER NOT NULL,
        weight_kg  REAL NOT NULL CHECK (weight_kg > 0),
        reps       INTEGER NOT NULL CHECK (reps BETWEEN 1 AND 100)
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_sessions_exercise_date ON sessions(exercise_id, date)',
    );
    await db.execute('CREATE INDEX idx_sets_session ON sets(session_id)');
  }
}
