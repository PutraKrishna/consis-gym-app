import 'package:consis/core/app_theme.dart';
import 'package:consis/screens/rest_timer_screen.dart';
import 'package:consis/services/rest_preset_store.dart';
import 'package:consis/state/rest_timer_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'support/fakes.dart';

class MemoryRestPresetStore implements RestPresetStore {
  MemoryRestPresetStore([List<int>? initial])
    : saved = List<int>.of(initial ?? const <int>[]);

  List<int> saved;

  @override
  Future<List<int>> load() async => List<int>.of(saved);

  @override
  Future<void> save(List<int> seconds) async {
    saved = List<int>.of(seconds);
  }
}

Widget wrapTimer(RestTimerController timer) {
  return MaterialApp(
    theme: AppTheme.dark,
    home: ChangeNotifierProvider<RestTimerController>.value(
      value: timer,
      child: const RestTimerScreen(showBack: true),
    ),
  );
}

void main() {
  test('preset custom disimpan, dipilih, dan dihapus', () async {
    final MemoryRestPresetStore store = MemoryRestPresetStore(<int>[45]);
    final RestTimerController timer = RestTimerController(
      alert: FakeTimerAlert(),
      presetStore: store,
    );
    addTearDown(timer.dispose);

    await timer.loadCustomPresets();
    expect(timer.customPresets, <int>[45]);

    await timer.addCustomPreset(150);
    expect(timer.presetSeconds, 150);
    expect(timer.customPresets, <int>[45, 150]);
    expect(store.saved, <int>[45, 150]);

    await timer.removeCustomPreset(150);
    expect(timer.customPresets, <int>[45]);
    expect(timer.presetSeconds, 90, reason: 'fallback ke default 90');
    expect(store.saved, <int>[45]);

    // Preset bawaan tidak digandakan ke daftar custom.
    await timer.addCustomPreset(120);
    expect(timer.presetSeconds, 120);
    expect(timer.customPresets, <int>[45]);
  });

  test('custom preset bertahan setelah controller dibuat ulang', () async {
    final MemoryRestPresetStore store = MemoryRestPresetStore();
    final RestTimerController first = RestTimerController(
      alert: FakeTimerAlert(),
      presetStore: store,
    );
    await first.addCustomPreset(75);
    first.dispose();

    final RestTimerController second = RestTimerController(
      alert: FakeTimerAlert(),
      presetStore: store,
    );
    addTearDown(second.dispose);
    await second.loadCustomPresets();
    expect(second.customPresets, <int>[75]);
  });

  testWidgets('tap waktu membuka sheet, menyimpan pill dan close menghapus', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final MemoryRestPresetStore store = MemoryRestPresetStore();
    final RestTimerController timer = RestTimerController(
      alert: FakeTimerAlert(),
      presetStore: store,
    );
    addTearDown(timer.dispose);

    await tester.pumpWidget(wrapTimer(timer));
    await tester.pumpAndSettle();
    expect(find.text('01:30'), findsOneWidget);

    await tester.tap(find.text('01:30'));
    await tester.pumpAndSettle();
    expect(find.text('Atur waktu istirahat'), findsOneWidget);

    final Finder minuteField = find.descendant(
      of: find.byKey(const Key('custom-minutes')),
      matching: find.byType(TextField),
    );
    final Finder secondField = find.descendant(
      of: find.byKey(const Key('custom-seconds')),
      matching: find.byType(TextField),
    );
    await tester.enterText(minuteField, '0');
    await tester.enterText(secondField, '45');
    await tester.pump();
    await tester.tap(find.text('Pakai & Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('45 d'), findsOneWidget);
    expect(find.text('00:45'), findsOneWidget);
    expect(find.byTooltip('Hapus preset 45 d'), findsOneWidget);
    expect(store.saved, <int>[45]);

    await tester.tap(find.byTooltip('Hapus preset 45 d'));
    await tester.pumpAndSettle();
    expect(find.text('45 d'), findsNothing);
    expect(find.text('01:30'), findsOneWidget);
    expect(store.saved, isEmpty);
  });

  testWidgets('durasi di bawah 10 detik ditolak', (tester) async {
    final MemoryRestPresetStore store = MemoryRestPresetStore();
    final RestTimerController timer = RestTimerController(
      alert: FakeTimerAlert(),
      presetStore: store,
    );
    addTearDown(timer.dispose);

    await tester.pumpWidget(wrapTimer(timer));
    await tester.pumpAndSettle();
    await tester.tap(find.text('01:30'));
    await tester.pumpAndSettle();

    final Finder minuteField = find.descendant(
      of: find.byKey(const Key('custom-minutes')),
      matching: find.byType(TextField),
    );
    final Finder secondField = find.descendant(
      of: find.byKey(const Key('custom-seconds')),
      matching: find.byType(TextField),
    );
    await tester.enterText(minuteField, '0');
    await tester.enterText(secondField, '5');
    await tester.pump();

    expect(find.text('Minimal 10 detik'), findsOneWidget);
    final FilledButton button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Pakai & Simpan'),
    );
    expect(button.onPressed, isNull);
  });
}
