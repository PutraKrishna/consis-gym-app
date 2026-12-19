import 'package:consis/models/set_entry.dart';
import 'package:consis/models/workout_session.dart';
import 'package:consis/services/session_repository.dart';
import 'package:consis/state/session_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemorySessionRepository implements SessionRepository {
  _MemorySessionRepository(List<WorkoutSession> sessions)
    : _sessions = List<WorkoutSession>.of(sessions);

  final List<WorkoutSession> _sessions;
  int _nextId = 100;

  @override
  Future<List<SessionWithExercise>> getAll() async {
    return _sessions
        .map(
          (WorkoutSession session) => SessionWithExercise(
            session: session,
            exerciseName: 'Bench Press',
            muscleGroup: 'Dada',
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<List<WorkoutSession>> getForExercise(int exerciseId) async {
    final List<WorkoutSession> list = _sessions
        .where((WorkoutSession session) => session.exerciseId == exerciseId)
        .toList();
    list.sort((WorkoutSession a, WorkoutSession b) {
      final int byDate = a.date.compareTo(b.date);
      if (byDate != 0) return byDate;
      return a.createdAt.compareTo(b.createdAt);
    });
    return list;
  }

  @override
  Future<WorkoutSession?> getById(int sessionId) async {
    for (final WorkoutSession session in _sessions) {
      if (session.id == sessionId) return session;
    }
    return null;
  }

  @override
  Future<WorkoutSession> save(WorkoutSession session) async {
    final int id = session.id ?? _nextId++;
    final List<SetEntry> sets = <SetEntry>[
      for (int i = 0; i < session.sets.length; i++)
        session.sets[i].copyWith(id: i + 1, sessionId: id, setIndex: i + 1),
    ];
    final WorkoutSession saved = session.copyWith(id: id, sets: sets);
    final int index = _sessions.indexWhere(
      (WorkoutSession item) => item.id == session.id,
    );
    if (index >= 0) {
      _sessions[index] = saved;
    } else {
      _sessions.add(saved);
    }
    return saved;
  }

  @override
  Future<void> delete(int sessionId) async {
    _sessions.removeWhere((WorkoutSession session) => session.id == sessionId);
  }

  @override
  Future<WorkoutSession?> latestForExercise(int exerciseId) async {
    final List<WorkoutSession> list = await getForExercise(exerciseId);
    return list.isEmpty ? null : list.last;
  }
}

WorkoutSession _session(
  int id,
  DateTime date,
  double weight,
  int reps, {
  int hour = 9,
}) {
  final DateTime createdAt = DateTime(
    date.year,
    date.month,
    date.day,
    hour,
  );
  return WorkoutSession(
    id: id,
    exerciseId: 1,
    date: date,
    createdAt: createdAt,
    sets: <SetEntry>[
      SetEntry(
        id: id * 10,
        sessionId: id,
        setIndex: 1,
        weightKg: weight,
        reps: reps,
      ),
    ],
  );
}

void main() {
  test('bestBeforeSession hanya menghitung sesi sebelum posisi kronologis', () async {
    final _MemorySessionRepository repo = _MemorySessionRepository(
      <WorkoutSession>[
        _session(1, DateTime(2026, 12, 9), 70, 5), // 81,7
        _session(2, DateTime(2026, 12, 19), 80, 5), // 93,3
      ],
    );
    final SessionController controller = SessionController(repository: repo);

    expect(
      await controller.bestBeforeSession(
        exerciseId: 1,
        date: DateTime(2026, 12, 16),
        createdAt: DateTime(2026, 12, 19, 23),
      ),
      81.7,
    );
    expect(
      await controller.bestBeforeSession(
        exerciseId: 1,
        date: DateTime(2026, 12, 19),
        createdAt: DateTime(2026, 12, 19, 23),
      ),
      93.3,
    );
    expect(
      await controller.bestBeforeSession(
        exerciseId: 1,
        date: DateTime(2026, 12, 19),
        createdAt: DateTime(2026, 12, 19, 9),
        excludeSessionId: 2,
      ),
      81.7,
    );
    expect(
      await controller.bestBeforeSession(
        exerciseId: 1,
        date: DateTime(2026, 12, 9),
        createdAt: DateTime(2026, 12, 9, 8),
      ),
      isNull,
    );
  });

  test('save melaporkan PR kronologis untuk sesi backdate', () async {
    final _MemorySessionRepository repo = _MemorySessionRepository(
      <WorkoutSession>[
        _session(1, DateTime(2026, 12, 9), 70, 5), // 81,7
        _session(2, DateTime(2026, 12, 19), 80, 5), // 93,3
      ],
    );
    final SessionController controller = SessionController(repository: repo);

    final SessionSaveResult backdatePr = await controller.save(
      WorkoutSession(
        exerciseId: 1,
        date: DateTime(2026, 12, 16),
        createdAt: DateTime(2026, 12, 19, 23),
        sets: const <SetEntry>[
          SetEntry(setIndex: 1, weightKg: 75, reps: 5), // 87,5
        ],
      ),
    );
    expect(backdatePr.prImproved, isTrue);
    expect(backdatePr.bestOneRepMax, 87.5);

    final SessionSaveResult tie = await controller.save(
      WorkoutSession(
        exerciseId: 1,
        date: DateTime(2026, 12, 15),
        createdAt: DateTime(2026, 12, 19, 23, 5),
        sets: const <SetEntry>[
          SetEntry(setIndex: 1, weightKg: 70, reps: 5), // 81,7, seri
        ],
      ),
    );
    expect(tie.prImproved, isFalse);
  });
}
