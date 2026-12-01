import 'package:flow_state/providers/history_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_repositories.dart';

void main() {
  late FakeSessionRepository sessionRepo;
  late HistoryProvider history;

  setUp(() {
    sessionRepo = FakeSessionRepository([
      fakeSession(1, startedAt: DateTime(2026, 11, 28, 9)),
      fakeSession(2, startedAt: DateTime(2026, 11, 30, 9)),
      fakeSession(3, startedAt: DateTime(2026, 11, 29, 9)),
      fakeSession(9, startedAt: DateTime(2026, 11, 30, 9), userId: 'u2'),
    ]);
    history = HistoryProvider(
      sessions: sessionRepo,
      subjects: FakeSubjectRepository([fakeSubject(1, 'DSA')]),
    );
  });

  test('load gets this user\'s sessions, newest first', () async {
    await history.load('u1');
    expect(history.sessions.map((s) => s.id), [2, 3, 1]);
    expect(history.subjectOf(history.sessions.first)?.name, 'DSA');
    expect(history.isLoading, isFalse);
  });

  test('removeLocally hides a row; undoRemove puts it back in place',
      () async {
    await history.load('u1');
    final middle = history.sessions[1];

    final index = history.removeLocally(middle);
    expect(index, 1);
    expect(history.sessions.map((s) => s.id), [2, 1]);

    history.undoRemove(middle, index);
    expect(history.sessions.map((s) => s.id), [2, 3, 1]);
    expect(sessionRepo.deletedIds, isEmpty); // Undo never touched the db
  });

  test('deleteForever deletes from the database', () async {
    await history.load('u1');
    final first = history.sessions.first;

    history.removeLocally(first);
    await history.deleteForever(first);

    expect(sessionRepo.deletedIds, [2]);
    await history.load('u1');
    expect(history.sessions.map((s) => s.id), [3, 1]);
  });

  test('a reload while Undo is showing does not bring the row back',
      () async {
    await history.load('u1');
    history.removeLocally(history.sessions.first);

    await history.load('u1');
    expect(history.sessions.map((s) => s.id), [3, 1]);
  });

  test('a failed load sets an error message', () async {
    sessionRepo.fail = true;
    await history.load('u1');
    expect(history.error, isNotNull);
    expect(history.sessions, isEmpty);
  });
}
