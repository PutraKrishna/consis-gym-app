import 'package:material_ui/material_ui.dart';

/// Spacing, radii, control sizes and motion tokens.
///
/// Grid is a multiple of 4. Only four radii exist: 12, 16, 20, 28 and the
/// pill. Borders are always 1 px; focus ring is 2 px.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 28;
  static const double xxxl = 32;
  static const double huge = 40;

  /// Horizontal screen padding.
  static const double screen = 20;

  /// Card inner padding.
  static const double card = 20;

  /// Gap between sections.
  static const double section = 28;

  /// Gap between cards.
  static const double cardGap = 12;

  /// Bottom padding so content clears the 3-tab navbar.
  static const double navClearance = 96;

  /// Extra clearance on the exercise tab, which has an extended FAB.
  static const double navClearanceFab = 118;
}

abstract final class AppRadius {
  static const double badge = 12;
  static const double input = 16;
  static const double card = 20;
  static const double sheet = 28;
  static const double pill = 999;
}

abstract final class AppSize {
  /// Hairline border used by cards, inputs, chips, buttons and dividers.
  /// Half a logical pixel stays crisp on high-DPI phones without the heavy
  /// look of a full 1 dp stroke.
  static const double border = 0.5;
  static const double iconStroke = 1.5;
  static const double focusRing = 2;

  static const double controlHeight = 52;
  static const double minTouch = 48;
  static const double iconInline = 20;
  static const double iconAction = 24;

  static const double appBarHeight = 56;
  static const double navbarHeight = 76;
  static const double chipHeight = 36;
  static const double setInputHeight = 38;
  static const double stepperButton = 40;
  static const double listTileHeight = 72;
  static const double timerRing = 268;
}

abstract final class AppDurations {
  static const Duration press = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration page = Duration(milliseconds: 220);
  static const Duration sheet = Duration(milliseconds: 280);
  static const Duration chart = Duration(milliseconds: 600);
  static const Duration pr = Duration(milliseconds: 200);
  static const Duration pulse = Duration(milliseconds: 1400);

  static const Duration snackbar = Duration(seconds: 3);
  static const Duration snackbarPr = Duration(seconds: 4);
}

/// Three elevation levels only.
abstract final class AppElevation {
  static const List<BoxShadow> e0 = <BoxShadow>[];

  static const List<BoxShadow> e1 = <BoxShadow>[
    BoxShadow(
      color: Color(0x59000000), // 35% black
      blurRadius: 26,
      offset: Offset(0, 12),
    ),
  ];

  static const List<BoxShadow> e2 = <BoxShadow>[
    BoxShadow(
      color: Color(0x8C000000), // 55% black
      blurRadius: 40,
      offset: Offset(0, 18),
    ),
  ];
}
