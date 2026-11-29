import 'package:sqflite/sqflite.dart';

import '../models/subject.dart';
import 'database_helper.dart';

/// All database work for subjects. Screens and providers call these
/// methods instead of writing SQL (SRS 12.2).
///
/// Example:
///   final repo = SubjectRepository();
///   final subjects = await repo.getAll(userId);
class SubjectRepository {
  /// Uses the app's database unless a test passes an in-memory one.
  SubjectRepository({DatabaseHelper? dbHelper})
    : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _dbHelper;

  static const String _table = DatabaseHelper.subjectsTable;

  /// The user's subjects in the order they arranged them.
  Future<List<Subject>> getAll(String userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      _table,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'sort_order, name',
    );
    return rows.map(Subject.fromMap).toList();
  }

  /// Saves a new subject at the end of the list and returns it with its id.
  /// Spaces around the name are removed. Throws a DatabaseException if the
  /// user already has a subject with this name (upper/lower case ignored).
  Future<Subject> insert(Subject subject) async {
    final db = await _dbHelper.database;
    final toSave = subject.copyWith(
      name: subject.name.trim(),
      sortOrder: await _nextSortOrder(db, subject.userId),
    );
    final id = await db.insert(_table, toSave.toMap());
    return toSave.copyWith(id: id);
  }

  /// Returns the user's subject with this name (ignoring upper/lower case),
  /// or creates it. Used by New Session, where the user may type a new
  /// subject (FR-NEW-01).
  Future<Subject> findOrCreate({
    required String userId,
    required String name,
    required int color,
  }) async {
    final db = await _dbHelper.database;
    final cleanName = name.trim();
    // The name column ignores upper/lower case (see DatabaseHelper),
    // so 'dsa' finds 'DSA'.
    final rows = await db.query(
      _table,
      where: 'user_id = ? AND name = ?',
      whereArgs: [userId, cleanName],
      limit: 1,
    );
    if (rows.isNotEmpty) return Subject.fromMap(rows.first);

    return insert(
      Subject(
        userId: userId,
        name: cleanName,
        color: color,
        createdAt: DateTime.now(),
      ),
    );
  }

  /// Saves a changed name or color. Spaces around the name are removed.
  /// Throws a DatabaseException if the new name is already used.
  Future<void> update(Subject subject) async {
    if (subject.id == null) {
      throw ArgumentError('This subject has no id yet. Use insert() first.');
    }
    final db = await _dbHelper.database;
    await db.update(
      _table,
      subject.copyWith(name: subject.name.trim()).toMap(),
      where: 'id = ?',
      whereArgs: [subject.id],
    );
  }

  /// Saves a new order after drag-to-reorder. [ordered] is the full list in
  /// its new order; each subject's sort_order becomes its position.
  Future<void> reorder(List<Subject> ordered) async {
    final db = await _dbHelper.database;
    // A batch sends all updates together, which is faster than one by one.
    final batch = db.batch();
    for (var i = 0; i < ordered.length; i++) {
      batch.update(
        _table,
        {'sort_order': i},
        where: 'id = ?',
        whereArgs: [ordered[i].id],
      );
    }
    await batch.commit(noResult: true);
  }

  /// How many sessions use this subject. Check this before deleting, and
  /// ask the user first if it is more than 0 (FR-SET-04).
  Future<int> countSessions(int subjectId) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM ${DatabaseHelper.sessionsTable} '
      'WHERE subject_id = ?',
      [subjectId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Deletes the subject AND all its sessions (their interruptions are
  /// removed automatically by ON DELETE CASCADE).
  Future<void> delete(int subjectId) async {
    final db = await _dbHelper.database;
    // A transaction means: either everything is deleted, or nothing is.
    await db.transaction((txn) async {
      await txn.delete(
        DatabaseHelper.sessionsTable,
        where: 'subject_id = ?',
        whereArgs: [subjectId],
      );
      await txn.delete(_table, where: 'id = ?', whereArgs: [subjectId]);
    });
  }

  /// The sort_order a new subject gets: one more than the current highest.
  Future<int> _nextSortOrder(Database db, String userId) async {
    final result = await db.rawQuery(
      'SELECT COALESCE(MAX(sort_order) + 1, 0) FROM $_table WHERE user_id = ?',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
