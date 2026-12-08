import 'package:consis/core/app_theme.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:consis/models/exercise.dart';
import 'package:consis/models/set_entry.dart';
import 'package:consis/models/workout_session.dart';
import 'package:consis/screens/exercise_history_screen.dart';
import 'package:consis/services/session_repository.dart';
import 'package:consis/state/exercise_controller.dart';
import 'package:consis/state/session_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'support/fakes.dart';

final Exercise bench = Exercise(
  id: 1,
  name: 'Bench Press',
  muscleGroup: 'Dada',
  createdAt: DateTime(2026, 12, 1),
);

WorkoutSession session(int id, DateTime date, double weight, int reps, {String? note}) {
  return WorkoutSession(
    id: id,
    exerciseId: 1,
    date: date,
    note: note,
    createdAt: date,
    sets: <SetEntry>[
      SetEntry(
        id: id,
        sessionId: id,
        setIndex: 1,
        weightKg: weight,
        reps: reps,
      ),
    ],
  );
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID', null));

  testWidgets('riwayat menampilkan 1RM terbaik, grafik, PR dan sesi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final List<SessionWithExercise> data = <SessionWithExercise>[
      SessionWithExercise(
        session: session(1, DateTime(2026, 12, 1), 100, 10),
        exerciseName: 'Bench Press',
        muscleGroup: 'Dada',
      ),
      SessionWithExercise(
        session: session(2, DateTime(2026, 12, 8), 105, 5, note: 'Fokus tempo lambat, RPE 8'),
        exerciseName: 'Bench Press',
        muscleGroup: 'Dada',
      ),
    ];
    final SessionController sessions = SessionController(
      repository: FakeSessionRepository(sessions: data),
    );
    final ExerciseController exercises = ExerciseController(
      exerciseRepository: FakeExerciseRepository(exercises: <Exercise>[bench]),
      sessionRepository: FakeSessionRepository(sessions: data),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider<SessionController>.value(value: sessions),
            ChangeNotifierProvider<ExerciseController>.value(value: exercises),
          ],
          child: ExerciseHistoryScreen(exercise: bench),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bench Press'), findsWidgets);
    expect(find.text('1RM TERBAIK'), findsOneWidget);
    expect(find.text('133,3 kg'), findsWidgets);
    expect(find.text('Perkembangan 1RM'), findsOneWidget);
    expect(find.text('Lihat data'), findsOneWidget);
    expect(find.text('Rekor terbaru'), findsOneWidget);
    expect(find.text('Fokus tempo lambat, RPE 8'), findsOneWidget);
    expect(find.byType(LineChart), findsOneWidget);

    await tester.tap(find.text('Lihat data'));
    await tester.pumpAndSettle();
    expect(find.text('Data 1RM'), findsOneWidget);
    expect(find.text('SET TERBAIK'), findsOneWidget);
  });

  testWidgets('riwayat kosong menampilkan CTA catat sesi', (tester) async {
    tester.view.physicalSize = const Size(420, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final SessionController sessions = SessionController(
      repository: FakeSessionRepository(),
    );
    final ExerciseController exercises = ExerciseController(
      exerciseRepository: FakeExerciseRepository(exercises: <Exercise>[bench]),
      sessionRepository: FakeSessionRepository(),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider<SessionController>.value(value: sessions),
            ChangeNotifierProvider<ExerciseController>.value(value: exercises),
          ],
          child: ExerciseHistoryScreen(exercise: bench),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada sesi'), findsOneWidget);
    expect(find.text('Catat sesi'), findsOneWidget);
  });
}
