import 'package:flutter/foundation.dart';

import '../data/session_repository.dart';
import '../data/subject_repository.dart';
import '../models/focus_session.dart';
import '../models/subject.dart';

/// Holds the History list (A4). The History screen shows [sessions] and
/// calls the methods below; it never touches the database itself.
///
/// Deleting has two steps so Undo is easy (FR-HIST-04):
///   1. [removeLocally] hides the row at once.
///   2. After the Undo snackbar closes, either [undoRemove] puts it back,
///      or [deleteForever] removes it from the database.
/// Nothing is deleted until step 2, so Undo also keeps the interruptions.
class HistoryProvider extends ChangeNotifier {
  /// Tests pass fake repositories; the app uses the real ones.
  HistoryProvider({SessionRepository? sessions, SubjectRepository? subjects})
    : _sessionRepo = sessions ?? SessionRepository(),
      _subjectRepo = subjects ?? SubjectRepository();

  final SessionRepository _sessionRepo;
  final SubjectRepository _subjectRepo;

  List<FocusSession> _sessions = [];
  Map<int, Subject> _subjects = {};
  bool _loading = false;
  bool _loadedOnce = false;
  String? _error;

  /// Ids swiped away whose Undo snackbar is still showing. A reload must
  /// not bring them back.
  final Set<int> _pendingDelete = {};

  /// Finished sessions, newest first.
  List<FocusSession> get sessions => _sessions;

  /// True only for the very first load (later reloads keep the old list
  /// on screen, so it doesn't flash).
  bool get isLoading => _loading && !_loadedOnce;

  String? get error => _error;

  /// The subject of a session, or null if it was deleted meanwhile.
  Subject? subjectOf(FocusSession session) => _subjects[session.subjectId];

  /// Reads the user's sessions and subjects from the database.
  Future<void> load(String userId) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final sessions = await _sessionRepo.getFinished(userId);
      final subjects = await _subjectRepo.getAll(userId);
      _sessions = sessions
          .where((s) => !_pendingDelete.contains(s.id))
          .toList();
      _subjects = {for (final s in subjects) s.id!: s};
      _loadedOnce = true;
    } catch (e) {
      _error = 'Could not load your sessions.';
      debugPrint('HistoryProvider.load failed: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Hides a swiped row and returns where it was, for [undoRemove].
  int removeLocally(FocusSession session) {
    final index = _sessions.indexWhere((s) => s.id == session.id);
    if (index == -1) return -1;
    _sessions.removeAt(index);
    _pendingDelete.add(session.id!);
    notifyListeners();
    return index;
  }

  /// Undo: puts the session back where it was.
  void undoRemove(FocusSession session, int index) {
    _pendingDelete.remove(session.id);
    final safeIndex = index.clamp(0, _sessions.length);
    _sessions.insert(safeIndex, session);
    notifyListeners();
  }

  /// No Undo: deletes the session (and its interruptions) from the database.
  Future<void> deleteForever(FocusSession session) async {
    try {
      await _sessionRepo.delete(session.id!);
    } catch (e) {
      debugPrint('HistoryProvider.deleteForever failed: $e');
    } finally {
      _pendingDelete.remove(session.id);
    }
  }
}
