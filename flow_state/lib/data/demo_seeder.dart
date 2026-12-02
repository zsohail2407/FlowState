import '../core/constants.dart';
import '../models/focus_session.dart';
import '../models/interruption.dart';
import 'session_repository.dart';
import 'subject_repository.dart';

/// Fills a user's account with two weeks of realistic sessions, so the demo
/// shows full History, Stats and Insights screens (task A10).
///
/// Everything is inserted through the repositories, like the real app does.
/// The data is fixed (not random), so every demo looks the same, and it is
/// shaped so all three insights appear:
///   * IN-01: morning sessions (8–10 AM) score highest.
///   * IN-02: focus usually breaks around minute 20.
///   * IN-03: Database Systems is the best subject.
///
/// Example (Profile screen, debug builds only):
///   final added = await DemoSeeder().seed(user.uid);
class DemoSeeder {
  DemoSeeder({SessionRepository? sessions, SubjectRepository? subjects})
    : _sessions = sessions ?? SessionRepository(),
      _subjects = subjects ?? SubjectRepository();

  final SessionRepository _sessions;
  final SubjectRepository _subjects;

  /// Demo subjects: name -> color.
  static const Map<String, int> subjectColors = {
    'Database Systems': 0xFF4FD1C5,
    'Data Structures': 0xFFA9C7E9,
    'Calculus': 0xFFE8C27A,
    'English Writing': 0xFFE88A80,
  };

  /// How many sessions [seed] adds.
  static int get sessionCount => _demoSessions.length;

  /// Adds the demo sessions and returns how many were added.
  /// Returns 0 and adds nothing if the user already has finished sessions,
  /// so it never mixes with real data or runs twice.
  /// [now] is only passed by tests, to get the same dates every time.
  Future<int> seed(String userId, {DateTime? now}) async {
    final existing = await _sessions.getFinished(userId);
    if (existing.isNotEmpty) return 0;

    final today = now ?? DateTime.now();

    // Subject name -> id. findOrCreate reuses subjects the user already has.
    final subjectIds = <String, int>{};
    for (final entry in subjectColors.entries) {
      final subject = await _subjects.findOrCreate(
        userId: userId,
        name: entry.key,
        color: entry.value,
      );
      subjectIds[entry.key] = subject.id!;
    }

    for (final demo in _demoSessions) {
      await _insert(userId, subjectIds[demo.subject]!, demo, today);
    }
    return _demoSessions.length;
  }

  Future<void> _insert(
    String userId,
    int subjectId,
    _DemoSession demo,
    DateTime now,
  ) async {
    final planned = demo.plannedMinutes * 60;
    final active = (demo.endedEarlyAtMinute ?? demo.plannedMinutes) * 60;

    // Today's session ended 10 minutes ago, so it is never in the future.
    // Older ones start at their fixed time of day.
    final startedAt = demo.daysAgo == 0
        ? now.subtract(Duration(seconds: active + 600))
        : DateTime(
            now.year,
            now.month,
            now.day - demo.daysAgo,
            demo.hour,
            demo.minute,
          );

    // D and L (SRS 7.2) from the list of interruptions.
    var distraction = 0;
    var longestStreak = 0;
    var streakStart = 0; // second the current focused stretch began
    for (final away in demo.interruptions) {
      final leftAt = away.atMinute * 60;
      if (leftAt - streakStart > longestStreak) {
        longestStreak = leftAt - streakStart;
      }
      distraction += away.awaySeconds;
      streakStart = leftAt + away.awaySeconds;
    }
    if (active - streakStart > longestStreak) {
      longestStreak = active - streakStart;
    }

    final score = _score(
      active: active,
      distraction: distraction,
      interruptions: demo.interruptions.length,
      longestStreak: longestStreak,
      planned: planned,
    );

    final saved = await _sessions.insert(
      FocusSession(
        userId: userId,
        subjectId: subjectId,
        goal: demo.goal,
        plannedSeconds: planned,
        startedAt: startedAt,
        endedAt: startedAt.add(Duration(seconds: active)),
        activeSeconds: active,
        distractionSeconds: distraction,
        interruptionCount: demo.interruptions.length,
        longestStreakSeconds: longestStreak,
        focusScore: score,
        status: demo.endedEarlyAtMinute == null
            ? SessionStatus.completed
            : SessionStatus.endedEarly,
        note: demo.note,
      ),
    );

    for (final away in demo.interruptions) {
      final leftAt = startedAt.add(Duration(minutes: away.atMinute));
      await _sessions.insertInterruption(
        Interruption(
          sessionId: saved.id!,
          leftAt: leftAt,
          returnedAt: leftAt.add(Duration(seconds: away.awaySeconds)),
          durationSeconds: away.awaySeconds,
        ),
      );
    }
  }

  /// Focus Score formula from SRS 7.3.
  // TODO: use FocusScoreCalculator.calculate (F1) once Zainab's branch is
  // merged into main, so the formula lives in one place only.
  static int _score({
    required int active,
    required int distraction,
    required int interruptions,
    required int longestStreak,
    required int planned,
  }) {
    final t = active.toDouble();
    final focusRatio = (t - distraction) / t;
    final streakRatio = longestStreak / t;
    final completion = (t / planned).clamp(0.0, 1.0);
    final penalty = (interruptions * AppConstants.penaltyPerInterruption)
        .clamp(0.0, AppConstants.maxPenalty);
    final raw =
        AppConstants.focusRatioWeight * focusRatio +
        AppConstants.streakRatioWeight * streakRatio +
        AppConstants.completionWeight * completion -
        penalty;
    return raw.round().clamp(0, 100);
  }
}

/// One time the user left the app: [atMinute] into the session, for
/// [awaySeconds].
class _Away {
  const _Away(this.atMinute, this.awaySeconds);
  final int atMinute;
  final int awaySeconds;
}

/// The recipe for one demo session.
class _DemoSession {
  const _DemoSession({
    required this.daysAgo,
    this.hour = 0,
    this.minute = 0,
    required this.subject,
    required this.plannedMinutes,
    this.interruptions = const [],
    this.endedEarlyAtMinute,
    this.goal,
    this.note,
  });

  final int daysAgo; // 0 = today (time is set to "just finished")
  final int hour;
  final int minute;
  final String subject;
  final int plannedMinutes;
  final List<_Away> interruptions;
  final int? endedEarlyAtMinute; // null = completed
  final String? goal;
  final String? note;
}

const _db = 'Database Systems';
const _dsa = 'Data Structures';
const _calc = 'Calculus';
const _eng = 'English Writing';

// 16 sessions over the last 14 days. Mornings are calm, evenings are messy,
// and focus usually first breaks around minute 20. Every interruption ends
// before its session does.
const List<_DemoSession> _demoSessions = [
  _DemoSession(daysAgo: 13, hour: 9, subject: _db, plannedMinutes: 45,
      interruptions: [_Away(24, 40)], goal: 'ER diagrams'),
  _DemoSession(daysAgo: 12, hour: 20, minute: 30, subject: _dsa,
      plannedMinutes: 50,
      interruptions: [_Away(18, 120), _Away(30, 90), _Away(41, 60)]),
  _DemoSession(daysAgo: 11, hour: 8, minute: 30, subject: _db,
      plannedMinutes: 45, goal: 'Normalization: 1NF to 3NF',
      note: 'Finally understood 3NF.'),
  _DemoSession(daysAgo: 10, hour: 14, subject: _calc, plannedMinutes: 30,
      interruptions: [_Away(22, 75)]),
  _DemoSession(daysAgo: 9, hour: 21, subject: _eng, plannedMinutes: 40,
      interruptions: [_Away(15, 180), _Away(26, 240)],
      endedEarlyAtMinute: 32, note: 'Too tired, stopped early.'),
  _DemoSession(daysAgo: 8, hour: 9, minute: 15, subject: _dsa,
      plannedMinutes: 45, interruptions: [_Away(25, 50)],
      goal: 'Linked lists'),
  _DemoSession(daysAgo: 7, hour: 16, subject: _calc, plannedMinutes: 30,
      interruptions: [_Away(20, 90), _Away(27, 60)]),
  _DemoSession(daysAgo: 6, hour: 8, minute: 45, subject: _db,
      plannedMinutes: 50, interruptions: [_Away(27, 30)],
      goal: 'SQL joins practice'),
  _DemoSession(daysAgo: 5, hour: 20, minute: 15, subject: _dsa,
      plannedMinutes: 45,
      interruptions: [
        _Away(19, 300), _Away(26, 240), _Away(31, 200), _Away(38, 90),
      ],
      endedEarlyAtMinute: 40),
  _DemoSession(daysAgo: 4, hour: 10, subject: _eng, plannedMinutes: 25,
      goal: 'Essay outline'),
  _DemoSession(daysAgo: 3, hour: 9, subject: _db, plannedMinutes: 45,
      interruptions: [_Away(23, 45)], goal: 'Transactions and ACID'),
  _DemoSession(daysAgo: 3, hour: 15, minute: 30, subject: _calc,
      plannedMinutes: 40, interruptions: [_Away(21, 100)]),
  _DemoSession(daysAgo: 2, hour: 21, minute: 30, subject: _eng,
      plannedMinutes: 30,
      interruptions: [_Away(4, 240), _Away(10, 240), _Away(15, 180)],
      endedEarlyAtMinute: 20, note: 'Phone kept buzzing.'),
  _DemoSession(daysAgo: 1, hour: 8, minute: 15, subject: _dsa,
      plannedMinutes: 45, goal: 'Binary search trees',
      note: 'No distractions at all today.'),
  _DemoSession(daysAgo: 1, hour: 19, subject: _db, plannedMinutes: 30,
      interruptions: [_Away(22, 60)]),
  _DemoSession(daysAgo: 0, subject: _calc, plannedMinutes: 25,
      interruptions: [_Away(20, 40)], goal: 'Integration by parts'),
];
