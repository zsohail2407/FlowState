import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../core/constants.dart';

/// Opens the local SQLite database and creates the tables (SRS 10.3).
///
/// There is only one database connection for the whole app, so this class
/// is a singleton: always use `DatabaseHelper.instance`.
///
/// Only the repositories (SessionRepository, SubjectRepository) should use
/// this class. Screens never write SQL (SRS 12.2).
///
/// Example:
///   final db = await DatabaseHelper.instance.database;
///   await db.insert('subjects', subject.toMap());
class DatabaseHelper {
  DatabaseHelper._(this._path);

  /// The app's database, saved on the phone.
  static final DatabaseHelper instance = DatabaseHelper._(null);

  /// A new, empty database that lives only in memory. For unit tests only:
  /// it disappears when closed.
  factory DatabaseHelper.inMemory() => DatabaseHelper._(inMemoryDatabasePath);

  // Table names, so repositories don't type the strings by hand.
  static const String subjectsTable = 'subjects';
  static const String sessionsTable = 'sessions';
  static const String interruptionsTable = 'interruptions';

  /// Where the database is. null means the normal file on the phone.
  final String? _path;

  Database? _database;

  /// The open database. Opens it the first time it is asked for.
  Future<Database> get database async {
    _database ??= await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final path = _path ?? join(await getDatabasesPath(), AppConstants.dbName);
    return openDatabase(
      path,
      version: AppConstants.dbVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Runs every time the database opens. SQLite ignores foreign keys unless
  /// we turn them on, and ON DELETE CASCADE needs them.
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  /// Runs only once: the first time the app is installed.
  Future<void> _onCreate(Database db, int version) async {
    // COLLATE NOCASE: "DSA" and "dsa" count as the same name, so the
    // UNIQUE rule below stops near-duplicate subjects.
    await db.execute('''
      CREATE TABLE $subjectsTable (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id     TEXT    NOT NULL,
        name        TEXT    NOT NULL COLLATE NOCASE,
        color       INTEGER NOT NULL,
        sort_order  INTEGER NOT NULL DEFAULT 0,
        created_at  INTEGER NOT NULL,
        UNIQUE (user_id, name)
      )
    ''');

    await db.execute('''
      CREATE TABLE $sessionsTable (
        id                     INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id                TEXT    NOT NULL,
        subject_id             INTEGER NOT NULL REFERENCES $subjectsTable(id),
        goal                   TEXT,
        planned_seconds        INTEGER NOT NULL,
        started_at             INTEGER NOT NULL,
        ended_at               INTEGER,
        paused_seconds         INTEGER NOT NULL DEFAULT 0,
        active_seconds         INTEGER NOT NULL DEFAULT 0,
        distraction_seconds    INTEGER NOT NULL DEFAULT 0,
        interruption_count     INTEGER NOT NULL DEFAULT 0,
        longest_streak_seconds INTEGER NOT NULL DEFAULT 0,
        focus_score            INTEGER,
        status                 TEXT    NOT NULL,
        note                   TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE $interruptionsTable (
        id                INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id        INTEGER NOT NULL
                          REFERENCES $sessionsTable(id) ON DELETE CASCADE,
        left_at           INTEGER NOT NULL,
        returned_at       INTEGER,
        duration_seconds  INTEGER NOT NULL DEFAULT 0,
        app_name          TEXT
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_sessions_user_time '
      'ON $sessionsTable(user_id, started_at)',
    );
    await db.execute(
      'CREATE INDEX idx_interruptions_session '
      'ON $interruptionsTable(session_id)',
    );
  }

  /// Runs when AppConstants.dbVersion goes up (SRS 10.6).
  /// How to change a table later:
  ///   1. Bump dbVersion in constants.dart (1 -> 2).
  ///   2. Add a step here, e.g.
  ///        if (oldVersion < 2) {
  ///          await db.execute('ALTER TABLE sessions ADD COLUMN mood TEXT');
  ///        }
  ///   3. Add the same column to the CREATE TABLE in _onCreate, for new installs.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Nothing yet: we are on version 1.
  }

  /// Closes the database. Mainly for tests; the app keeps it open.
  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
