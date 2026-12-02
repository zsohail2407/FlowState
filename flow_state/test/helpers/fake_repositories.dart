import 'package:flow_state/data/session_repository.dart';
import 'package:flow_state/data/subject_repository.dart';
import 'package:flow_state/models/focus_session.dart';
import 'package:flow_state/models/subject.dart';

/// In-memory stand-ins for the repositories, so widget tests never open a
/// real database. Only the methods History uses are faked.
class FakeSessionRepository extends SessionRepository {
  FakeSessionRepository([List<FocusSession>? sessions])
    : sessions = sessions ?? [];

  final List<FocusSession> sessions;
  final deletedIds = <int>[];

  /// If true, getFinished throws (to test the error state).
  bool fail = false;

  @override
  Future<List<FocusSession>> getFinished(String userId, {int? subjectId}) {
    if (fail) return Future.error(Exception('db broken'));
    final list = sessions.where((s) => s.userId == userId).toList()
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return Future.value(list);
  }

  @override
  Future<List<FocusSession>> getByRange(
    String userId,
    DateTime from,
    DateTime to,
  ) async {
    final list = sessions
        .where((s) =>
            s.userId == userId &&
            !s.startedAt.isBefore(from) &&
            s.startedAt.isBefore(to))
        .toList()
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    return list;
  }

  @override
  Future<void> delete(int sessionId) async {
    deletedIds.add(sessionId);
    sessions.removeWhere((s) => s.id == sessionId);
  }
}

class FakeSubjectRepository extends SubjectRepository {
  FakeSubjectRepository([List<Subject>? subjects])
    : subjects = subjects ?? [];

  final List<Subject> subjects;

  @override
  Future<List<Subject>> getAll(String userId) async =>
      subjects.where((s) => s.userId == userId).toList();
}

final _created = DateTime(2026, 11, 1);

Subject fakeSubject(int id, String name) => Subject(
  id: id,
  userId: 'u1',
  name: name,
  color: 0xFF4FD1C5,
  createdAt: _created,
);

FocusSession fakeSession(
  int id, {
  required DateTime startedAt,
  int subjectId = 1,
  int score = 80,
  String userId = 'u1',
  int activeSeconds = 2700,
  int distractionSeconds = 0,
  int longestStreakSeconds = 0,
}) => FocusSession(
  id: id,
  userId: userId,
  subjectId: subjectId,
  plannedSeconds: 2700,
  startedAt: startedAt,
  endedAt: startedAt.add(Duration(seconds: activeSeconds)),
  activeSeconds: activeSeconds,
  distractionSeconds: distractionSeconds,
  longestStreakSeconds: longestStreakSeconds,
  focusScore: score,
  status: SessionStatus.completed,
);
