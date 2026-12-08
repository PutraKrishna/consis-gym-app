import 'package:consis/core/app_theme.dart';
import 'package:consis/models/exercise.dart';
import 'package:consis/models/set_entry.dart';
import 'package:consis/models/workout_session.dart';
import 'package:consis/screens/exercise_history_screen.dart';
import 'package:consis/screens/exercise_list_screen.dart';
import 'package:consis/screens/home_screen.dart';
import 'package:consis/screens/rest_timer_screen.dart';
import 'package:consis/screens/session_form_screen.dart';
import 'package:consis/services/session_repository.dart';
import 'package:consis/state/exercise_controller.dart';
import 'package:consis/state/home_controller.dart';
import 'package:consis/state/profile_controller.dart';
import 'package:consis/state/theme_controller.dart';
import 'package:consis/state/rest_timer_controller.dart';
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

WorkoutSession benchSession(int id, DateTime date, double weight, int reps) {
  return WorkoutSession(
    id: id,
    exerciseId: 1,
    date: date,
    createdAt: date,
    sets: <SetEntry>[
      SetEntry(
        id: id,
        sessionId: id,
        setIndex: 1,
        weightKg: weight,
        reps: reps,
      ),
      SetEntry(
        id: id + 100,
        sessionId: id,
        setIndex: 2,
        weightKg: weight,
        reps: reps - 2,
      ),
    ],
  );
}

List<SessionWithExercise> get sampleSessions => <SessionWithExercise>[
  SessionWithExercise(
    session: benchSession(1, DateTime.now().subtract(const Duration(days: 3)), 100, 10),
    exerciseName: 'Bench Press',
    muscleGroup: 'Dada',
  ),
  SessionWithExercise(
    session: benchSession(2, DateTime.now().subtract(const Duration(days: 1)), 105, 5),
    exerciseName: 'Bench Press',
    muscleGroup: 'Dada',
  ),
];

Widget wrapApp({
  required Widget child,
  bool light = false,
  double textScale = 1.3,
}) {
  final ExerciseController exercises = ExerciseController(
    exerciseRepository: FakeExerciseRepository(exercises: <Exercise>[bench]),
    sessionRepository: FakeSessionRepository(sessions: sampleSessions),
  );
  final HomeController home = HomeController(
    exerciseRepository: FakeExerciseRepository(exercises: <Exercise>[bench]),
    sessionRepository: FakeSessionRepository(sessions: sampleSessions),
  );
  final SessionController sessions = SessionController(
    repository: FakeSessionRepository(sessions: sampleSessions),
  );
  final RestTimerController timer = RestTimerController();
  addTearDown(timer.dispose);

  return MaterialApp(
    theme: light ? AppTheme.light : AppTheme.dark,
    builder: (BuildContext context, Widget? widget) {
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: widget!,
      );
    },
    home: MultiProvider(
      providers: [
        ChangeNotifierProvider<ExerciseController>.value(value: exercises),
        ChangeNotifierProvider<HomeController>.value(value: home),
        ChangeNotifierProvider<SessionController>.value(value: sessions),
        ChangeNotifierProvider<RestTimerController>.value(value: timer),
        ChangeNotifierProvider<ProfileController>.value(
          value: ProfileController(store: MemoryProfileStore()),
        ),
        ChangeNotifierProvider<ThemeController>(
          create: (_) => ThemeController(store: MemoryThemeStore()),
        ),
      ],
      child: child,
    ),
  );
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID', null));

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  Future<void> pumpAt(WidgetTester tester, Widget child, {bool light = false}) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(wrapApp(child: child, light: light));
    await tester.pumpAndSettle();
  }

  testWidgets('Beranda dark aman di text scale 1.3', (tester) async {
    await pumpAt(
      tester,
      HomeScreen(onOpenExercises: () {}, onOpenTimer: () {}),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Halo, Putra'), findsOneWidget);
  });

  testWidgets('Beranda light aman di text scale 1.3', (tester) async {
    await pumpAt(
      tester,
      HomeScreen(onOpenExercises: () {}, onOpenTimer: () {}),
      light: true,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Daftar gerakan aman di text scale 1.3', (tester) async {
    await pumpAt(tester, const ExerciseListScreen());
    expect(tester.takeException(), isNull);
    expect(find.text('Bench Press'), findsOneWidget);
  });

  testWidgets('Riwayat + grafik aman di text scale 1.3', (tester) async {
    await pumpAt(tester, ExerciseHistoryScreen(exercise: bench));
    expect(tester.takeException(), isNull);
    expect(find.text('Perkembangan 1RM'), findsOneWidget);
  });

  testWidgets('Form sesi aman di text scale 1.3', (tester) async {
    await pumpAt(tester, SessionFormScreen(exercise: bench));
    expect(tester.takeException(), isNull);
    expect(find.text('Simpan Sesi'), findsOneWidget);
  });

  testWidgets('Timer aman di text scale 1.3', (tester) async {
    await pumpAt(tester, const RestTimerScreen(showBack: true));
    expect(tester.takeException(), isNull);
    expect(find.text('01:30'), findsOneWidget);
  });
}
