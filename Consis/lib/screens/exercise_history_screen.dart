import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../models/exercise.dart';

/// Full-screen history; fully implemented in issue #12.
class ExerciseHistoryScreen extends StatelessWidget {
  const ExerciseHistoryScreen({super.key, required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(exercise.name)),
      body: Center(
        child: Text(
          'Riwayat ${exercise.name}',
          style: context.type.body,
        ),
      ),
    );
  }
}
