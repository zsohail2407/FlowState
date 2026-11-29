/// One time the user left the app for 3 s or more during a session.
/// One row in the `interruptions` table.
class Interruption {
  final int? id; // null until saved
  final int sessionId;
  final DateTime leftAt;
  final DateTime? returnedAt; // null while the user is still away
  final int durationSeconds;
  final String? appName; // only filled with Android Usage Access (Could-have)

  const Interruption({
    this.id,
    required this.sessionId,
    required this.leftAt,
    this.returnedAt,
    this.durationSeconds = 0,
    this.appName,
  });

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'session_id': sessionId,
      'left_at': leftAt.millisecondsSinceEpoch,
      'returned_at': returnedAt?.millisecondsSinceEpoch,
      'duration_seconds': durationSeconds,
      'app_name': appName,
    };
  }

  factory Interruption.fromMap(Map<String, Object?> map) {
    final returned = map['returned_at'] as int?;
    return Interruption(
      id: map['id'] as int?,
      sessionId: map['session_id'] as int,
      leftAt: DateTime.fromMillisecondsSinceEpoch(map['left_at'] as int),
      returnedAt: returned == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(returned),
      durationSeconds: map['duration_seconds'] as int,
      appName: map['app_name'] as String?,
    );
  }

  /// Used when the user comes back: fills in the return time and duration.
  Interruption copyWith({int? id, DateTime? returnedAt, int? durationSeconds}) {
    return Interruption(
      id: id ?? this.id,
      sessionId: sessionId,
      leftAt: leftAt,
      returnedAt: returnedAt ?? this.returnedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      appName: appName,
    );
  }
}
