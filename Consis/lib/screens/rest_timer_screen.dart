import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';

/// Tab Timer; fully implemented in issue #13.
class RestTimerScreen extends StatelessWidget {
  const RestTimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text('Timer', style: context.type.h1),
      ),
    );
  }
}
