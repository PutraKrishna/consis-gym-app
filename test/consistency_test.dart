import 'package:consis/core/app_theme.dart';
import 'package:consis/logic/stats.dart';
import 'package:consis/models/set_entry.dart';
import 'package:consis/widgets/consistency_heatmap.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

StatSession statSession(DateTime date, int setCount) {
  return StatSession(
    date: date,
    sets: <SetEntry>[
      for (int i = 1; i <= setCount; i++)
        SetEntry(setIndex: i, weightKg: 100, reps: 5),
    ],
  );
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID', null));

  test('heatmap selalu 84 hari dan mengagregasi set per hari', () {
    final ConsistencyData data = buildConsistency(
      <StatSession>[
        statSession(DateTime(2026, 9, 21), 3),
        statSession(DateTime(2026, 12, 7), 2),
        statSession(DateTime(2026, 12, 7), 3),
        statSession(DateTime(2026, 12, 8), 12),
        statSession(DateTime(2026, 12, 9), 15),
        statSession(DateTime(2026, 8, 1), 10), // di luar rentang
      ],
      now: DateTime(2026, 12, 9),
    );

    expect(data.days.length, 84);
    expect(data.start, DateTime(2026, 9, 21));
    expect(data.end, DateTime(2026, 12, 13));
    expect(data.activeDays, 4);
    expect(data.totalSets, 35);
    expect(data.totalSessions, 5);

    final ConsistencyDay dec7 = data.days.firstWhere(
      (day) => day.date == DateTime(2026, 12, 7),
    );
    expect(dec7.sessions, 2);
    expect(dec7.sets, 5);
    expect(dec7.level, 2);

    expect(
      data.days.firstWhere((day) => day.date == DateTime(2026, 9, 21)).level,
      1,
    );
    expect(
      data.days.firstWhere((day) => day.date == DateTime(2026, 12, 8)).level,
      3,
    );
    expect(
      data.days.firstWhere((day) => day.date == DateTime(2026, 12, 9)).level,
      4,
    );
    expect(
      data.days.firstWhere((day) => day.date == DateTime(2026, 12, 10)).level,
      0,
    );
  });

  test('52 minggu menghasilkan 364 hari dan mulai 15 Des 2025', () {
    final ConsistencyData data = buildConsistency(
      const <StatSession>[],
      now: DateTime(2026, 12, 9),
      weeks: 52,
    );
    expect(data.days.length, 364);
    expect(data.start, DateTime(2025, 12, 15));
    expect(data.end, DateTime(2026, 12, 13));
    expect(data.activeDays, 0);
  });

  testWidgets('widget heatmap menampilkan grid, ringkasan dan legenda', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final ConsistencyData data = buildConsistency(
      <StatSession>[
        statSession(DateTime(2026, 12, 7), 3),
        statSession(DateTime(2026, 12, 8), 12),
      ],
      now: DateTime(2026, 12, 9),
      weeks: 52,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: ConsistencyHeatmap(data: data),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('consistency-2025-12-15')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('consistency-2026-12-13')),
      findsOneWidget,
    );
    expect(find.text('2 hari · 15 set'), findsOneWidget);
    expect(find.text('Sep'), findsOneWidget);
    expect(find.text('Okt'), findsOneWidget);
    expect(find.text('Sen'), findsOneWidget);
    expect(find.text('Min'), findsOneWidget);
    expect(find.text('Sedikit'), findsOneWidget);
    expect(find.text('Banyak'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final SingleChildScrollView scroll = tester.widget<SingleChildScrollView>(
      find.byType(SingleChildScrollView),
    );
    expect(scroll.controller!.offset, greaterThan(0),
        reason: 'mulai dari minggu terbaru di kanan');
  });
}
