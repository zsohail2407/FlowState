/// Where a session is in its life. Stored as text in the `status` column.
enum SessionStatus {
  active('active'),
  completed('completed'),
  endedEarly('ended_early');

  const SessionStatus(this.dbValue);

  /// The text saved in SQLite.
  final String dbValue;

  /// 'ended_early' -> SessionStatus.endedEarly
  static SessionStatus fromDb(String value) {
    return SessionStatus.values.firstWhere((s) => s.dbValue == value);
  }
}

/// One focus session. One row in the `sessions` table.
/// Named FocusSession so it doesn't clash with other "Session" classes.
///
/// Symbols from SRS 7.2: T = activeSeconds, D = distractionSeconds,
/// N = interruptionCount, L = longestStreakSeconds, P = plannedSeconds.
class FocusSession {
  final int? id; // null until saved
  final String userId;
  final int subjectId;
  final String? goal; // "Revise chapter 3"
  final int plannedSeconds; // P
  final DateTime startedAt;
  final DateTime? endedAt; // null while active
  final int pausedSeconds;
  final int activeSeconds; // T
  final int distractionSeconds; // D
  final int interruptionCount; // N
  final int longestStreakSeconds; // L
  final int? focusScore; // null until finished
  final SessionStatus status;
  final String? note;

  const FocusSession({
    this.id,
    required this.userId,
    required this.subjectId,
    this.goal,
    required this.plannedSeconds,
    required this.startedAt,
    this.endedAt,
    this.pausedSeconds = 0,
    this.activeSeconds = 0,
    this.distractionSeconds = 0,
    this.interruptionCount = 0,
    this.longestStreakSeconds = 0,
    this.focusScore,
    this.status = SessionStatus.active,
    this.note,
  });

  /// Focused time F_t = T − D (never below 0).
  int get focusedSeconds {
    final f = activeSeconds - distractionSeconds;
    return f < 0 ? 0 : f;
  }

  bool get isActive => status == SessionStatus.active;

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'subject_id': subjectId,
      'goal': goal,
      'planned_seconds': plannedSeconds,
      'started_at': startedAt.millisecondsSinceEpoch,
      'ended_at': endedAt?.millisecondsSinceEpoch,
      'paused_seconds': pausedSeconds,
      'active_seconds': activeSeconds,
      'distraction_seconds': distractionSeconds,
      'interruption_count': interruptionCount,
      'longest_streak_seconds': longestStreakSeconds,
      'focus_score': focusScore,
      'status': status.dbValue,
      'note': note,
    };
  }

  factory FocusSession.fromMap(Map<String, Object?> map) {
    final ended = map['ended_at'] as int?;
    return FocusSession(
      id: map['id'] as int?,
      userId: map['user_id'] as String,
      subjectId: map['subject_id'] as int,
      goal: map['goal'] as String?,
      plannedSeconds: map['planned_seconds'] as int,
      startedAt: DateTime.fromMillisecondsSinceEpoch(map['started_at'] as int),
      endedAt: ended == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(ended),
      pausedSeconds: map['paused_seconds'] as int,
      activeSeconds: map['active_seconds'] as int,
      distractionSeconds: map['distraction_seconds'] as int,
      interruptionCount: map['interruption_count'] as int,
      longestStreakSeconds: map['longest_streak_seconds'] as int,
      focusScore: map['focus_score'] as int?,
      status: SessionStatus.fromDb(map['status'] as String),
      note: map['note'] as String?,
    );
  }

  /// Returns a copy with some fields changed. Used while a session runs
  /// (updating T, D, N, L) and when it finishes (endedAt, score, status).
  FocusSession copyWith({
    int? id,
    String? goal,
    DateTime? endedAt,
    int? pausedSeconds,
    int? activeSeconds,
    int? distractionSeconds,
    int? interruptionCount,
    int? longestStreakSeconds,
    int? focusScore,
    SessionStatus? status,
    String? note,
  }) {
    return FocusSession(
      id: id ?? this.id,
      userId: userId,
      subjectId: subjectId,
      goal: goal ?? this.goal,
      plannedSeconds: plannedSeconds,
      startedAt: startedAt,
      endedAt: endedAt ?? this.endedAt,
      pausedSeconds: pausedSeconds ?? this.pausedSeconds,
      activeSeconds: activeSeconds ?? this.activeSeconds,
      distractionSeconds: distractionSeconds ?? this.distractionSeconds,
      interruptionCount: interruptionCount ?? this.interruptionCount,
      longestStreakSeconds: longestStreakSeconds ?? this.longestStreakSeconds,
      focusScore: focusScore ?? this.focusScore,
      status: status ?? this.status,
      note: note ?? this.note,
    );
  }
}
