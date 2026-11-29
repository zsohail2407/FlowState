import '../models/focus_session.dart';
import '../models/interruption.dart';
import 'database_helper.dart';

/// All database work for sessions and their interruptions. Screens and
/// providers call these methods instead of writing SQL (SRS 12.2).
///
/// "Finished" sessions are the ones that are no longer active
/// (completed or ended early). History, Stats and Insights only use those.
///
/// Example:
///   final repo = SessionRepository();
///   final saved = await repo.insert(session); // saved.id is now set
class SessionRepository {
  /// Uses the app's database unless a test passes an in-memory one.
  SessionRepository({DatabaseHelper? dbHelper})
    : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _dbHelper;

  static const String _sessions = DatabaseHelper.sessionsTable;
  static const String _interruptions = DatabaseHelper.interruptionsTable;
  static final String _active = SessionStatus.active.dbValue;

  // ---------------- Sessions ----------------

  /// Saves a new session and returns it with its id.
  /// Call this when the session starts (FR-ACT-09).
  Future<FocusSession> insert(FocusSession session) async {
    final db = await _dbHelper.database;
    final id = await db.insert(_sessions, session.toMap());
    return session.copyWith(id: id);
  }

  /// Saves the latest numbers of a session that is already in the database
  /// (progress while running, or the final result when it ends).
  Future<void> update(FocusSession session) async {
    if (session.id == null) {
      throw ArgumentError('This session has no id yet. Use insert() first.');
    }
    final db = await _dbHelper.database;
    await db.update(
      _sessions,
      session.toMap(),
      where: 'id = ?',
      whereArgs: [session.id],
    );
  }

  /// Changes only the note (Summary "Done", History swipe right).
  Future<void> updateNote(int sessionId, String? note) async {
    final db = await _dbHelper.database;
    await db.update(
      _sessions,
      {'note': note},
      where: 'id = ?',
      whereArgs: [sessionId],
    );
  }

  /// Deletes a session. Its interruptions are deleted automatically
  /// (ON DELETE CASCADE).
  Future<void> delete(int sessionId) async {
    final db = await _dbHelper.database;
    await db.delete(_sessions, where: 'id = ?', whereArgs: [sessionId]);
  }

  /// One session, or null if it doesn't exist.
  Future<FocusSession?> getById(int sessionId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      _sessions,
      where: 'id = ?',
      whereArgs: [sessionId],
      limit: 1,
    );
    return rows.isEmpty ? null : FocusSession.fromMap(rows.first);
  }

  /// All finished sessions of the user, newest first. Pass [subjectId] to
  /// get only one subject's sessions (History filter, FR-HIST-02).
  Future<List<FocusSession>> getFinished(
    String userId, {
    int? subjectId,
  }) async {
    final db = await _dbHelper.database;
    var where = 'user_id = ? AND status != ?';
    final args = <Object>[userId, _active];
    if (subjectId != null) {
      where += ' AND subject_id = ?';
      args.add(subjectId);
    }
    final rows = await db.query(
      _sessions,
      where: where,
      whereArgs: args,
      orderBy: 'started_at DESC',
    );
    return rows.map(FocusSession.fromMap).toList();
  }

  /// Finished sessions that started from [from] (included) up to [to]
  /// (not included), oldest first. Used by Stats and Home.
  ///
  /// Example, this week from Monday:
  ///   getByRange(userId, monday, monday.add(const Duration(days: 7)))
  Future<List<FocusSession>> getByRange(
    String userId,
    DateTime from,
    DateTime to,
  ) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      _sessions,
      where:
          'user_id = ? AND status != ? AND started_at >= ? AND started_at < ?',
      whereArgs: [
        userId,
        _active,
        from.millisecondsSinceEpoch,
        to.millisecondsSinceEpoch,
      ],
      orderBy: 'started_at',
    );
    return rows.map(FocusSession.fromMap).toList();
  }

  /// The session that was still running when the app was killed, or null.
  /// Home uses it to offer Resume / Finish now (FR-HOME-06).
  Future<FocusSession?> getUnfinished(String userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      _sessions,
      where: 'user_id = ? AND status = ?',
      whereArgs: [userId, _active],
      orderBy: 'started_at DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : FocusSession.fromMap(rows.first);
  }

  // ---------------- Interruptions ----------------

  /// Saves a new interruption and returns it with its id.
  /// The session must already be saved (it needs the session's id).
  Future<Interruption> insertInterruption(Interruption interruption) async {
    final db = await _dbHelper.database;
    final id = await db.insert(_interruptions, interruption.toMap());
    return interruption.copyWith(id: id);
  }

  /// Saves the return time and duration once the user comes back.
  Future<void> updateInterruption(Interruption interruption) async {
    if (interruption.id == null) {
      throw ArgumentError(
        'This interruption has no id yet. Use insertInterruption() first.',
      );
    }
    final db = await _dbHelper.database;
    await db.update(
      _interruptions,
      interruption.toMap(),
      where: 'id = ?',
      whereArgs: [interruption.id],
    );
  }

  /// The interruptions of one session, in the order they happened
  /// (Session Detail, FR-HIST-03).
  Future<List<Interruption>> getInterruptions(int sessionId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      _interruptions,
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'left_at',
    );
    return rows.map(Interruption.fromMap).toList();
  }

  /// Every interruption from the user's finished sessions. Insights needs
  /// these for the focus drop-off rule (IN-02).
  Future<List<Interruption>> getAllInterruptions(String userId) async {
    final db = await _dbHelper.database;
    final rows = await db.rawQuery(
      'SELECT i.* FROM $_interruptions i '
      'JOIN $_sessions s ON s.id = i.session_id '
      'WHERE s.user_id = ? AND s.status != ? '
      'ORDER BY i.left_at',
      [userId, _active],
    );
    return rows.map(Interruption.fromMap).toList();
  }
}
