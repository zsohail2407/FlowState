import 'package:flutter/foundation.dart';

import '../models/subject.dart';
import '../services/focus_tracker.dart';

/// Where the session is (SRS 12.4). "away" comes later with F5.
enum SessionState { idle, running, paused, finished }

/// Holds the session that is running right now (F4).
/// New Session starts it, Active Session shows it.
///
/// All times come from real timestamps (DateTime.now()), never from
/// counting timer ticks, so the countdown stays right even if the
/// app was in the background (SRS 7.1).
class SessionProvider extends ChangeNotifier {
  SessionState _state = SessionState.idle;
  Subject? _subject;
  String? _goal;
  int _plannedSeconds = 0; // P
  DateTime? _startedAt;
  DateTime? _pausedAt; // set while paused
  Duration _pausedTotal = Duration.zero; // all time spent paused
  FocusTracker _tracker = FocusTracker(); // F5: interruptions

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
    required Subject subject,
    required int plannedMinutes,
    String? goal,
  }) {
    _subject = subject;
    _goal = (goal == null || goal.trim().isEmpty) ? null : goal.trim();
    _plannedSeconds = plannedMinutes * 60;
    _startedAt = DateTime.now();
    _pausedAt = null;
    _pausedTotal = Duration.zero;
    _tracker = FocusTracker();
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
    _tracker.appLeft(DateTime.now());
  }

  /// F5: the app came back. Counts it if the user was away 3 s or more.
  void appReturned() {
    if (!hasSession) return;
    _tracker.appReturned(DateTime.now(), plannedEnd: plannedEndAt);
    notifyListeners();
  }

  /// running/paused -> finished. Returns the session time T.
  /// F6 will calculate the score and save the session here.
  Duration finish() {
    if (isPaused) resume();
    if (_tracker.isAway) appReturned();
    final t = activeTime;
    _state = SessionState.finished;
    notifyListeners();
    return t;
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
    notifyListeners();
  }
}
