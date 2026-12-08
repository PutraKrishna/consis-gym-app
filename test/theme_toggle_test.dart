import 'package:consis/core/app_theme.dart';
import 'package:consis/state/theme_controller.dart';
import 'package:consis/widgets/theme_toggle.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'support/fakes.dart';

Widget harness(ThemeController controller) {
  return ChangeNotifierProvider<ThemeController>.value(
    value: controller,
    child: AnimatedBuilder(
      animation: controller,
      builder: (_, _) {
        return MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: controller.mode,
          home: Scaffold(
            body: Column(
              children: <Widget>[
                Builder(
                  builder: (BuildContext context) => Text(
                    'brightness:${Theme.of(context).brightness.name}',
                  ),
                ),
                const ThemeToggle(),
              ],
            ),
          ),
        );
      },
    ),
  );
}

void main() {
  test('tema default gelap, pilihan tersimpan dan dipulihkan', () async {
    final MemoryThemeStore store = MemoryThemeStore();
    final ThemeController controller = ThemeController(store: store);
    addTearDown(controller.dispose);

    await controller.load();
    expect(controller.mode, ThemeMode.dark);
    expect(controller.isDark, isTrue);

    await controller.toggle();
    expect(controller.mode, ThemeMode.light);
    expect(store.saved, ThemeMode.light);

    final ThemeController reloaded = ThemeController(store: store);
    addTearDown(reloaded.dispose);
    await reloaded.load();
    expect(reloaded.mode, ThemeMode.light);
  });

  testWidgets('toggle menampilkan ikon di dalam bulatan dan mengganti tema', (
    tester,
  ) async {
    final MemoryThemeStore store = MemoryThemeStore();
    final ThemeController controller = ThemeController(store: store);
    addTearDown(controller.dispose);

    await tester.pumpWidget(harness(controller));
    await tester.pumpAndSettle();

    expect(find.text('brightness:dark'), findsOneWidget);
    expect(find.byIcon(Icons.dark_mode), findsOneWidget);
    expect(find.byIcon(Icons.light_mode), findsNothing);

    await tester.tap(find.byType(ThemeToggle));
    await tester.pumpAndSettle();

    expect(controller.mode, ThemeMode.light);
    expect(store.saved, ThemeMode.light);
    expect(find.text('brightness:light'), findsOneWidget);
    expect(find.byIcon(Icons.light_mode), findsOneWidget);
    expect(find.byIcon(Icons.dark_mode), findsNothing);
  });
}
