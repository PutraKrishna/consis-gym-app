import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';

/// Tab Timer; fully implemented in issue #13.
class RestTimerScreen extends StatelessWidget {
  const RestTimerScreen({super.key, this.showBack = false});

  /// True when pushed from the session form (full screen with back button).
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: showBack ? AppBar(title: const Text('Timer Istirahat')) : null,
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text('Timer', style: context.type.h1),
        ),
      ),
    );
  }
}
