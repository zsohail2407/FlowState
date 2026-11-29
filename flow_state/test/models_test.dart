import 'package:flow_state/models/focus_session.dart';
import 'package:flow_state/models/interruption.dart';
import 'package:flow_state/models/subject.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final time = DateTime(2026, 11, 24, 9, 30);

  test('Subject survives toMap -> fromMap', () {
    final s = Subject(
      id: 1,
      userId: 'u1',
      name: 'Database Systems',
      color: 0xFF4FD1C5,
      sortOrder: 2,
      createdAt: time,
    );
    final back = Subject.fromMap(s.toMap());
    expect(back.id, 1);
    expect(back.name, 'Database Systems');
    expect(back.color, 0xFF4FD1C5);
    expect(back.sortOrder, 2);
    expect(back.createdAt, time);
  });

  test('new rows leave out id so SQLite can create it', () {
    final s = Subject(userId: 'u1', name: 'DSA', color: 0, createdAt: time);
    expect(s.toMap().containsKey('id'), isFalse);
  });

  test('FocusSession survives toMap -> fromMap', () {
    final s = FocusSession(
      id: 5,
      userId: 'u1',
      subjectId: 1,
      goal: 'Revise ch. 3',
      plannedSeconds: 2700,
      startedAt: time,
      endedAt: time.add(const Duration(minutes: 45)),
      activeSeconds: 2700,
      distractionSeconds: 180,
      interruptionCount: 1,
      longestStreakSeconds: 1800,
      focusScore: 85,
      status: SessionStatus.endedEarly,
    );
    final map = s.toMap();
    expect(map['status'], 'ended_early');

    final back = FocusSession.fromMap(map);
    expect(back.status, SessionStatus.endedEarly);
    expect(back.endedAt, time.add(const Duration(minutes: 45)));
    expect(back.focusScore, 85);
    expect(back.focusedSeconds, 2520);
    expect(back.note, isNull);
  });

  test('active FocusSession has no end time or score', () {
    final s = FocusSession(
      userId: 'u1',
      subjectId: 1,
      plannedSeconds: 1500,
      startedAt: time,
    );
    final back = FocusSession.fromMap({...s.toMap(), 'id': 7});
    expect(back.isActive, isTrue);
    expect(back.endedAt, isNull);
    expect(back.focusScore, isNull);
  });

  test('Interruption survives toMap -> fromMap, also while still away', () {
    final away = Interruption(sessionId: 5, leftAt: time);
    final awayBack = Interruption.fromMap({...away.toMap(), 'id': 1});
    expect(awayBack.returnedAt, isNull);

    final done = away.copyWith(
      returnedAt: time.add(const Duration(seconds: 40)),
      durationSeconds: 40,
    );
    final doneBack = Interruption.fromMap({...done.toMap(), 'id': 1});
    expect(doneBack.returnedAt, time.add(const Duration(seconds: 40)));
    expect(doneBack.durationSeconds, 40);
  });
}
