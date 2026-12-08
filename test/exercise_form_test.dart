import 'package:consis/core/app_theme.dart';
import 'package:consis/screens/exercise_form_screen.dart';
import 'package:consis/state/exercise_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'support/fakes.dart';

Widget wrapForm(ExerciseController controller) {
  return MaterialApp(
    theme: AppTheme.dark,
    home: ChangeNotifierProvider<ExerciseController>.value(
      value: controller,
      child: const ExerciseFormScreen(),
    ),
  );
}

void main() {
  testWidgets('form gerakan memvalidasi nama dan kelompok otot inline', (
    tester,
  ) async {
    final ExerciseController controller = ExerciseController(
      exerciseRepository: FakeExerciseRepository(),
      sessionRepository: FakeSessionRepository(),
    );

    await tester.pumpWidget(wrapForm(controller));
    await tester.pump();

    await tester.tap(find.text('Simpan Gerakan'));
    await tester.pump();

    expect(find.text('Nama gerakan wajib diisi'), findsOneWidget);
    expect(find.text('Pilih kelompok otot'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'A');
    await tester.tap(find.text('Simpan Gerakan'));
    await tester.pump();
    expect(find.text('Minimal 2 karakter'), findsOneWidget);

    await tester.tap(find.text('Dada'));
    await tester.pump();
    expect(find.text('Pilih kelompok otot'), findsNothing);
    expect(find.text('Minimal 2 karakter'), findsOneWidget);
  });
}
