import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';

/// Tab Gerakan; fully implemented in issue #10.
class ExerciseListScreen extends StatelessWidget {
  const ExerciseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text('Gerakan', style: context.type.h1),
      ),
    );
  }
}
