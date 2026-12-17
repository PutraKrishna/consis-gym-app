import 'package:consis/core/app_theme.dart';
import 'package:consis/screens/rest_timer_screen.dart';
import 'package:consis/state/rest_timer_controller.dart';
import 'package:consis/widgets/timer_ring_glow.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'support/fakes.dart';

Widget wrapTimer(RestTimerController timer) {
  return MaterialApp(
    theme: AppTheme.dark,
    home: ChangeNotifierProvider<RestTimerController>.value(
      value: timer,
      child: const RestTimerScreen(),
    ),
  );
}

void main() {
  testWidgets('timer menampilkan 01:30 dan preset mengganti durasi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final FakeTimerAlert alert = FakeTimerAlert();
    final RestTimerController timer = RestTimerController(alert: alert);
    addTearDown(timer.dispose);

    await tester.pumpWidget(wrapTimer(timer));
    await tester.pump();

    expect(find.text('01:30'), findsOneWidget);
    expect(find.text('tersisa'), findsOneWidget);
    expect(find.text('ISTIRAHAT'), findsNothing);
    expect(find.text('Ketuk waktu untuk mengatur durasi'), findsNothing);
    expect(find.text('Bunyi + getar saat selesai'), findsNothing);

    // Judul tetap di kiri; ring dan kontrol di tengah.
    expect(tester.getTopLeft(find.text('Timer Istirahat')).dx, 20);
    expect(
      tester.getCenter(find.byType(CircularProgressIndicator)).dx,
      closeTo(210, 0.5),
    );

    // Konten selain judul juga terpusat secara vertikal di sisa layar.
    final double topGap =
        tester.getTopLeft(find.byType(CircularProgressIndicator)).dy -
        tester.getBottomLeft(find.text('Timer Istirahat')).dy;
    final double bottomGap =
        1200 - tester.getBottomLeft(find.byTooltip('Mulai')).dy;
    expect(topGap, greaterThan(100));
    expect((topGap - bottomGap).abs(), lessThan(30));

    await tester.tap(find.text('60 d'));
    await tester.pump();
    expect(find.text('01:00'), findsOneWidget);

    await tester.tap(find.byTooltip('Lewati istirahat'));
    await tester.pump();
    expect(find.text('Istirahat selesai'), findsOneWidget);
    expect(find.text('Ulangi 60 d'), findsOneWidget);
    expect(alert.plays, 1);
    expect(
      tester
          .getCenter(find.widgetWithText(FilledButton, 'Ulangi 60 d'))
          .dx,
      closeTo(210, 0.5),
    );

    // Saat selesai seluruh ring ikut menyala.
    await tester.pump(const Duration(milliseconds: 300));
    final TimerRingGlow doneGlow = tester.widget<TimerRingGlow>(
      find.byType(TimerRingGlow),
    );
    expect(doneGlow.intensity, greaterThan(0.9));
    expect(doneGlow.progress, 1);
  });

  testWidgets('ring glow saat timer berjalan dan pudar saat dijeda', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final RestTimerController timer = RestTimerController(
      alert: FakeTimerAlert(),
    );
    addTearDown(timer.dispose);

    await tester.pumpWidget(wrapTimer(timer));
    await tester.pump();

    double glow() => tester
        .widget<TimerRingGlow>(find.byType(TimerRingGlow))
        .intensity;

    expect(glow(), 0);

    await tester.tap(find.byTooltip('Mulai'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 350));
    expect(timer.running, isTrue);
    final TimerRingGlow runningGlow = tester.widget<TimerRingGlow>(
      find.byType(TimerRingGlow),
    );
    expect(runningGlow.intensity, greaterThan(0.9));
    expect(runningGlow.progress, greaterThan(0));
    expect(runningGlow.progress, lessThan(1));

    await tester.tap(find.byTooltip('Jeda'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(timer.running, isFalse);
    expect(glow(), lessThan(0.1));
  });
}
