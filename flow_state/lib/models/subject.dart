/// A study subject, e.g. "Database Systems". One row in the `subjects` table.
class Subject {
  final int? id; // null until saved to the database
  final String userId; // Firebase user id
  final String name;
  final int
  color; // ARGB value, e.g. 0xFF4FD1C5. Use Color(subject.color) in UI.
  final int sortOrder;
  final DateTime createdAt;

  const Subject({
    this.id,
    required this.userId,
    required this.name,
    required this.color,
    this.sortOrder = 0,
    required this.createdAt,
  });

  /// Converts to a row for sqflite. `id` is left out when null so SQLite
  /// creates it (AUTOINCREMENT).
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'name': name,
      'color': color,
      'sort_order': sortOrder,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  /// Builds a Subject from a row returned by sqflite.
  factory Subject.fromMap(Map<String, Object?> map) {
    return Subject(
      id: map['id'] as int?,
      userId: map['user_id'] as String,
      name: map['name'] as String,
      color: map['color'] as int,
      sortOrder: map['sort_order'] as int,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }

  /// Returns a copy with some fields changed (used when editing or reordering).
  Subject copyWith({int? id, String? name, int? color, int? sortOrder}) {
    return Subject(
      id: id ?? this.id,
      userId: userId,
      name: name ?? this.name,
      color: color ?? this.color,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt,
    );
  }
}
