import 'package:consis/logic/personal_record.dart';
import 'package:consis/models/set_entry.dart';
import 'package:consis/models/workout_session.dart';
import 'package:flutter_test/flutter_test.dart';

SetEntryWithDate at(
  DateTime date,
  double weight,
  int reps, {
  int index = 1,
  DateTime? createdAt,
}) {
  return SetEntryWithDate(
    entry: SetEntry(
      id: index,
      sessionId: index,
      setIndex: index,
      weightKg: weight,
      reps: reps,
    ),
    date: date,
    createdAt: createdAt,
  );
}

void main() {
  group('deteksi PR', () {
    test('set pertama adalah PR baseline', () {
      final List<SetPerformance> result = analyzePerformance(<SetEntryWithDate>[
        at(DateTime(2026, 12, 1), 120, 5),
      ]);

      expect(result.single.isPr, isTrue);
      expect(result.single.oneRepMax, 140);
    });

    test('120 → 125 adalah PR', () {
      final List<SetPerformance> result = analyzePerformance(<SetEntryWithDate>[
        at(DateTime(2026, 12, 1), 120, 5),
        at(DateTime(2026, 12, 2), 125, 5),
      ]);

      expect(result.map((item) => item.isPr), <bool>[true, true]);
    });

    test('120 → 118 bukan PR', () {
      final List<SetPerformance> result = analyzePerformance(<SetEntryWithDate>[
        at(DateTime(2026, 12, 1), 120, 5),
        at(DateTime(2026, 12, 2), 118, 5),
      ]);

      expect(result.map((item) => item.isPr), <bool>[true, false]);
    });

    test('120 → 120 (seri) bukan PR', () {
      final List<SetPerformance> result = analyzePerformance(<SetEntryWithDate>[
        at(DateTime(2026, 12, 1), 120, 5),
        at(DateTime(2026, 12, 2), 120, 5),
      ]);

      expect(result.last.isPr, isFalse);
      expect(isPersonalRecord(140, 140), isFalse);
      expect(isPersonalRecord(140.1, 140), isTrue);
    });

    test('PR gerakan lain tidak memengaruhi analisis gerakan ini', () {
      final List<SetPerformance> bench = analyzePerformance(
        <SetEntryWithDate>[
          at(DateTime(2026, 12, 1), 100, 5),
        ],
      );
      final List<SetPerformance> squat = analyzePerformance(
        <SetEntryWithDate>[
          at(DateTime(2026, 12, 2), 200, 5),
        ],
      );

      expect(bench.single.isPr, isTrue);
      expect(squat.single.isPr, isTrue);
      expect(bench.single.oneRepMax, 116.7);
    });

    test('urutan tanggal → created_at → set_index deterministik', () {
      final List<SetPerformance> result = analyzePerformance(<SetEntryWithDate>[
        at(
          DateTime(2026, 12, 2),
          130,
          5,
          index: 3,
          createdAt: DateTime(2026, 12, 2, 12),
        ),
        at(
          DateTime(2026, 12, 1),
          100,
          5,
          index: 1,
          createdAt: DateTime(2026, 12, 1, 12),
        ),
        at(
          DateTime(2026, 12, 2),
          125,
          5,
          index: 2,
          createdAt: DateTime(2026, 12, 2, 8),
        ),
      ]);

      expect(result.map((item) => item.weightKg), <double>[100, 125, 130]);
      expect(result.last.isPr, isTrue);
    });

    test('PR per sesi: sesi berikutnya hanya PR bila lebih tinggi', () {
      WorkoutSession session(int id, DateTime date, List<SetEntry> sets) {
        return WorkoutSession(
          id: id,
          exerciseId: 1,
          date: date,
          sets: sets,
          createdAt: date,
        );
      }

      final List<SessionPerformance> result = analyzeSessions(<WorkoutSession>[
        session(1, DateTime(2026, 12, 1), <SetEntry>[
          const SetEntry(setIndex: 1, weightKg: 120, reps: 5),
        ]),
        session(2, DateTime(2026, 12, 2), <SetEntry>[
          const SetEntry(setIndex: 1, weightKg: 118, reps: 5),
        ]),
        session(3, DateTime(2026, 12, 3), <SetEntry>[
          const SetEntry(setIndex: 1, weightKg: 125, reps: 5),
        ]),
      ]);

      expect(result.map((item) => item.hasPr), <bool>[true, false, true]);
      expect(result.map((item) => item.best1RM), <double>[140, 137.7, 145.8]);
      expect(result.last.bestSet.weightKg, 125);
    });

    test('bestOneRepMax dan prTimeline memakai aturan strict', () {
      final List<SetEntryWithDate> sets = <SetEntryWithDate>[
        at(DateTime(2026, 12, 1), 120, 5),
        at(DateTime(2026, 12, 2), 118, 5),
        at(DateTime(2026, 12, 3), 125, 5),
      ];

      expect(bestOneRepMax(sets), 145.8);
      expect(prTimeline(sets).map((item) => item.weightKg), <double>[120, 125]);
    });
  });
}
