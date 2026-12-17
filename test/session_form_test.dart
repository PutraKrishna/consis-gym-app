import 'package:consis/core/app_theme.dart';
import 'package:consis/models/exercise.dart';
import 'package:consis/screens/session_form_screen.dart';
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

Widget wrapSession() {
  final ExerciseController exercises = ExerciseController(
    exerciseRepository: FakeExerciseRepository(exercises: <Exercise>[bench]),
    sessionRepository: FakeSessionRepository(),
  );
  final SessionController sessions = SessionController(
    repository: FakeSessionRepository(),
  );
  return MaterialApp(
    theme: AppTheme.dark,
    home: MultiProvider(
      providers: [
        ChangeNotifierProvider<ExerciseController>.value(value: exercises),
        ChangeNotifierProvider<SessionController>.value(value: sessions),
      ],
      child: SessionFormScreen(exercise: bench),
    ),
  );
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID', null));

  testWidgets('form sesi menghitung 1RM inline dan menandai PR', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrapSession());
    await tester.pumpAndSettle();

    expect(find.text('Catat Sesi'), findsOneWidget);
    expect(find.text('Bench Press · Dada'), findsOneWidget);
    // Catatan langsung terlihat tanpa harus menekan "Tambah catatan".
    expect(find.text('Catatan'), findsOneWidget);
    expect(find.textContaining('Opsional'), findsOneWidget);

    final Finder fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '100');
    await tester.enterText(fields.at(1), '10');
    await tester.pump();

    expect(find.text('133,3 kg'), findsWidgets);
    expect(find.text('Potensi PR 133,3 kg'), findsOneWidget);
    expect(find.text('Personal Record · 133,3 kg'), findsOneWidget);
    expect(find.text('1 set · 1.000 kg'), findsOneWidget);
  });

  testWidgets('form sesi menolak simpan tanpa set valid', (tester) async {
    tester.view.physicalSize = const Size(420, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrapSession());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Simpan Sesi'));
    await tester.pump();

    expect(find.text('Tambahkan minimal 1 set yang valid'), findsOneWidget);
  });

  testWidgets('tombol tanda tanya di header 1RM membuka penjelasan 1RM', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrapSession());
    await tester.pumpAndSettle();

    expect(find.byTooltip('Apa itu 1RM?'), findsOneWidget);
    expect(find.text('Istirahat 90 d'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byTooltip('Apa itu 1RM?'),
        matching: find.byIcon(Icons.help_outline),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Apa itu 1RM?'));
    await tester.pumpAndSettle();

    expect(find.text('Apa itu 1RM?'), findsOneWidget);
    expect(
      find.textContaining('Perkiraan beban terberat yang bisa kamu angkat sekali.'),
      findsOneWidget,
    );
    expect(find.textContaining('beban × (1 + repetisi/30)'), findsOneWidget);
    expect(find.textContaining('100 kg × 10 = 133,3 kg'), findsOneWidget);
    expect(find.text('Mengerti'), findsNothing);

    // Teks hint tidak memakai titik dua atau titik koma.
    final Text hintText = tester.widget<Text>(
      find.textContaining('Perkiraan beban terberat'),
    );
    expect(hintText.data, isNot(contains(':')));
    expect(hintText.data, isNot(contains(';')));
    expect(hintText.data, contains('yaitu beban × (1 + repetisi/30).'));

    // Bubble dibungkus Material agar tidak mewarisi DefaultTextStyle fallback
    // (teks kuning bergaris bawah).
    final BuildContext bubbleContext = tester.element(
      find.text('Apa itu 1RM?'),
    );
    expect(
      DefaultTextStyle.of(bubbleContext).style.decoration,
      isNot(TextDecoration.underline),
    );

    // Menekan di luar bubble menutup petunjuk.
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.text('Apa itu 1RM?'), findsNothing);

    // Tombol bisa dipakai lagi setelah ditutup.
    await tester.tap(find.byTooltip('Apa itu 1RM?'));
    await tester.pumpAndSettle();
    expect(find.text('Apa itu 1RM?'), findsOneWidget);
  });
}
