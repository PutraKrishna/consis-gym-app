import 'dart:async';

import 'package:consis/core/app_theme.dart';
import 'package:consis/screens/home_screen.dart';
import 'package:consis/state/exercise_controller.dart';
import 'package:consis/state/home_controller.dart';
import 'package:consis/state/profile_controller.dart';
import 'package:consis/state/theme_controller.dart';
import 'package:consis/models/user_profile.dart';
import 'package:consis/widgets/error_state.dart';
import 'package:consis/widgets/skeleton.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'support/fakes.dart';

Widget wrapHome(HomeController home, ExerciseController exercises, {ProfileController? profile}) {
  return MaterialApp(
    theme: AppTheme.dark,
    home: MultiProvider(
      providers: [
        ChangeNotifierProvider<HomeController>.value(value: home),
        ChangeNotifierProvider<ExerciseController>.value(value: exercises),
        ChangeNotifierProvider<ProfileController>.value(
          value: profile ?? ProfileController(store: MemoryProfileStore()),
        ),
        ChangeNotifierProvider<ThemeController>(
          create: (_) => ThemeController(store: MemoryThemeStore()),
        ),
      ],
      child: HomeScreen(onOpenExercises: () {}, onOpenTimer: () {}),
    ),
  );
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID', null));

  testWidgets('Beranda menampilkan empty state tanpa latihan', (tester) async {
    final HomeController home = HomeController(
      exerciseRepository: FakeExerciseRepository(),
      sessionRepository: FakeSessionRepository(),
    );
    final ExerciseController exercises = ExerciseController(
      exerciseRepository: FakeExerciseRepository(),
      sessionRepository: FakeSessionRepository(),
    );

    await tester.pumpWidget(wrapHome(home, exercises));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada latihan minggu ini.'), findsOneWidget);
    expect(find.text('Isi contoh gerakan'), findsOneWidget);
    expect(find.text('Catat Latihan'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada sesi tercatat.'), findsOneWidget);
  });

  testWidgets('Beranda menampilkan skeleton saat loading', (tester) async {
    final HomeController home = HomeController(
      exerciseRepository: FakeExerciseRepository(gate: Completer<void>()),
      sessionRepository: FakeSessionRepository(gate: Completer<void>()),
    );
    final ExerciseController exercises = ExerciseController(
      exerciseRepository: FakeExerciseRepository(),
      sessionRepository: FakeSessionRepository(),
    );

    await tester.pumpWidget(wrapHome(home, exercises));
    await tester.pump();

    expect(find.byType(SkeletonHome), findsOneWidget);
  });

  testWidgets('Beranda menampilkan error + Coba lagi', (tester) async {
    final HomeController home = HomeController(
      exerciseRepository: FakeExerciseRepository(error: StateError('db')),
      sessionRepository: FakeSessionRepository(),
    );
    final ExerciseController exercises = ExerciseController(
      exerciseRepository: FakeExerciseRepository(),
      sessionRepository: FakeSessionRepository(),
    );

    await tester.pumpWidget(wrapHome(home, exercises));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorState), findsOneWidget);
    expect(find.text('Gagal memuat data. Coba lagi.'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });

  testWidgets('sapaan Beranda mengikuti nama profil tersimpan', (tester) async {
    await useTallSurface(tester);
    final HomeController home = HomeController(
      exerciseRepository: FakeExerciseRepository(),
      sessionRepository: FakeSessionRepository(),
    );
    final ExerciseController exercises = ExerciseController(
      exerciseRepository: FakeExerciseRepository(),
      sessionRepository: FakeSessionRepository(),
    );
    final ProfileController profile = ProfileController(
      store: MemoryProfileStore(const UserProfile(name: 'Rina')),
    );

    await tester.pumpWidget(
      wrapHome(home, exercises, profile: profile),
    );
    await tester.pumpAndSettle();

    expect(find.text('Halo, Rina'), findsOneWidget);
  });
}

Future<void> useTallSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(420, 1500);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}