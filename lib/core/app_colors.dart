import 'package:material_ui/material_ui.dart';

/// Semantic colour tokens for Consis.
///
/// Widgets must never use raw hex values or [Colors.white]/[Colors.black].
/// Read the active palette with `context.colors` (see the extension below).
///
/// Naming is semantic, not visual: [accent] is the action/progress colour
/// (white on dark, black on light), [border] is decorative and [borderInteractive]
/// is the only colour allowed for input and control outlines (>= 3:1).
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.brightness,
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceHighlight,
    required this.surfaceElevated,
    required this.border,
    required this.borderInteractive,
    required this.borderStrong,
    required this.text,
    required this.textMuted,
    required this.accent,
    required this.ink,
    required this.danger,
    required this.chartGrid,
  });

  final Brightness brightness;

  /// App canvas, near-black in dark mode.
  final Color bg;

  /// Primary card / input / sheet.
  final Color surface;

  /// Secondary card, inactive chip, chart bar.
  final Color surfaceAlt;

  /// Start of the hero / record card gradient.
  final Color surfaceHighlight;

  /// Floating cards and highlights.
  final Color surfaceElevated;

  /// Decorative 1 px card border and dividers only.
  final Color border;

  /// Input and control outline. Must stay >= 3:1 on every surface.
  final Color borderInteractive;

  /// Secondary card outline on hover, never an input.
  final Color borderStrong;

  /// Primary text and numbers.
  final Color text;

  /// Subtitles, helpers, axis labels.
  final Color textMuted;

  /// Primary action, selection, chart line, PR.
  final Color accent;

  /// Text/icon colour on top of [accent].
  final Color ink;

  /// The only functional colour: errors and destructive actions.
  final Color danger;

  /// Horizontal chart grid.
  final Color chartGrid;

  bool get isDark => brightness == Brightness.dark;

  /// Dark theme, the default.
  static const AppColors dark = AppColors(
    brightness: Brightness.dark,
    bg: Color(0xFF050506),
    surface: Color(0xFF121214),
    surfaceAlt: Color(0xFF1C1C1F),
    surfaceHighlight: Color(0xFF202024),
    surfaceElevated: Color(0xFF29292D),
    border: Color(0xFF2B2B30),
    borderInteractive: Color(0xFF7A7A82),
    borderStrong: Color(0xFF3A3A40),
    text: Color(0xFFF5F5F7),
    textMuted: Color(0xFF98989F),
    accent: Color(0xFFFFFFFF),
    ink: Color(0xFF0A0A0B),
    danger: Color(0xFFFF5A5F),
    chartGrid: Color(0xFF232327),
  );

  /// Light theme. The accent flips to near-black.
  static const AppColors light = AppColors(
    brightness: Brightness.light,
    bg: Color(0xFFF2F2F3),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFE9E9EC),
    surfaceHighlight: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFDEDEE2),
    border: Color(0xFFD5D5DA),
    borderInteractive: Color(0xFF7A7A82),
    borderStrong: Color(0xFFB9B9C0),
    text: Color(0xFF0A0A0B),
    textMuted: Color(0xFF5C5C63),
    accent: Color(0xFF0A0A0B),
    ink: Color(0xFFFFFFFF),
    danger: Color(0xFFC42B2B),
    chartGrid: Color(0xFFE1E1E5),
  );

  /// Soft 4-step hierarchy helpers used across the UI.
  List<Color> get heroGradient => [surfaceHighlight, surface];

  @override
  AppColors copyWith({
    Brightness? brightness,
    Color? bg,
    Color? surface,
    Color? surfaceAlt,
    Color? surfaceHighlight,
    Color? surfaceElevated,
    Color? border,
    Color? borderInteractive,
    Color? borderStrong,
    Color? text,
    Color? textMuted,
    Color? accent,
    Color? ink,
    Color? danger,
    Color? chartGrid,
  }) {
    return AppColors(
      brightness: brightness ?? this.brightness,
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      surfaceHighlight: surfaceHighlight ?? this.surfaceHighlight,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      borderInteractive: borderInteractive ?? this.borderInteractive,
      borderStrong: borderStrong ?? this.borderStrong,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      ink: ink ?? this.ink,
      danger: danger ?? this.danger,
      chartGrid: chartGrid ?? this.chartGrid,
    );
  }

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      surfaceHighlight: Color.lerp(surfaceHighlight, other.surfaceHighlight, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderInteractive:
          Color.lerp(borderInteractive, other.borderInteractive, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      text: Color.lerp(text, other.text, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      chartGrid: Color.lerp(chartGrid, other.chartGrid, t)!,
    );
  }
}

extension AppColorsX on BuildContext {
  /// The active palette. Falls back to the dark palette when no theme
  /// extension is present, so isolated widget tests stay simple.
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.dark;
}
