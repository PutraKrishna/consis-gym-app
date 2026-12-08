import 'date_only.dart';
import 'set_entry.dart';

/// One training session for a single exercise on a single date.
///
/// [sets] is filled by the repository when reading history; it is empty for a
/// freshly constructed session.
class WorkoutSession {
  const WorkoutSession({
    this.id,
    required this.exerciseId,
    required this.date,
    this.note,
    this.sets = const <SetEntry>[],
    required this.createdAt,
  });

  final int? id;
  final int exerciseId;

  /// Date only (no time component); stored as `yyyy-MM-dd`.
  final DateTime date;
  final String? note;
  final List<SetEntry> sets;
  final DateTime createdAt;

  factory WorkoutSession.fromMap(
    Map<String, Object?> map, {
    List<SetEntry> sets = const <SetEntry>[],
  }) {
    return WorkoutSession(
      id: map['id'] as int?,
      exerciseId: map['exercise_id'] as int? ?? 0,
      date: parseDateOnly(map['date'] as String? ?? '1970-01-01'),
      note: map['note'] as String?,
      sets: sets,
      createdAt: parseTimestamp(
        map['created_at'] as String? ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'exercise_id': exerciseId,
      'date': formatDateOnly(date),
      'note': note,
      'created_at': formatTimestamp(createdAt),
    };
  }

  WorkoutSession copyWith({
    int? id,
    int? exerciseId,
    DateTime? date,
    String? note,
    List<SetEntry>? sets,
    DateTime? createdAt,
  }) {
    return WorkoutSession(
      id: id ?? this.id,
      exerciseId: exerciseId ?? this.exerciseId,
      date: date ?? this.date,
      note: note ?? this.note,
      sets: sets ?? this.sets,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Sum of weight × reps over every set.
  double get volume =>
      sets.fold<double>(0, (sum, set) => sum + set.weightKg * set.reps);

  @override
  bool operator ==(Object other) {
    if (other is! WorkoutSession) return false;
    if (other.id != id ||
        other.exerciseId != exerciseId ||
        other.date != date ||
        other.note != note ||
        other.createdAt != createdAt ||
        other.sets.length != sets.length) {
      return false;
    }
    for (int i = 0; i < sets.length; i++) {
      if (other.sets[i] != sets[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(id, exerciseId, date, note, createdAt);

  @override
  String toString() =>
      'WorkoutSession(id: $id, exercise: $exerciseId, date: $date, '
      'sets: ${sets.length})';
}
