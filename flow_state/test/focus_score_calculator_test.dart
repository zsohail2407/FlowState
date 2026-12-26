import 'package:flow_state/services/focus_score_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const min = 60; // seconds in a minute

  test('worked example 1 from SRS 7.4 gives 85', () {
    final score = FocusScoreCalculator.calculate(
      activeSeconds: 45 * min,
      distractionSeconds: 3 * min,
      interruptionCount: 1,
      longestStreakSeconds: 30 * min,
      plannedSeconds: 45 * min,
    );
    expect(score, 85);
  });

  test('worked example 2 from SRS 7.4 gives 45', () {
    final score = FocusScoreCalculator.calculate(
      activeSeconds: 45 * min,
      distractionSeconds: 8 * min,
      interruptionCount: 8,
      longestStreakSeconds: 9 * min,
      plannedSeconds: 45 * min,
    );
    expect(score, 45);
  });

  test('perfect session with no interruptions gives 100', () {
    final score = FocusScoreCalculator.calculate(
      activeSeconds: 25 * min,
      distractionSeconds: 0,
      interruptionCount: 0,
      longestStreakSeconds: 25 * min,
      plannedSeconds: 25 * min,
    );
    expect(score, 100);
  });

  test('score never goes below 0', () {
    final score = FocusScoreCalculator.calculate(
      activeSeconds: 10 * min,
      distractionSeconds: 10 * min,
      interruptionCount: 50,
      longestStreakSeconds: 0,
      plannedSeconds: 60 * min,
    );
    expect(score, 0);
  });

  test('penalty is capped at 30', () {
    final with10 = FocusScoreCalculator.calculate(
      activeSeconds: 25 * min,
      distractionSeconds: 0,
      interruptionCount: 10,
      longestStreakSeconds: 25 * min,
      plannedSeconds: 25 * min,
    );
    final with20 = FocusScoreCalculator.calculate(
      activeSeconds: 25 * min,
      distractionSeconds: 0,
      interruptionCount: 20,
      longestStreakSeconds: 25 * min,
      plannedSeconds: 25 * min,
    );
    expect(with10, 70);
    expect(with20, 70); // same, because the max penalty is 30
  });

  test('zero session time gives 0 instead of crashing', () {
    final score = FocusScoreCalculator.calculate(
      activeSeconds: 0,
      distractionSeconds: 0,
      interruptionCount: 0,
      longestStreakSeconds: 0,
      plannedSeconds: 25 * min,
    );
    expect(score, 0);
  });

  test('bands and messages match SRS 7.5', () {
    expect(FocusScoreCalculator.band(85), ScoreBand.great);
    expect(FocusScoreCalculator.band(60), ScoreBand.good);
    expect(FocusScoreCalculator.band(45), ScoreBand.fair);
    expect(FocusScoreCalculator.band(10), ScoreBand.tough);
    expect(FocusScoreCalculator.message(90, 'Zainab'), 'Great focus, Zainab.');
  });
}
