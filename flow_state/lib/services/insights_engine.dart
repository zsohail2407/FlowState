import 'dart:math';

import 'package:flutter/material.dart';

import '../models/focus_session.dart';
import '../models/insight.dart';
import '../models/interruption.dart';
import '../models/subject.dart';

/// Turns a user's past sessions into insights (SRS Section 8).
///
/// Pure logic: no database, no UI. The Insights screen loads the data
/// through the repositories and passes it in here.
///
/// Each rule returns `null` when there is not enough data yet, so the
/// screen simply shows fewer cards.
///
/// Example:
///   final insights = InsightsEngine.generate(
///     sessions: sessions,
///     subjects: subjects,
///     interruptions: interruptions,
///   );
class InsightsEngine {
  InsightsEngine._();

  // Minimum data before an insight appears (SRS Section 8, "Min. data").
  static const int minSessionsForBestTime = 5;
  static const int minSessionsPerTimeSlot = 2;
  static const int minSessionsForDropOff = 5;
  static const int minSessionsPerSubject = 2;

  /// IN-02 never suggests sessions shorter than this: the shortest length
  /// New Session allows (FR-NEW-03).
  static const int minSuggestedMinutes = 5;

  /// Runs every rule and returns the insights that have enough data.
  static List<Insight> generate({
    required List<FocusSession> sessions,
    List<Subject> subjects = const [],
    List<Interruption> interruptions = const [],
  }) {
    final results = [
      bestTimeOfDay(sessions),
      focusDropOff(sessions, interruptions),
      bestSubject(sessions, subjects),
    ];
    // Keep only the rules that produced something.
    return results.whereType<Insight>().toList();
  }

  /// IN-01: the 2-hour slot of the day (6–8, 8–10, …) with the highest
  /// average score. Needs 5 finished sessions, and the slot needs at least 2.
  static Insight? bestTimeOfDay(List<FocusSession> sessions) {
    final done = _finished(sessions);
    if (done.length < minSessionsForBestTime) return null;

    // slot start hour (0, 2, 4, … 22) -> scores of sessions started in it
    final scoresBySlot = <int, List<int>>{};
    for (final s in done) {
      final slotStart = (s.startedAt.hour ~/ 2) * 2;
      scoresBySlot.putIfAbsent(slotStart, () => []).add(s.focusScore!);
    }

    int? bestSlot;
    double bestAverage = -1;
    // Go through slots from early to late, so on a tie the earlier slot wins.
    final slots = scoresBySlot.keys.toList()..sort();
    for (final slot in slots) {
      final scores = scoresBySlot[slot]!;
      if (scores.length < minSessionsPerTimeSlot) continue;
      final average = _average(scores);
      if (average > bestAverage) {
        bestAverage = average;
        bestSlot = slot;
      }
    }
    if (bestSlot == null) return null;

    return Insight(
      title: 'Best time of day',
      finding: 'You focus best ${slotLabel(bestSlot)}.',
      advice: 'Plan hard topics then.',
      icon: Icons.schedule,
    );
  }

  /// IN-02: the usual minute when focus first breaks. For each session we
  /// take the minute of its first interruption, then use the median.
  /// Needs 5 finished sessions that had at least one interruption.
  static Insight? focusDropOff(
    List<FocusSession> sessions,
    List<Interruption> interruptions,
  ) {
    // session id -> time the user first left the app in that session
    final firstLeftAt = <int, DateTime>{};
    for (final i in interruptions) {
      final current = firstLeftAt[i.sessionId];
      if (current == null || i.leftAt.isBefore(current)) {
        firstLeftAt[i.sessionId] = i.leftAt;
      }
    }

    final minutes = <int>[];
    for (final s in _finished(sessions)) {
      final leftAt = firstLeftAt[s.id];
      if (leftAt == null) continue; // no interruptions in this session
      minutes.add(leftAt.difference(s.startedAt).inMinutes);
    }
    if (minutes.length < minSessionsForDropOff) return null;

    final breakMinute = median(minutes);
    // Suggest stopping a little before focus usually breaks, but never
    // shorter than the shortest session the app allows.
    final suggested = max(breakMinute - 5, minSuggestedMinutes);
    final when = breakMinute < 1
        ? 'in the first minute'
        : 'around $breakMinute min';

    return Insight(
      title: 'Focus drop-off',
      finding: 'Your focus usually breaks $when.',
      advice: 'Try $suggested-minute sessions with a short break.',
      icon: Icons.hourglass_bottom,
    );
  }

  /// IN-03: the subject with the highest average score.
  /// A subject needs at least 2 finished sessions to count.
  static Insight? bestSubject(
    List<FocusSession> sessions,
    List<Subject> subjects,
  ) {
    // subject id -> scores of its finished sessions
    final scoresBySubject = <int, List<int>>{};
    for (final s in _finished(sessions)) {
      scoresBySubject.putIfAbsent(s.subjectId, () => []).add(s.focusScore!);
    }

    Subject? best;
    double bestAverage = -1;
    for (final subject in subjects) {
      final scores = scoresBySubject[subject.id];
      if (scores == null || scores.length < minSessionsPerSubject) continue;
      final average = _average(scores);
      if (average > bestAverage) {
        bestAverage = average;
        best = subject;
      }
    }
    if (best == null) return null;

    return Insight(
      title: 'Best subject',
      finding: 'You focus best on ${best.name}.',
      advice: 'Notice what works there and try it with other subjects.',
      icon: Icons.star,
    );
  }

  // ---------- Helpers (public so they can be unit-tested) ----------

  /// 8 -> "8–10 AM", 10 -> "10 AM–12 PM", 22 -> "10 PM–12 AM".
  static String slotLabel(int startHour) {
    final endHour = startHour + 2;
    final startPeriod = _period(startHour);
    final endPeriod = _period(endHour);
    if (startPeriod == endPeriod) {
      return '${_hour12(startHour)}–${_hour12(endHour)} $endPeriod';
    }
    return '${_hour12(startHour)} $startPeriod–${_hour12(endHour)} $endPeriod';
  }

  /// Middle value of a list. With an even count, the rounded average of the
  /// two middle values. [3, 9, 1] -> 3, [10, 20, 30, 40] -> 25.
  static int median(List<int> values) {
    final sorted = [...values]..sort();
    final middle = sorted.length ~/ 2;
    if (sorted.length.isOdd) return sorted[middle];
    return ((sorted[middle - 1] + sorted[middle]) / 2).round();
  }

  /// Sessions that have ended and have a score. Active sessions are skipped.
  static List<FocusSession> _finished(List<FocusSession> sessions) {
    return sessions.where((s) => !s.isActive && s.focusScore != null).toList();
  }

  static double _average(List<int> values) {
    return values.reduce((a, b) => a + b) / values.length;
  }

  static String _period(int hour) => (hour % 24) < 12 ? 'AM' : 'PM';

  static int _hour12(int hour) => hour % 12 == 0 ? 12 : hour % 12;
}
