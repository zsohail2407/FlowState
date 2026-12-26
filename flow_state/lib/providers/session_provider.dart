import 'package:flutter/foundation.dart';

import '../data/session_repository.dart';
import '../models/focus_session.dart';
import '../models/interruption.dart';
import '../models/subject.dart';
import '../services/focus_score_calculator.dart';
import '../services/focus_tracker.dart';
import '../services/streak_calculator.dart';

/// Where the session is (SRS 12.4). "away" comes later with F5.
enum SessionState { idle, running, paused, finished }

/// Holds the session that is running right now (F4).
/// New Session starts it, Active Session shows it.
///
/// All times come from real timestamps (DateTime.now()), never from
/// counting timer ticks, so the countdown stays right even if the
/// app was in the background (SRS 7.1).
class SessionProvider extends ChangeNotifier {
  /// Tests can pass a repository; the app uses the real one.
  SessionProvider({SessionRepository? repository})
      : _repository = repository;

  SessionRepository? _repository;
  SessionRepository get _repo => _repository ??= SessionRepository();

  SessionState _state = SessionState.idle;
  String _userId = '';
  Subject? _subject;
  String? _goal;
  int _plannedSeconds = 0; // P
  DateTime? _startedAt;
  DateTime? _pausedAt; // set while paused
  Duration _pausedTotal = Duration.zero; // all time spent paused
  FocusTracker _tracker = FocusTracker(); // F5: interruptions

  // F6: longest streak L (longest time in the app without leaving)
  Duration _activeAtLeft = Duration.zero;
  Duration _streakStart = Duration.zero;
  Duration _longestStreak = Duration.zero;

  // F6: the last saved session, for the Summary screen (F7)
  FocusSession? _lastFinished;
  String _lastSubjectName = '';

  // ---------- getters for the screens ----------

  SessionState get state => _state;
  bool get isRunning => _state == SessionState.running;
  bool get isPaused => _state == SessionState.paused;
  bool get hasSession =>
      _state == SessionState.running || _state == SessionState.paused;

  String get subjectName => _subject?.name ?? '';
  Subject? get subject => _subject;
  String? get goal => _goal;
  int get plannedSeconds => _plannedSeconds;
  DateTime? get startedAt => _startedAt;

  int get interruptionCount => _tracker.count; // N
  Duration get totalAway => _tracker.totalAway; // D
  List<AwayRecord> get interruptions => _tracker.records;

  FocusSession? get lastFinished => _lastFinished;
  String get lastSubjectName => _lastSubjectName;

  /// When the countdown will reach 0 (moves later after each pause).
  DateTime get plannedEndAt => (_startedAt ?? DateTime.now())
      .add(_pausedTotal)
      .add(Duration(seconds: _plannedSeconds));

  /// Session time T so far: time since start minus paused time,
  /// never more than the planned length.
  Duration get activeTime {
    final start = _startedAt;
    if (start == null) return Duration.zero;
    final now = DateTime.now();
    var active = now.difference(start) - _pausedTotal;
    if (_pausedAt != null) active -= now.difference(_pausedAt!);
    final planned = Duration(seconds: _plannedSeconds);
    if (active < Duration.zero) return Duration.zero;
    if (active > planned) return planned;
    return active;
  }

  /// Time left on the countdown.
  Duration get remaining =>
      Duration(seconds: _plannedSeconds) - activeTime;

  /// 1.0 at the start, 0.0 when time is up (for the countdown ring).
  double get progressLeft {
    if (_plannedSeconds == 0) return 0;
    return remaining.inSeconds / _plannedSeconds;
  }

  /// True when the countdown reached 0 (FR-ACT-06).
  bool get isTimeUp => isRunning && remaining <= Duration.zero;

  // ---------- actions ----------

  /// Begin Focus: idle -> running.
  void start({
    required String userId,
    required Subject subject,
    required int plannedMinutes,
    String? goal,
  }) {
    _userId = userId;
    _subject = subject;
    _goal = (goal == null || goal.trim().isEmpty) ? null : goal.trim();
    _plannedSeconds = plannedMinutes * 60;
    _startedAt = DateTime.now();
    _pausedAt = null;
    _pausedTotal = Duration.zero;
    _tracker = FocusTracker();
    _resetStreak();
    _state = SessionState.running;
    notifyListeners();
  }

  /// running -> paused (FR-ACT-04)
  void pause() {
    if (!isRunning) return;
    _pausedAt = DateTime.now();
    _state = SessionState.paused;
    notifyListeners();
  }

  /// paused -> running
  void resume() {
    if (!isPaused) return;
    _pausedTotal += DateTime.now().difference(_pausedAt!);
    _pausedAt = null;
    _state = SessionState.running;
    notifyListeners();
  }

  /// F5: the app went to the background. Ignored while paused (FR-ACT-04).
  void appLeft() {
    if (!isRunning) return;
    if (!_tracker.isAway) _activeAtLeft = activeTime;
    _tracker.appLeft(DateTime.now());
  }

  /// F5: the app came back. Counts it if the user was away 3 s or more.
  void appReturned() {
    if (!hasSession) return;
    final counted =
        _tracker.appReturned(DateTime.now(), plannedEnd: plannedEndAt);
    if (counted != null) {
      // the streak before leaving ends here, a new one starts now
      _closeStreak(_activeAtLeft);
      _streakStart = activeTime;
    }
    notifyListeners();
  }

  /// running/paused -> finished (F6).
  /// Calculates the score (F1) and saves the session and its
  /// interruptions. Returns the saved session, or null if it was
  /// under 1 minute and therefore not saved (FR-ACT-10).
  Future<FocusSession?> finish() async {
    if (!hasSession) return null;
    if (isPaused) resume();
    if (_tracker.isAway) appReturned();

    final now = DateTime.now();
    final endedAt = now.isAfter(plannedEndAt) ? plannedEndAt : now;
    final t = activeTime; // T
    _closeStreak(t); // the last streak runs until the end
    _state = SessionState.finished;
    notifyListeners();

    if (t.inSeconds < 60) return null; // too short, not saved

    final score = FocusScoreCalculator.calculate(
      activeSeconds: t.inSeconds,
      distractionSeconds: totalAway.inSeconds,
      interruptionCount: interruptionCount,
      longestStreakSeconds: _longestStreak.inSeconds,
      plannedSeconds: _plannedSeconds,
    );

    final session = FocusSession(
      userId: _userId,
      subjectId: _subject!.id!,
      goal: _goal,
      plannedSeconds: _plannedSeconds,
      startedAt: _startedAt!,
      endedAt: endedAt,
      pausedSeconds: _pausedTotal.inSeconds,
      activeSeconds: t.inSeconds,
      distractionSeconds: totalAway.inSeconds,
      interruptionCount: interruptionCount,
      longestStreakSeconds: _longestStreak.inSeconds,
      focusScore: score,
      status: t.inSeconds >= _plannedSeconds
          ? SessionStatus.completed
          : SessionStatus.endedEarly,
    );

    // save the session first (it gets an id), then its interruptions
    final saved = await _repo.insert(session);
    for (final r in interruptions) {
      await _repo.insertInterruption(Interruption(
        sessionId: saved.id!,
        leftAt: r.leftAt,
        returnedAt: r.returnedAt,
        durationSeconds: r.duration.inSeconds,
      ));
    }

    _lastFinished = saved;
    _lastSubjectName = subjectName;
    return saved;
  }

  /// Summary "Done": saves the note (FR-SUM-05). Used by F7.
  Future<void> saveNote(String note) async {
    final s = _lastFinished;
    if (s == null || s.id == null) return;
    final clean = note.trim().isEmpty ? null : note.trim();
    await _repo.updateNote(s.id!, clean);
    _lastFinished = s.copyWith(note: clean);
  }

  /// F15: the user's daily streak, for the Summary screen (FR-SUM-09).
  /// Returns null if the sessions can't be loaded, so Summary still works.
  Future<DailyStreak?> loadDailyStreak(String userId) async {
    try {
      final sessions = await _repo.getFinished(userId);
      return StreakCalculator.calculate(
          sessions: sessions, now: DateTime.now());
    } catch (_) {
      return null;
    }
  }

  void _closeStreak(Duration activeNow) {
    final streak = activeNow - _streakStart;
    if (streak > _longestStreak) _longestStreak = streak;
  }

  void _resetStreak() {
    _activeAtLeft = Duration.zero;
    _streakStart = Duration.zero;
    _longestStreak = Duration.zero;
  }

  /// Back to idle after the session is done.
  void reset() {
    _state = SessionState.idle;
    _subject = null;
    _goal = null;
    _plannedSeconds = 0;
    _startedAt = null;
    _pausedAt = null;
    _pausedTotal = Duration.zero;
    _tracker = FocusTracker();
    _resetStreak();
    notifyListeners();
  }
}
