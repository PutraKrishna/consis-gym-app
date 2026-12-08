import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';

/// Full-screen session form; fully implemented in issue #11.
class SessionFormScreen extends StatelessWidget {
  const SessionFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catat Sesi')),
      body: Center(
        child: Text('Form sesi', style: context.type.body),
      ),
    );
  }
}
