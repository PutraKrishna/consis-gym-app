import 'package:consis/core/app_theme.dart';
import 'package:consis/screens/rest_timer_screen.dart';
import 'package:consis/state/rest_timer_controller.dart';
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

    await tester.tap(find.text('60 s'));
    await tester.pump();
    expect(find.text('01:00'), findsOneWidget);

    await tester.tap(find.byTooltip('Lewati istirahat'));
    await tester.pump();
    expect(find.text('Istirahat selesai'), findsOneWidget);
    expect(find.text('Ulangi 60 s'), findsOneWidget);
    expect(alert.plays, 1);
  });
}
