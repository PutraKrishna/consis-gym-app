/// One working set of an exercise, e.g. 100 kg × 10.
///
/// Deliberately "dumb": 1RM and PR are never stored here, they are derived in
/// `lib/logic/` from raw sets so edits and deletes can never leave stale PRs.
class SetEntry {
  const SetEntry({
    this.id,
    this.sessionId,
    required this.setIndex,
    required this.weightKg,
    required this.reps,
  });

  final int? id;
  final int? sessionId;

  /// 1-based position inside the session.
  final int setIndex;

  final double weightKg;
  final int reps;

  factory SetEntry.fromMap(Map<String, Object?> map) {
    return SetEntry(
      id: map['id'] as int?,
      sessionId: map['session_id'] as int?,
      setIndex: map['set_index'] as int? ?? 1,
      weightKg: (map['weight_kg'] as num?)?.toDouble() ?? 0,
      reps: map['reps'] as int? ?? 0,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'session_id': sessionId,
      'set_index': setIndex,
      'weight_kg': weightKg,
      'reps': reps,
    };
  }

  SetEntry copyWith({
    int? id,
    int? sessionId,
    int? setIndex,
    double? weightKg,
    int? reps,
  }) {
    return SetEntry(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      setIndex: setIndex ?? this.setIndex,
      weightKg: weightKg ?? this.weightKg,
      reps: reps ?? this.reps,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SetEntry &&
        other.id == id &&
        other.sessionId == sessionId &&
        other.setIndex == setIndex &&
        other.weightKg == weightKg &&
        other.reps == reps;
  }

  @override
  int get hashCode => Object.hash(id, sessionId, setIndex, weightKg, reps);

  @override
  String toString() =>
      'SetEntry(#$setIndex, ${weightKg}kg x $reps, session: $sessionId)';
}
