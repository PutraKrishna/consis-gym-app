import 'package:consis/widgets/press_scale.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget wrapPress({bool disableAnimations = false}) {
  return MaterialApp(
    builder: (BuildContext context, Widget? child) {
      return MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(disableAnimations: disableAnimations),
        child: child!,
      );
    },
    home: const Scaffold(
      body: Center(
        child: PressScale(
          pressedScale: 0.9,
          child: SizedBox(width: 80, height: 40),
        ),
      ),
    ),
  );
}

double currentScale(WidgetTester tester) {
  return tester
      .widget<AnimatedScale>(
        find.descendant(
          of: find.byType(PressScale),
          matching: find.byType(AnimatedScale),
        ),
      )
      .scale;
}

void main() {
  testWidgets('PressScale mengecil saat ditekan lalu kembali', (tester) async {
    await tester.pumpWidget(wrapPress());

    final TestGesture gesture = await tester.startGesture(
      tester.getCenter(find.byType(PressScale)),
    );
    await tester.pump(const Duration(milliseconds: 120));
    expect(currentScale(tester), closeTo(0.9, 0.01));

    await gesture.up();
    await tester.pump(const Duration(milliseconds: 120));
    expect(currentScale(tester), closeTo(1, 0.01));
  });

  testWidgets('PressScale tidak mengecil saat reduced motion', (tester) async {
    await tester.pumpWidget(wrapPress(disableAnimations: true));

    final TestGesture gesture = await tester.startGesture(
      tester.getCenter(find.byType(PressScale)),
    );
    await tester.pump();
    expect(currentScale(tester), 1);

    await gesture.up();
    await tester.pump();
  });
}
