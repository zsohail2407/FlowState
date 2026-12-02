import '../models/focus_session.dart';

/// The numbers the Stats screen shows for one week (A5, FR-STAT-01/03).
/// Pure Dart (no database, no UI), so it is easy to unit test.
///
/// Example:
///   final stats = WeekStats.from(
///     now: DateTime.now(),
///     thisWeek: sessionsFromMonday,
///     lastWeek: sessionsFromTheWeekBefore,
///   );
///   stats.dailyAverage[0]; // Monday's average score, or null
class WeekStats {
  const WeekStats({
    required this.weekStart,
    required this.todayIndex,
    required this.dailyAverage,
    required this.dailyCount,
    required this.totalFocusSeconds,
    required this.bestStreakSeconds,
    required this.changePercent,
  });

  /// Monday 00:00 of this week.
  final DateTime weekStart;

  /// 0 = Monday … 6 = Sunday. The chart highlights this bar.
  final int todayIndex;

  /// Average Focus Score per day, Monday first. null = no sessions that day.
  final List<int?> dailyAverage;

  /// Number of sessions per day, Monday first.
  final List<int> dailyCount;

  /// Focused time (T − D) of all sessions this week.
  final int totalFocusSeconds;

  /// The longest unbroken stretch (L) of any session this week.
  final int bestStreakSeconds;

  /// Total focus time compared with last week, e.g. 8 means "↑ 8%".
  /// null when last week had no focus time (nothing to compare with).
  final int? changePercent;

  bool get isEmpty => dailyCount.every((c) => c == 0);

  /// Monday 00:00 of the week that [date] is in.
  static DateTime mondayOf(DateTime date) =>
      DateTime(date.year, date.month, date.day - (date.weekday - 1));

  /// [thisWeek] must be the finished sessions from Monday on, and
  /// [lastWeek] those of the 7 days before.
  factory WeekStats.from({
    required DateTime now,
    required List<FocusSession> thisWeek,
    required List<FocusSession> lastWeek,
  }) {
    final weekStart = mondayOf(now);
    final scores = List.generate(7, (_) => <int>[]);
    var total = 0;
    var best = 0;

    for (final s in thisWeek) {
      final day = DateTime(
        s.startedAt.year,
        s.startedAt.month,
        s.startedAt.day,
      );
      // round() instead of inDays, in case a clock change makes a day
      // 23 or 25 hours long.
      final index = (day.difference(weekStart).inHours / 24).round();
      if (index < 0 || index > 6) continue; // not in this week
      if (s.focusScore != null) scores[index].add(s.focusScore!);
      total += s.focusedSeconds;
      if (s.longestStreakSeconds > best) best = s.longestStreakSeconds;
    }

    final lastTotal = lastWeek.fold<int>(
      0,
      (sum, s) => sum + s.focusedSeconds,
    );

    return WeekStats(
      weekStart: weekStart,
      todayIndex: now.weekday - 1,
      dailyAverage: [
        for (final list in scores)
          list.isEmpty
              ? null
              : (list.reduce((a, b) => a + b) / list.length).round(),
      ],
      dailyCount: [for (final list in scores) list.length],
      totalFocusSeconds: total,
      bestStreakSeconds: best,
      changePercent: lastTotal == 0
          ? null
          : ((total - lastTotal) / lastTotal * 100).round(),
    );
  }
}
