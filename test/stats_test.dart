import 'package:consis/core/formatters.dart';
import 'package:consis/logic/stats.dart';
import 'package:consis/models/set_entry.dart';
import 'package:consis/models/workout_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

WorkoutSession session(int id, DateTime date, List<SetEntry> sets) {
  return WorkoutSession(
    id: id,
    exerciseId: 1,
    date: date,
    sets: sets,
    createdAt: date,
  );
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID', null));

  group('stats', () {
    test('volume 100×10 + 80×8 = 1.640 kg', () {
      expect(
        sessionVolume(const <SetEntry>[
          SetEntry(setIndex: 1, weightKg: 100, reps: 10),
          SetEntry(setIndex: 2, weightKg: 80, reps: 8),
        ]),
        1640,
      );
    });

    test('ringkasan mingguan menghitung volume, delta, sesi, set, PR', () {
      final DateTime now = DateTime(2026, 12, 9); // Rabu
      final WeeklyStats stats = computeWeeklyStats(<StatSession>[
        StatSession(
          date: DateTime(2026, 12, 7), // Senin minggu ini
          sets: const <SetEntry>[
            SetEntry(setIndex: 1, weightKg: 100, reps: 10),
          ],
          hasPr: true,
        ),
        StatSession(
          date: DateTime(2026, 12, 8),
          sets: const <SetEntry>[
            SetEntry(setIndex: 1, weightKg: 50, reps: 10),
          ],
        ),
        StatSession(
          date: DateTime(2026, 12, 1), // minggu lalu
          sets: const <SetEntry>[
            SetEntry(setIndex: 1, weightKg: 100, reps: 10),
          ],
        ),
      ], now: now);

      expect(stats.volume, 1500);
      expect(stats.previousVolume, 1000);
      expect(stats.sessions, 2);
      expect(stats.sets, 2);
      expect(stats.prs, 1);
      expect(stats.deltaPercent, 50);
      expect(stats.dailyVolume.length, 7);
      expect(stats.dailyVolume.first, 1000);
      expect(stats.dailyVolume[1], 500);
      expect(stats.elapsedDays, 3);
      expect(stats.elapsedDailyVolume, <double>[1000, 500, 0]);
    });

    test('sparkline hanya memakai hari yang sudah terjadi', () {
      final DateTime sunday = DateTime(2026, 12, 13);
      final WeeklyStats stats = computeWeeklyStats(
        <StatSession>[
          StatSession(
            date: DateTime(2026, 12, 13),
            sets: const <SetEntry>[
              SetEntry(setIndex: 1, weightKg: 100, reps: 5),
            ],
          ),
        ],
        now: sunday,
      );
      expect(stats.elapsedDays, 7);
      expect(stats.elapsedDailyVolume, <double>[0, 0, 0, 0, 0, 0, 500]);

      final WeeklyStats monday = computeWeeklyStats(
        const <StatSession>[],
        now: DateTime(2026, 12, 7),
      );
      expect(monday.elapsedDays, 1);
      expect(monday.elapsedDailyVolume, <double>[0]);
    });

    test('tanpa sesi minggu lalu delta null dan empty true', () {
      final WeeklyStats stats = computeWeeklyStats(
        const <StatSession>[],
        now: DateTime(2026, 12, 9),
      );
      expect(stats.isEmpty, isTrue);
      expect(stats.deltaPercent, isNull);
      expect(Formatters.signedPercent(stats.deltaPercent), '—');
    });

    test('titik grafik dari tanggal acak terurut kronologis', () {
      final List<WorkoutSession> sessions = <WorkoutSession>[
        session(3, DateTime(2026, 12, 9), const <SetEntry>[
          SetEntry(setIndex: 1, weightKg: 105, reps: 5),
        ]),
        session(1, DateTime(2026, 12, 1), const <SetEntry>[
          SetEntry(setIndex: 1, weightKg: 100, reps: 10),
        ]),
        session(2, DateTime(2026, 12, 5), const <SetEntry>[
          SetEntry(setIndex: 1, weightKg: 100, reps: 8),
        ]),
      ];

      final List<ChartPoint> points = buildChartPoints(sessions);
      expect(points.map((point) => point.date), <DateTime>[
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 5),
        DateTime(2026, 12, 9),
      ]);
      expect(points.map((point) => point.oneRepMax), <double>[133.3, 126.7, 122.5]);
      expect(points.map((point) => point.isPr), <bool>[true, false, false]);
      expect(points.length, 3);
    });

    test('filter range membuang titik lama', () {
      final List<ChartPoint> points = <ChartPoint>[
        ChartPoint(date: DateTime(2026, 1, 1), oneRepMax: 100, isPr: true),
        ChartPoint(date: DateTime(2026, 11, 20), oneRepMax: 120, isPr: true),
      ];
      final List<ChartPoint> lastMonth = filterChartPoints(
        points,
        ChartRange.oneMonth,
        now: DateTime(2026, 12, 8),
      );
      expect(lastMonth.length, 1);
      expect(lastMonth.single.oneRepMax, 120);
    });

    test('formatter angka dan tanggal Indonesia', () {
      expect(Formatters.oneDecimal(133.3), '133,3');
      expect(Formatters.weight(80), '80,0 kg');
      expect(Formatters.integer(12480), '12.480');
      expect(Formatters.volume(12480), '12.480 kg');
      expect(Formatters.volume(184000), '184,0 t');
      expect(Formatters.dateLong(DateTime(2026, 12, 8)), 'Selasa, 8 Des 2026');
      expect(
        Formatters.relativeDate(DateTime(2026, 12, 6), now: DateTime(2026, 12, 8)),
        '2 hari lalu',
      );
      expect(Formatters.clock(90), '01:30');
      expect(Formatters.signedPercent(18.4), '+18%');
    });
  });
}
