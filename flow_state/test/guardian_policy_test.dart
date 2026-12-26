import 'package:flow_state/services/guardian_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // a report due at 8:00 PM that needs 2 hours
  final deadline = DateTime(2026, 12, 30, 20, 0);
  DateTime before(Duration left) => deadline.subtract(left);

  group('startBy', () {
    test('is 1.5 x the estimate before the deadline', () {
      expect(
        GuardianPolicy.startBy(deadline: deadline, estimateMinutes: 120),
        DateTime(2026, 12, 30, 17, 0),
      );
    });
  });

  group('alarmTimes', () {
    List<DateTime> alarms(int estimate, DateTime now, {bool isDone = false}) =>
        GuardianPolicy.alarmTimes(
          deadline: deadline,
          estimateMinutes: estimate,
          now: now,
          isDone: isDone,
        );

    test('rings at W, W/2, W/4, W/8 and 15 minutes before', () {
      expect(alarms(120, DateTime(2026, 12, 30, 9, 0)), [
        DateTime(2026, 12, 30, 17, 0),
        DateTime(2026, 12, 30, 18, 30),
        DateTime(2026, 12, 30, 19, 15),
        DateTime(2026, 12, 30, 19, 37, 30),
        DateTime(2026, 12, 30, 19, 45),
      ]);
    });

    test('skips alarms that are now or in the past', () {
      expect(alarms(120, DateTime(2026, 12, 30, 19, 15)), [
        DateTime(2026, 12, 30, 19, 37, 30),
        DateTime(2026, 12, 30, 19, 45),
      ]);
    });

    test('short tasks stay in time order', () {
      // W = 60 min: 60, 30, 15 (W/4, same as the last alarm), 7.5
      expect(alarms(40, DateTime(2026, 12, 30, 9, 0)), [
        DateTime(2026, 12, 30, 19, 0),
        DateTime(2026, 12, 30, 19, 30),
        DateTime(2026, 12, 30, 19, 45), // only once
        DateTime(2026, 12, 30, 19, 52, 30),
      ]);
    });

    test('no alarms when done or overdue', () {
      expect(alarms(120, DateTime(2026, 12, 30, 9, 0), isDone: true), isEmpty);
      expect(alarms(120, DateTime(2026, 12, 30, 21, 0)), isEmpty);
    });
  });

  group('level', () {
    GuardianLevel level(Strictness s, Duration left, {bool isDone = false}) =>
        GuardianPolicy.level(
          deadline: deadline,
          strictness: s,
          now: before(left),
          isDone: isDone,
        );

    test('more than 24 h left: always a reminder', () {
      for (final s in Strictness.values) {
        expect(level(s, const Duration(hours: 24, seconds: 1)),
            GuardianLevel.reminder);
      }
    });

    test('last 24 h: firm and strict interrupt, gentle does not', () {
      const left = Duration(hours: 24);
      expect(level(Strictness.gentle, left), GuardianLevel.reminder);
      expect(level(Strictness.firm, left), GuardianLevel.interrupt);
      expect(level(Strictness.strict, left), GuardianLevel.interrupt);
    });

    test('last 4 h: only strict locks', () {
      const left = Duration(hours: 4);
      expect(level(Strictness.gentle, left), GuardianLevel.reminder);
      expect(level(Strictness.firm, left), GuardianLevel.interrupt);
      expect(level(Strictness.strict, left), GuardianLevel.lock);
      expect(level(Strictness.strict, const Duration(hours: 4, seconds: 1)),
          GuardianLevel.interrupt);
    });

    test('overdue keeps the strongest level', () {
      const left = Duration(hours: -1);
      expect(level(Strictness.gentle, left), GuardianLevel.reminder);
      expect(level(Strictness.firm, left), GuardianLevel.interrupt);
      expect(level(Strictness.strict, left), GuardianLevel.lock);
    });

    test('done: nothing to do', () {
      for (final s in Strictness.values) {
        expect(level(s, const Duration(hours: 1), isDone: true),
            GuardianLevel.none);
      }
    });
  });

  group('mood', () {
    CompanionMood mood(
      Duration left, {
      int focused = 0,
      bool isDone = false,
      bool justFinished = false,
    }) =>
        GuardianPolicy.mood(
          deadline: deadline,
          estimateMinutes: 120,
          focusedMinutes: focused,
          now: before(left),
          isDone: isDone,
          justFinished: justFinished,
        );

    test('happy with at least twice the time needed', () {
      expect(mood(const Duration(hours: 4)), CompanionMood.happy);
    });

    test('worried between 1 and 2 times the time needed', () {
      expect(mood(const Duration(hours: 3, minutes: 59)),
          CompanionMood.worried);
      expect(mood(const Duration(hours: 2)), CompanionMood.worried);
    });

    test('panicking when there is not enough time left', () {
      expect(mood(const Duration(hours: 1, minutes: 59)),
          CompanionMood.panicking);
    });

    test('focusing on the assignment improves the mood', () {
      const left = Duration(hours: 2);
      expect(mood(left), CompanionMood.worried);
      expect(mood(left, focused: 60), CompanionMood.happy);
    });

    test('planned minutes reached: happy, but overdue still panics', () {
      expect(mood(const Duration(minutes: 5), focused: 130),
          CompanionMood.happy);
      expect(mood(Duration.zero, focused: 130), CompanionMood.panicking);
    });

    test('done: celebrates once, then happy, even after the deadline', () {
      const late = Duration(hours: -1);
      expect(mood(late, isDone: true, justFinished: true),
          CompanionMood.celebrating);
      expect(mood(late, isDone: true), CompanionMood.happy);
    });

    test('no assignment: depends on the day', () {
      expect(GuardianPolicy.moodWithoutAssignment(focusedToday: true),
          CompanionMood.happy);
      expect(GuardianPolicy.moodWithoutAssignment(focusedToday: false),
          CompanionMood.waiting);
    });
  });

  group('screen time and limits', () {
    test('earns 1 minute per 5 focused minutes', () {
      expect(GuardianPolicy.earnedMinutes(0), 0);
      expect(GuardianPolicy.earnedMinutes(4), 0);
      expect(GuardianPolicy.earnedMinutes(25), 5);
    });

    test('is capped at 30 minutes a day', () {
      expect(GuardianPolicy.earnedMinutes(150), 30);
      expect(GuardianPolicy.earnedMinutes(400), 30);
    });

    test('uses the rate and cap from Settings', () {
      expect(GuardianPolicy.earnedMinutes(60, rate: 10, dailyCap: 5), 5);
      expect(GuardianPolicy.earnedMinutes(60, rate: 0), 0); // no crash
    });

    test('3 passes and 2 emergency exits a day', () {
      expect(GuardianPolicy.canTakePass(2), isTrue);
      expect(GuardianPolicy.canTakePass(3), isFalse);
      expect(GuardianPolicy.canUseExit(1), isTrue);
      expect(GuardianPolicy.canUseExit(2), isFalse);
      expect(GuardianPolicy.canTakePass(3, limit: 5), isTrue);
    });
  });
}
