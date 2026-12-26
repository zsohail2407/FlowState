import '../models/focus_session.dart';

/// The user's daily streak (F15, SRS 11.1).
class DailyStreak {
  const DailyStreak({
    required this.current,
    required this.best,
    required this.countsToday,
  });

  /// Counting days in a row, up to today (or up to yesterday if today
  /// doesn't count yet).
  final int current;

  /// The longest streak ever. Never goes down after a missed day.
  final int best;

  /// True when today already has enough focused minutes.
  final bool countsToday;
}

/// Works out the daily streak from the user's finished sessions (F15).
/// Rules from SRS 11.1:
///   - a day counts with 10 or more focused minutes in total
///   - a missed day sets the current streak back to 0, the best is kept
///   - today can't break the streak, because the day isn't over yet
///
/// Pure Dart: you pass in the sessions and the current time, so nothing
/// extra is saved in the database and it is easy to unit test.
class StreakCalculator {
  StreakCalculator._();

  static const int minFocusedMinutes = 10;

  static DailyStreak calculate({
    required List<FocusSession> sessions,
    required DateTime now,
  }) {
    // 1. add up the focused seconds of each day
    final secondsPerDay = <DateTime, int>{};
    for (final s in sessions) {
      if (s.isActive) continue; // still running
      final day = _dayOf(s.startedAt);
      secondsPerDay[day] = (secondsPerDay[day] ?? 0) + s.focusedSeconds;
    }

    // 2. keep the days with at least 10 minutes
    final days = {
      for (final entry in secondsPerDay.entries)
        if (entry.value >= minFocusedMinutes * 60) entry.key,
    };

    // 3. current streak: walk back from today, or from yesterday if
    //    today doesn't count yet
    final today = _dayOf(now);
    final countsToday = days.contains(today);
    final current = _runEndingAt(countsToday ? today : _before(today), days);

    // 4. best streak: the longest run ending on any day
    var best = 0;
    for (final day in days) {
      final run = _runEndingAt(day, days);
      if (run > best) best = run;
    }

    return DailyStreak(current: current, best: best, countsToday: countsToday);
  }

  /// How many days in a row count, going back from [day].
  static int _runEndingAt(DateTime day, Set<DateTime> days) {
    var length = 0;
    while (days.contains(day)) {
      length++;
      day = _before(day);
    }
    return length;
  }

  /// The date without the time.
  static DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  /// The day before. Not "minus 24 hours", because a clock change can make
  /// a day 23 or 25 hours long.
  static DateTime _before(DateTime day) =>
      DateTime(day.year, day.month, day.day - 1);
}
