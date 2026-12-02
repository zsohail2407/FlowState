import 'package:flow_state/data/subject_repository.dart';
import 'package:flow_state/models/subject.dart';

/// An in-memory [SubjectRepository] so widget tests never open SQLite.
class FakeSubjectRepository extends SubjectRepository {
  FakeSubjectRepository({List<Subject> subjects = const []})
      : _subjects = [...subjects];

  final List<Subject> _subjects;
  int _nextId = 100;

  /// subject id -> number of sessions, to test the delete warning.
  final sessionCounts = <int, int>{};

  List<Subject> get stored => List.unmodifiable(_subjects);

  @override
  Future<List<Subject>> getAll(String userId) async =>
      _subjects.where((s) => s.userId == userId).toList();

  @override
  Future<Subject> insert(Subject subject) async {
    final saved = subject.copyWith(
      id: _nextId++,
      name: subject.name.trim(),
      sortOrder: _subjects.length,
    );
    _subjects.add(saved);
    return saved;
  }

  @override
  Future<void> update(Subject subject) async {
    final i = _subjects.indexWhere((s) => s.id == subject.id);
    _subjects[i] = subject;
  }

  @override
  Future<void> reorder(List<Subject> ordered) async {
    _subjects
      ..clear()
      ..addAll(ordered);
  }

  @override
  Future<int> countSessions(int subjectId) async =>
      sessionCounts[subjectId] ?? 0;

  @override
  Future<void> delete(int subjectId) async {
    _subjects.removeWhere((s) => s.id == subjectId);
  }
}
