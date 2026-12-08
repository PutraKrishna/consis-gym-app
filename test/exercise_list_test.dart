import 'package:consis/core/app_theme.dart';
import 'package:consis/screens/exercise_list_screen.dart';
import 'package:consis/state/exercise_controller.dart';
import 'package:consis/widgets/error_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'support/fakes.dart';

Widget wrapList(ExerciseController controller) {
  return MaterialApp(
    theme: AppTheme.dark,
    home: ChangeNotifierProvider<ExerciseController>.value(
      value: controller,
      child: const ExerciseListScreen(),
    ),
  );
}

void main() {
  testWidgets('daftar gerakan kosong menawarkan tambah dan isi contoh', (
    tester,
  ) async {
    final ExerciseController controller = ExerciseController(
      exerciseRepository: FakeExerciseRepository(),
      sessionRepository: FakeSessionRepository(),
    );

    await tester.pumpWidget(wrapList(controller));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada gerakan'), findsOneWidget);
    expect(find.text('Tambah gerakan'), findsOneWidget);
    expect(find.text('Isi 6 contoh'), findsOneWidget);
  });

  testWidgets('daftar gerakan error menampilkan Coba lagi', (tester) async {
    final ExerciseController controller = ExerciseController(
      exerciseRepository: FakeExerciseRepository(error: StateError('db')),
      sessionRepository: FakeSessionRepository(),
    );

    await tester.pumpWidget(wrapList(controller));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorState), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });
}
