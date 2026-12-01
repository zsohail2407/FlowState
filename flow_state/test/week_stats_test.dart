import 'package:flow_state/models/focus_session.dart';
import 'package:flow_state/services/week_stats.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_repositories.dart';

void main() {
  // Wednesday 2 Dec 2026, so the week is Mon 30 Nov – Sun 6 Dec.
  final now = DateTime(2026, 12, 2, 18);

  group('mondayOf', () {
    test('goes back to Monday 00:00', () {
      expect(WeekStats.mondayOf(now), DateTime(2026, 11, 30));
    });

    test('a Monday stays the same day; a Sunday goes back 6 days', () {
      expect(WeekStats.mondayOf(DateTime(2026, 11, 30, 23)),
          DateTime(2026, 11, 30));
      expect(WeekStats.mondayOf(DateTime(2026, 12, 6, 9)),
          DateTime(2026, 11, 30));
    });
  });

  group('from', () {
    test('averages the scores per day, Monday first', () {
      final stats = WeekStats.from(
        now: now,
        thisWeek: [
          fakeSession(1, startedAt: DateTime(2026, 11, 30, 9), score: 80),
          fakeSession(2, startedAt: DateTime(2026, 11, 30, 20), score: 61),
          fakeSession(3, startedAt: DateTime(2026, 12, 2, 9), score: 90),
        ],
        lastWeek: const [],
      );

      expect(stats.dailyAverage, [71, null, 90, null, null, null, null]);
      expect(stats.dailyCount, [2, 0, 1, 0, 0, 0, 0]);
      expect(stats.todayIndex, 2); // Wednesday
      expect(stats.weekStart, DateTime(2026, 11, 30));
      expect(stats.isEmpty, isFalse);
    });

    test('totals focused time (T − D) and keeps the best streak', () {
      final stats = WeekStats.from(
        now: now,
        thisWeek: [
          fakeSession(1, startedAt: DateTime(2026, 11, 30, 9),
              activeSeconds: 3000, distractionSeconds: 600,
              longestStreakSeconds: 1200),
          fakeSession(2, startedAt: DateTime(2026, 12, 1, 9),
              activeSeconds: 1800, longestStreakSeconds: 1800),
        ],
        lastWeek: const [],
      );

      expect(stats.totalFocusSeconds, 2400 + 1800);
      expect(stats.bestStreakSeconds, 1800);
    });

    test('compares total focus time with last week', () {
      List<FocusSession> week(int seconds) => [
        fakeSession(1, startedAt: DateTime(2026, 12, 1, 9),
            activeSeconds: seconds),
      ];

      final up = WeekStats.from(
          now: now, thisWeek: week(2700), lastWeek: week(2500));
      final down = WeekStats.from(
          now: now, thisWeek: week(1800), lastWeek: week(3600));

      expect(up.changePercent, 8); // 2700 vs 2500 = +8%
      expect(down.changePercent, -50);
    });

    test('no change percent when last week was empty', () {
      final stats = WeekStats.from(
        now: now,
        thisWeek: [fakeSession(1, startedAt: DateTime(2026, 12, 1, 9))],
        lastWeek: const [],
      );
      expect(stats.changePercent, isNull);
    });

    test('an empty week has no bars and zero totals', () {
      final stats =
          WeekStats.from(now: now, thisWeek: const [], lastWeek: const []);
      expect(stats.isEmpty, isTrue);
      expect(stats.dailyAverage.every((a) => a == null), isTrue);
      expect(stats.totalFocusSeconds, 0);
      expect(stats.bestStreakSeconds, 0);
    });

    test('ignores sessions that are not in this week', () {
      final stats = WeekStats.from(
        now: now,
        thisWeek: [fakeSession(1, startedAt: DateTime(2026, 12, 7, 9))],
        lastWeek: const [],
      );
      expect(stats.isEmpty, isTrue);
    });
  });
}
