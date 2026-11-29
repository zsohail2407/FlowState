import 'package:flow_state/data/database_helper.dart';
import 'package:flow_state/data/session_repository.dart';
import 'package:flow_state/data/subject_repository.dart';
import 'package:flow_state/models/focus_session.dart';
import 'package:flow_state/models/interruption.dart';
import 'package:flow_state/models/subject.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// These tests run on the computer, not a phone, so they use the
// "ffi" version of SQLite and a fresh in-memory database for every test.

final day = DateTime(2026, 11, 24);

Subject newSubject(String name, {String userId = 'u1'}) {
  return Subject(userId: userId, name: name, color: 0xFF4FD1C5, createdAt: day);
}

FocusSession newSession({
  required int subjectId,
  String userId = 'u1',
  int hour = 9,
  DateTime? date,
  SessionStatus status = SessionStatus.completed,
}) {
  return FocusSession(
    userId: userId,
    subjectId: subjectId,
    plannedSeconds: 2700,
    startedAt: (date ?? day).add(Duration(hours: hour)),
    focusScore: status == SessionStatus.active ? null : 80,
    status: status,
  );
}

void main() {
  late DatabaseHelper dbHelper;
  late SubjectRepository subjects;
  late SessionRepository sessions;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    dbHelper = DatabaseHelper.inMemory();
    subjects = SubjectRepository(dbHelper: dbHelper);
    sessions = SessionRepository(dbHelper: dbHelper);
  });

  tearDown(() => dbHelper.close());

  group('SubjectRepository', () {
    test('insert gives an id and adds new subjects at the end', () async {
      final a = await subjects.insert(newSubject('Database Systems'));
      final b = await subjects.insert(newSubject('DSA'));
      expect(a.id, isNotNull);
      expect(a.sortOrder, 0);
      expect(b.sortOrder, 1);
    });

    test('getAll returns only this user\'s subjects, in order', () async {
      await subjects.insert(newSubject('DSA'));
      await subjects.insert(newSubject('Calculus'));
      await subjects.insert(newSubject('Other user', userId: 'u2'));

      final list = await subjects.getAll('u1');
      expect(list.map((s) => s.name), ['DSA', 'Calculus']);
    });

    test('the same name twice for one user is rejected', () async {
      await subjects.insert(newSubject('DSA'));
      expect(
        () => subjects.insert(newSubject('DSA')),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('names differing only in case or spaces are duplicates', () async {
      await subjects.insert(newSubject('DSA'));
      expect(
        () => subjects.insert(newSubject('  dsa ')),
        throwsA(isA<DatabaseException>()),
      );
      // A different user may still use the same name.
      await subjects.insert(newSubject('dsa', userId: 'u2'));
    });

    test('insert and update remove spaces around the name', () async {
      final s = await subjects.insert(newSubject('  Calculus '));
      expect(s.name, 'Calculus');

      await subjects.update(s.copyWith(name: ' Linear Algebra  '));
      expect((await subjects.getAll('u1')).single.name, 'Linear Algebra');
    });

    test('renaming to an existing name is rejected', () async {
      await subjects.insert(newSubject('DSA'));
      final other = await subjects.insert(newSubject('Calculus'));
      expect(
        () => subjects.update(other.copyWith(name: 'dsa')),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('findOrCreate reuses a subject, ignoring case and spaces', () async {
      final first = await subjects.findOrCreate(
        userId: 'u1',
        name: 'Database Systems',
        color: 1,
      );
      final again = await subjects.findOrCreate(
        userId: 'u1',
        name: '  database systems ',
        color: 2,
      );
      expect(again.id, first.id);
      expect(await subjects.getAll('u1'), hasLength(1));

      final other = await subjects.findOrCreate(
        userId: 'u1',
        name: 'DSA',
        color: 3,
      );
      expect(other.id, isNot(first.id));
    });

    test('update renames a subject', () async {
      final s = await subjects.insert(newSubject('DB'));
      await subjects.update(s.copyWith(name: 'Database Systems'));
      final list = await subjects.getAll('u1');
      expect(list.single.name, 'Database Systems');
    });

    test('reorder saves the new order', () async {
      final a = await subjects.insert(newSubject('A'));
      final b = await subjects.insert(newSubject('B'));
      final c = await subjects.insert(newSubject('C'));

      await subjects.reorder([c, a, b]);
      final list = await subjects.getAll('u1');
      expect(list.map((s) => s.name), ['C', 'A', 'B']);
    });

    test(
      'delete removes the subject, its sessions and interruptions',
      () async {
        final keep = await subjects.insert(newSubject('Keep'));
        final remove = await subjects.insert(newSubject('Remove'));
        final s1 = await sessions.insert(newSession(subjectId: remove.id!));
        await sessions.insertInterruption(
          Interruption(sessionId: s1.id!, leftAt: day),
        );
        await sessions.insert(newSession(subjectId: keep.id!));

        expect(await subjects.countSessions(remove.id!), 1);
        await subjects.delete(remove.id!);

        expect((await subjects.getAll('u1')).map((s) => s.name), ['Keep']);
        expect(await sessions.getFinished('u1'), hasLength(1));
        expect(await sessions.getInterruptions(s1.id!), isEmpty);
      },
    );
  });

  group('SessionRepository', () {
    late Subject subject;

    setUp(() async {
      subject = await subjects.insert(newSubject('DSA'));
    });

    test('insert and getById return the same session', () async {
      final saved = await sessions.insert(newSession(subjectId: subject.id!));
      expect(saved.id, isNotNull);

      final loaded = await sessions.getById(saved.id!);
      expect(loaded!.startedAt, saved.startedAt);
      expect(loaded.status, SessionStatus.completed);
      expect(await sessions.getById(999), isNull);
    });

    test('a session for a subject that does not exist is rejected', () async {
      expect(
        () => sessions.insert(newSession(subjectId: 999)),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('update saves the final result of a session', () async {
      final started = await sessions.insert(
        newSession(subjectId: subject.id!, status: SessionStatus.active),
      );
      await sessions.update(
        started.copyWith(
          endedAt: day.add(const Duration(hours: 10)),
          activeSeconds: 2700,
          interruptionCount: 2,
          focusScore: 72,
          status: SessionStatus.endedEarly,
        ),
      );

      final loaded = await sessions.getById(started.id!);
      expect(loaded!.focusScore, 72);
      expect(loaded.interruptionCount, 2);
      expect(loaded.status, SessionStatus.endedEarly);
    });

    test('update without an id throws a clear error', () {
      expect(
        () => sessions.update(newSession(subjectId: subject.id!)),
        throwsArgumentError,
      );
    });

    test('updateNote changes only the note', () async {
      final saved = await sessions.insert(newSession(subjectId: subject.id!));
      await sessions.updateNote(saved.id!, 'Felt sleepy');
      final loaded = await sessions.getById(saved.id!);
      expect(loaded!.note, 'Felt sleepy');
      expect(loaded.focusScore, 80);
    });

    test('getFinished: newest first, no active ones, no other users', () async {
      final other = await subjects.insert(newSubject('Other'));
      await sessions.insert(newSession(subjectId: subject.id!, hour: 8));
      await sessions.insert(newSession(subjectId: other.id!, hour: 10));
      await sessions.insert(
        newSession(subjectId: subject.id!, status: SessionStatus.active),
      );
      final u2Subject = await subjects.insert(newSubject('X', userId: 'u2'));
      await sessions.insert(newSession(subjectId: u2Subject.id!, userId: 'u2'));

      final all = await sessions.getFinished('u1');
      expect(all.map((s) => s.startedAt.hour), [10, 8]);

      final onlyDsa = await sessions.getFinished('u1', subjectId: subject.id);
      expect(onlyDsa, hasLength(1));
      expect(onlyDsa.single.subjectId, subject.id);
    });

    test('getByRange includes the start and excludes the end', () async {
      final monday = DateTime(2026, 11, 23);
      final nextMonday = monday.add(const Duration(days: 7));
      // At exactly Monday 00:00, Sunday, and next Monday 00:00.
      await sessions.insert(
        newSession(subjectId: subject.id!, date: monday, hour: 0),
      );
      await sessions.insert(
        newSession(subjectId: subject.id!, date: DateTime(2026, 11, 29)),
      );
      await sessions.insert(
        newSession(subjectId: subject.id!, date: nextMonday, hour: 0),
      );

      final week = await sessions.getByRange('u1', monday, nextMonday);
      expect(week.map((s) => s.startedAt.day), [23, 29]);
    });

    test('getUnfinished finds the session still marked active', () async {
      expect(await sessions.getUnfinished('u1'), isNull);
      await sessions.insert(newSession(subjectId: subject.id!));
      final running = await sessions.insert(
        newSession(subjectId: subject.id!, status: SessionStatus.active),
      );
      expect((await sessions.getUnfinished('u1'))!.id, running.id);
    });

    test('interruptions: insert, update, list in order', () async {
      final s = await sessions.insert(newSession(subjectId: subject.id!));
      final later = await sessions.insertInterruption(
        Interruption(
          sessionId: s.id!,
          leftAt: day.add(const Duration(hours: 2)),
        ),
      );
      final earlier = await sessions.insertInterruption(
        Interruption(
          sessionId: s.id!,
          leftAt: day.add(const Duration(hours: 1)),
        ),
      );
      await sessions.updateInterruption(
        earlier.copyWith(
          returnedAt: day.add(const Duration(hours: 1, seconds: 30)),
          durationSeconds: 30,
        ),
      );

      final list = await sessions.getInterruptions(s.id!);
      expect(list.map((i) => i.id), [earlier.id, later.id]);
      expect(list.first.durationSeconds, 30);
      expect(list.last.returnedAt, isNull);
    });

    test('getAllInterruptions: only finished sessions of this user', () async {
      final done = await sessions.insert(newSession(subjectId: subject.id!));
      final running = await sessions.insert(
        newSession(subjectId: subject.id!, status: SessionStatus.active),
      );
      final u2Subject = await subjects.insert(newSubject('X', userId: 'u2'));
      final u2 = await sessions.insert(
        newSession(subjectId: u2Subject.id!, userId: 'u2'),
      );
      for (final id in [done.id!, running.id!, u2.id!]) {
        await sessions.insertInterruption(
          Interruption(sessionId: id, leftAt: day),
        );
      }

      final list = await sessions.getAllInterruptions('u1');
      expect(list.map((i) => i.sessionId), [done.id]);
    });

    test('delete also removes the session\'s interruptions', () async {
      final s = await sessions.insert(newSession(subjectId: subject.id!));
      await sessions.insertInterruption(
        Interruption(sessionId: s.id!, leftAt: day),
      );
      await sessions.delete(s.id!);
      expect(await sessions.getById(s.id!), isNull);
      expect(await sessions.getInterruptions(s.id!), isEmpty);
    });
  });
}
