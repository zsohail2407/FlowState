import 'package:flow_state/models/focus_session.dart';
import 'package:flow_state/models/interruption.dart';
import 'package:flow_state/models/subject.dart';
import 'package:flow_state/services/insights_engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// Makes a finished session that started at [hour]:00 on a fixed day.
FocusSession session({
  required int id,
  int hour = 9,
  int score = 70,
  int subjectId = 1,
  SessionStatus status = SessionStatus.completed,
}) {
  return FocusSession(
    id: id,
    userId: 'u1',
    subjectId: subjectId,
    plannedSeconds: 2700,
    startedAt: DateTime(2026, 11, 24, hour),
    focusScore: status == SessionStatus.active ? null : score,
    status: status,
  );
}

/// An interruption in session [sessionId] that started [minute] minutes in
/// (sessions from [session] start at 9:00 unless told otherwise).
Interruption leftAfter(int sessionId, int minute, {int hour = 9}) {
  return Interruption(
    sessionId: sessionId,
    leftAt: DateTime(2026, 11, 24, hour, minute),
  );
}

Subject subject(int id, String name) {
  return Subject(
    id: id,
    userId: 'u1',
    name: name,
    color: 0,
    createdAt: DateTime(2026, 11, 1),
  );
}

void main() {
  group('helpers', () {
    test('slotLabel formats 2-hour slots', () {
      expect(InsightsEngine.slotLabel(0), '12–2 AM');
      expect(InsightsEngine.slotLabel(8), '8–10 AM');
      expect(InsightsEngine.slotLabel(10), '10 AM–12 PM');
      expect(InsightsEngine.slotLabel(12), '12–2 PM');
      expect(InsightsEngine.slotLabel(22), '10 PM–12 AM');
    });

    test('median handles odd and even counts', () {
      expect(InsightsEngine.median([3, 9, 1]), 3);
      expect(InsightsEngine.median([10, 20, 30, 40]), 25);
    });
  });

  group('IN-01 best time of day', () {
    test('needs at least 5 finished sessions', () {
      final four = [for (var i = 1; i <= 4; i++) session(id: i)];
      expect(InsightsEngine.bestTimeOfDay(four), isNull);
    });

    test('active sessions do not count toward the minimum', () {
      final sessions = [
        for (var i = 1; i <= 4; i++) session(id: i),
        session(id: 5, status: SessionStatus.active),
      ];
      expect(InsightsEngine.bestTimeOfDay(sessions), isNull);
    });

    test('picks the slot with the highest average score', () {
      final sessions = [
        session(id: 1, hour: 8, score: 90), // 8–10 slot
        session(id: 2, hour: 9, score: 80), // 8–10 slot, average 85
        session(id: 3, hour: 21, score: 40), // 8–10 PM slot
        session(id: 4, hour: 20, score: 50), // 8–10 PM slot, average 45
        session(id: 5, hour: 14, score: 100), // only 1 session: ignored
      ];
      final insight = InsightsEngine.bestTimeOfDay(sessions);
      expect(insight, isNotNull);
      expect(insight!.finding, 'You focus best 8–10 AM.');
    });

    test('no insight when no slot has 2 sessions', () {
      final sessions = [
        for (var i = 0; i < 5; i++) session(id: i + 1, hour: 6 + i * 2),
      ];
      expect(InsightsEngine.bestTimeOfDay(sessions), isNull);
    });
  });

  group('IN-02 focus drop-off', () {
    final sessions = [for (var i = 1; i <= 5; i++) session(id: i)];

    test('needs 5 sessions with an interruption', () {
      final interruptions = [for (var i = 1; i <= 4; i++) leftAfter(i, 30)];
      expect(InsightsEngine.focusDropOff(sessions, interruptions), isNull);
    });

    test('uses the median minute of each first interruption', () {
      final interruptions = [
        leftAfter(1, 20),
        leftAfter(1, 5), // the first one in session 1 is at minute 5
        leftAfter(2, 40),
        leftAfter(3, 42),
        leftAfter(4, 45),
        leftAfter(5, 50),
      ];
      // First minutes: 5, 40, 42, 45, 50 -> median 42
      final insight = InsightsEngine.focusDropOff(sessions, interruptions);
      expect(insight, isNotNull);
      expect(insight!.finding, 'Your focus usually breaks around 42 min.');
      expect(insight.advice, 'Try 37-minute sessions with a short break.');
    });

    test('focus breaking in the first minute suggests 5 minutes', () {
      // Every session: left the app after 40 seconds -> minute 0.
      final interruptions = [
        for (var i = 1; i <= 5; i++)
          Interruption(sessionId: i, leftAt: DateTime(2026, 11, 24, 9, 0, 40)),
      ];
      final insight = InsightsEngine.focusDropOff(sessions, interruptions);
      expect(
        insight!.finding,
        'Your focus usually breaks in the first minute.',
      );
      expect(insight.advice, 'Try 5-minute sessions with a short break.');
    });

    test('never suggests less than 5 minutes', () {
      final interruptions = [for (var i = 1; i <= 5; i++) leftAfter(i, 8)];
      final insight = InsightsEngine.focusDropOff(sessions, interruptions);
      expect(insight!.finding, 'Your focus usually breaks around 8 min.');
      expect(insight.advice, 'Try 5-minute sessions with a short break.');
    });
  });

  group('IN-03 best subject', () {
    final subjects = [subject(1, 'Database Systems'), subject(2, 'DSA')];

    test('picks the subject with the highest average score', () {
      final sessions = [
        session(id: 1, subjectId: 1, score: 90),
        session(id: 2, subjectId: 1, score: 80),
        session(id: 3, subjectId: 2, score: 60),
        session(id: 4, subjectId: 2, score: 50),
      ];
      final insight = InsightsEngine.bestSubject(sessions, subjects);
      expect(insight!.finding, 'You focus best on Database Systems.');
    });

    test('a subject with only 1 session is ignored', () {
      final sessions = [
        session(id: 1, subjectId: 1, score: 100),
        session(id: 2, subjectId: 2, score: 60),
        session(id: 3, subjectId: 2, score: 50),
      ];
      final insight = InsightsEngine.bestSubject(sessions, subjects);
      expect(insight!.finding, 'You focus best on DSA.');
    });

    test('no insight without enough data', () {
      final sessions = [session(id: 1, subjectId: 1)];
      expect(InsightsEngine.bestSubject(sessions, subjects), isNull);
    });
  });

  test('generate returns only the rules that have enough data', () {
    final sessions = [
      session(id: 1, subjectId: 1, score: 90),
      session(id: 2, subjectId: 1, score: 80),
    ];
    final insights = InsightsEngine.generate(
      sessions: sessions,
      subjects: [subject(1, 'Database Systems')],
    );
    expect(insights.map((i) => i.title), ['Best subject']);
    expect(InsightsEngine.generate(sessions: []), isEmpty);
  });
}
