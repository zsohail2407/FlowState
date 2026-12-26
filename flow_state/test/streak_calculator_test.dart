import 'package:flow_state/models/focus_session.dart';
import 'package:flow_state/services/streak_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_repositories.dart';

void main() {
  final now = DateTime(2027, 1, 3, 18, 0); // Sunday 6 PM

  /// A session [daysAgo] days before today.
  FocusSession session(int daysAgo, {int minutes = 25, int awayMinutes = 0}) =>
      fakeSession(
        1,
        startedAt: DateTime(2027, 1, 3 - daysAgo, 9, 0),
        activeSeconds: minutes * 60,
        distractionSeconds: awayMinutes * 60,
      );

  DailyStreak streak(List<FocusSession> sessions) =>
      StreakCalculator.calculate(sessions: sessions, now: now);

  test('no sessions: everything is 0', () {
    final s = streak([]);
    expect(s.current, 0);
    expect(s.best, 0);
    expect(s.countsToday, isFalse);
  });

  test('days in a row are counted, also across the new year', () {
    // 1, 2, 3 January and 31 December
    final s = streak([session(0), session(1), session(2), session(3)]);
    expect(s.current, 4);
    expect(s.best, 4);
    expect(s.countsToday, isTrue);
  });

  test('a day needs 10 focused minutes', () {
    expect(streak([session(0, minutes: 10)]).current, 1);
    expect(streak([session(0, minutes: 9)]).current, 0);
    // 15 minutes long but 6 minutes away = 9 focused
    expect(streak([session(0, minutes: 15, awayMinutes: 6)]).current, 0);
  });

  test('short sessions on the same day are added together', () {
    final s = streak([session(0, minutes: 5), session(0, minutes: 5)]);
    expect(s.current, 1);
  });

  test('today without a session does not break the streak', () {
    final s = streak([session(1), session(2)]);
    expect(s.current, 2);
    expect(s.countsToday, isFalse);
  });

  test('a missed day resets the current streak and keeps the best', () {
    // 3 days in a row, then nothing yesterday
    final missed = streak([session(2), session(3), session(4)]);
    expect(missed.current, 0);
    expect(missed.best, 3);

    // starting again today
    final again = streak([session(0), session(2), session(3), session(4)]);
    expect(again.current, 1);
    expect(again.best, 3);
  });

  test('a session that is still running is ignored', () {
    final running = session(0).copyWith(status: SessionStatus.active);
    expect(streak([running]).current, 0);
  });

  test('the order of the sessions does not matter', () {
    expect(streak([session(2), session(0), session(1)]).current, 3);
  });
}
