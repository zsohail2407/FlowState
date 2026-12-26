import '../core/constants.dart';

/// The 4 score bands from SRS 7.5.
enum ScoreBand { great, good, fair, tough }

/// Turns the numbers of one session into a Focus Score from 0 to 100 (F1).
/// Pure Dart (no Flutter), so it is easy to unit test. Formula: SRS 7.3.
///
/// All values are in seconds:
///   T = activeSeconds, D = distractionSeconds, N = interruptionCount,
///   L = longestStreakSeconds, P = plannedSeconds.
class FocusScoreCalculator {
  FocusScoreCalculator._();

  static int calculate({
    required int activeSeconds,
    required int distractionSeconds,
    required int interruptionCount,
    required int longestStreakSeconds,
    required int plannedSeconds,
  }) {
    // no session time -> nothing to score (also avoids dividing by 0)
    if (activeSeconds <= 0 || plannedSeconds <= 0) return 0;

    final t = activeSeconds.toDouble();
    final d = distractionSeconds.clamp(0, activeSeconds).toDouble();
    final l = longestStreakSeconds.clamp(0, activeSeconds).toDouble();

    final focusRatio = (t - d) / t; // how much of the session you were here
    final streakRatio = l / t; // your best unbroken stretch
    final completion = (t / plannedSeconds).clamp(0.0, 1.0); // finished?
    final penalty = (interruptionCount * AppConstants.penaltyPerInterruption)
        .clamp(0.0, AppConstants.maxPenalty); // 3 per interruption, max 30

    final raw = AppConstants.focusRatioWeight * focusRatio +
        AppConstants.streakRatioWeight * streakRatio +
        AppConstants.completionWeight * completion -
        penalty;

    return raw.round().clamp(0, 100);
  }

  /// Which band a score is in (SRS 7.5).
  static ScoreBand band(int score) {
    if (score >= AppConstants.greatMinScore) return ScoreBand.great;
    if (score >= AppConstants.goodMinScore) return ScoreBand.good;
    if (score >= AppConstants.fairMinScore) return ScoreBand.fair;
    return ScoreBand.tough;
  }

  /// Message for the Summary screen (SRS 7.5).
  static String message(int score, String name) {
    switch (band(score)) {
      case ScoreBand.great:
        return 'Great focus, $name.';
      case ScoreBand.good:
        return 'Good session, $name.';
      case ScoreBand.fair:
        return 'Some distractions crept in.';
      case ScoreBand.tough:
        return 'Tough one. Try a shorter session next time.';
    }
  }
}
