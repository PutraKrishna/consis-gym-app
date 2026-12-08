import 'date_only.dart';

/// A gym movement the user tracks, e.g. Bench Press / Dada.
///
/// Names are unique case-insensitively in the database; the repository is
/// responsible for surfacing the duplicate as a typed exception.
class Exercise {
  const Exercise({
    this.id,
    required this.name,
    required this.muscleGroup,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final String muscleGroup;
  final DateTime createdAt;

  factory Exercise.fromMap(Map<String, Object?> map) {
    return Exercise(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      muscleGroup: map['muscle_group'] as String? ?? '',
      createdAt: parseTimestamp(
        map['created_at'] as String? ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'name': name,
      'muscle_group': muscleGroup,
      'created_at': formatTimestamp(createdAt),
    };
  }

  Exercise copyWith({
    int? id,
    String? name,
    String? muscleGroup,
    DateTime? createdAt,
  }) {
    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Exercise &&
        other.id == id &&
        other.name == name &&
        other.muscleGroup == muscleGroup &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(id, name, muscleGroup, createdAt);

  @override
  String toString() => 'Exercise(id: $id, name: $name, group: $muscleGroup)';
}
