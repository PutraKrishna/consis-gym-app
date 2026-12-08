import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'dimens.dart';

/// Text roles from DESIGN.md §5. Numbers use tabular figures so widths stay
/// stable while values change.
@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography({
    required this.display,
    required this.h1,
    required this.h2,
    required this.h3,
    required this.body,
    required this.bodyStrong,
    required this.label,
    required this.caption,
    required this.overline,
    required this.setValue,
    required this.rmInline,
    required this.timer,
  });

  static const List<FontFeature> _tabular = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static const String family = 'PlusJakartaSans';

  final TextStyle display;
  final TextStyle h1;
  final TextStyle h2;
  final TextStyle h3;
  final TextStyle body;
  final TextStyle bodyStrong;
  final TextStyle label;
  final TextStyle caption;
  final TextStyle overline;

  /// Inline weight/reps inside a set row (19/800 tabular).
  final TextStyle setValue;

  /// Inline 1RM value inside a set row (15/800 tabular).
  final TextStyle rmInline;

  /// Rest timer digits (64/800 tabular).
  final TextStyle timer;

  factory AppTypography.of(Color text, Color textMuted) {
    TextStyle base(
      double size,
      double height,
      FontWeight weight, {
      bool numeric = false,
      double letterSpacing = 0,
    }) {
      return TextStyle(
        fontFamily: family,
        fontSize: size,
        height: height / size,
        fontWeight: weight,
        color: text,
        letterSpacing: letterSpacing,
        fontFeatures: numeric ? _tabular : null,
      );
    }

    return AppTypography(
      display: base(40, 44, FontWeight.w800, numeric: true),
      h1: base(28, 34, FontWeight.w800, numeric: true),
      h2: base(22, 28, FontWeight.w700),
      h3: base(18, 24, FontWeight.w700),
      body: base(16, 24, FontWeight.w400),
      bodyStrong: base(16, 24, FontWeight.w600),
      label: base(13, 18, FontWeight.w600),
      caption: base(12, 16, FontWeight.w500).copyWith(color: textMuted),
      overline: base(
        11,
        14,
        FontWeight.w700,
        letterSpacing: 1.2,
      ).copyWith(color: textMuted),
      setValue: base(19, 24, FontWeight.w800, numeric: true),
      rmInline: base(15, 20, FontWeight.w800, numeric: true),
      timer: base(64, 70, FontWeight.w800, numeric: true),
    );
  }

  TextTheme toTextTheme() {
    final TextStyle mutedBody = body.copyWith(color: body.color);
    return TextTheme(
      displayLarge: display,
      displayMedium: display,
      displaySmall: h1,
      headlineLarge: h1,
      headlineMedium: h2,
      headlineSmall: h3,
      titleLarge: h1,
      titleMedium: bodyStrong,
      titleSmall: label,
      bodyLarge: mutedBody,
      bodyMedium: body,
      bodySmall: caption,
      labelLarge: label,
      labelMedium: caption,
      labelSmall: overline,
    );
  }

  @override
  AppTypography copyWith({
    TextStyle? display,
    TextStyle? h1,
    TextStyle? h2,
    TextStyle? h3,
    TextStyle? body,
    TextStyle? bodyStrong,
    TextStyle? label,
    TextStyle? caption,
    TextStyle? overline,
    TextStyle? setValue,
    TextStyle? rmInline,
    TextStyle? timer,
  }) {
    return AppTypography(
      display: display ?? this.display,
      h1: h1 ?? this.h1,
      h2: h2 ?? this.h2,
      h3: h3 ?? this.h3,
      body: body ?? this.body,
      bodyStrong: bodyStrong ?? this.bodyStrong,
      label: label ?? this.label,
      caption: caption ?? this.caption,
      overline: overline ?? this.overline,
      setValue: setValue ?? this.setValue,
      rmInline: rmInline ?? this.rmInline,
      timer: timer ?? this.timer,
    );
  }

  @override
  AppTypography lerp(covariant AppTypography? other, double t) {
    if (other == null) return this;
    return AppTypography(
      display: TextStyle.lerp(display, other.display, t)!,
      h1: TextStyle.lerp(h1, other.h1, t)!,
      h2: TextStyle.lerp(h2, other.h2, t)!,
      h3: TextStyle.lerp(h3, other.h3, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      bodyStrong: TextStyle.lerp(bodyStrong, other.bodyStrong, t)!,
      label: TextStyle.lerp(label, other.label, t)!,
      caption: TextStyle.lerp(caption, other.caption, t)!,
      overline: TextStyle.lerp(overline, other.overline, t)!,
      setValue: TextStyle.lerp(setValue, other.setValue, t)!,
      rmInline: TextStyle.lerp(rmInline, other.rmInline, t)!,
      timer: TextStyle.lerp(timer, other.timer, t)!,
    );
  }
}

extension AppTypographyX on BuildContext {
  AppTypography get type =>
      Theme.of(this).extension<AppTypography>() ??
      AppTypography.of(AppColors.dark.text, AppColors.dark.textMuted);
}

/// Builds the single source of truth for both themes.
abstract final class AppTheme {
  static ThemeData get dark => _build(AppColors.dark);
  static ThemeData get light => _build(AppColors.light);

  static ThemeData _build(AppColors c) {
    final AppTypography t = AppTypography.of(c.text, c.textMuted);

    final ColorScheme scheme = ColorScheme(
      brightness: c.brightness,
      primary: c.accent,
      onPrimary: c.ink,
      primaryContainer: c.surfaceAlt,
      onPrimaryContainer: c.text,
      secondary: c.text,
      onSecondary: c.bg,
      secondaryContainer: c.surfaceElevated,
      onSecondaryContainer: c.text,
      tertiary: c.text,
      onTertiary: c.bg,
      error: c.danger,
      onError: c.isDark ? const Color(0xFF0A0A0B) : const Color(0xFFFFFFFF),
      errorContainer: c.surfaceAlt,
      onErrorContainer: c.danger,
      surface: c.surface,
      onSurface: c.text,
      onSurfaceVariant: c.textMuted,
      outline: c.borderInteractive,
      outlineVariant: c.border,
      shadow: const Color(0xFF000000),
      scrim: const Color(0xFF000000),
      inverseSurface: c.text,
      onInverseSurface: c.bg,
      inversePrimary: c.ink,
      surfaceTint: const Color(0x00000000),
      surfaceContainerLowest: c.bg,
      surfaceContainerLow: c.surface,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surfaceAlt,
      surfaceContainerHighest: c.surfaceElevated,
      surfaceDim: c.bg,
      surfaceBright: c.surfaceElevated,
    );

    final OutlineInputBorder idleBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.input),
      borderSide: BorderSide(color: c.borderInteractive, width: AppSize.border),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: c.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.bg,
      canvasColor: c.bg,
      fontFamily: AppTypography.family,
      textTheme: t.toTextTheme(),
      extensions: <ThemeExtension<dynamic>>[c, t],
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: AppSize.appBarHeight,
        centerTitle: false,
        iconTheme: IconThemeData(color: c.text, size: AppSize.iconAction),
        titleTextStyle: t.h3,
        systemOverlayStyle: c.isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: c.border, width: AppSize.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        hintStyle: t.body.copyWith(color: c.textMuted),
        labelStyle: t.label.copyWith(color: c.textMuted),
        prefixIconColor: c.textMuted,
        suffixIconColor: c.textMuted,
        helperStyle: t.caption,
        errorStyle: t.caption.copyWith(color: c.danger),
        errorMaxLines: 2,
        border: idleBorder,
        enabledBorder: idleBorder,
        focusedBorder: idleBorder.copyWith(
          borderSide: BorderSide(color: c.accent, width: AppSize.border),
        ),
        errorBorder: idleBorder.copyWith(
          borderSide: BorderSide(color: c.danger, width: AppSize.border),
        ),
        focusedErrorBorder: idleBorder.copyWith(
          borderSide: BorderSide(color: c.danger, width: AppSize.border),
        ),
        disabledBorder: idleBorder.copyWith(
          borderSide: BorderSide(color: c.border, width: AppSize.border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.accent,
          foregroundColor: c.ink,
          disabledBackgroundColor: c.surfaceAlt,
          disabledForegroundColor: c.textMuted,
          minimumSize: const Size(AppSize.minTouch, AppSize.controlHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.input),
          ),
          textStyle: t.label.copyWith(fontSize: 15, color: c.ink),
          elevation: 0,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.text,
          minimumSize: const Size(AppSize.minTouch, AppSize.minTouch),
          textStyle: t.label,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.text,
          backgroundColor: c.surfaceAlt,
          minimumSize: const Size(AppSize.minTouch, AppSize.controlHeight),
          side: BorderSide(color: c.borderInteractive, width: AppSize.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.input),
          ),
          textStyle: t.label.copyWith(fontSize: 15),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: c.text,
          minimumSize: const Size(AppSize.minTouch, AppSize.minTouch),
          iconSize: AppSize.iconAction,
        ),
      ),
      iconTheme: IconThemeData(color: c.textMuted, size: AppSize.iconAction),
      chipTheme: ChipThemeData(
        backgroundColor: c.surfaceAlt,
        selectedColor: c.accent,
        disabledColor: c.surfaceAlt,
        surfaceTintColor: Colors.transparent,
        labelStyle: t.label.copyWith(color: c.text),
        secondaryLabelStyle: t.label.copyWith(color: c.ink),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        side: BorderSide(color: c.borderInteractive, width: AppSize.border),
        shape: const StadiumBorder(),
        showCheckmark: false,
        iconTheme: IconThemeData(color: c.textMuted, size: 18),
        secondarySelectedColor: c.accent,
        elevation: 0,
        pressElevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.surfaceElevated,
        contentTextStyle: t.body.copyWith(color: c.text),
        actionTextColor: c.accent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          side: BorderSide(color: c.borderStrong, width: AppSize.border),
        ),
        insetPadding: const EdgeInsets.all(AppSpacing.md),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sheet),
          side: BorderSide(color: c.border, width: AppSize.border),
        ),
        titleTextStyle: t.h3,
        contentTextStyle: t.body,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: c.surface,
        elevation: 0,
        showDragHandle: true,
        dragHandleColor: c.borderInteractive,
        dragHandleSize: const Size(36, 4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: c.border,
        thickness: AppSize.border,
        space: AppSize.border,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: AppSize.navbarHeight,
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final bool selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? c.accent : c.textMuted,
            size: 22,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final bool selected = states.contains(WidgetState.selected);
          return t.caption.copyWith(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: selected ? c.accent : c.textMuted,
          );
        }),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.accent,
        linearTrackColor: c.surfaceAlt,
        circularTrackColor: c.surfaceAlt,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c.surfaceElevated,
          borderRadius: BorderRadius.circular(AppRadius.badge),
          border: Border.all(color: c.border, width: AppSize.border),
        ),
        textStyle: t.caption.copyWith(color: c.text),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.textMuted,
        textColor: c.text,
        titleTextStyle: t.bodyStrong,
        subtitleTextStyle: t.caption,
        minVerticalPadding: AppSpacing.sm,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? c.ink : c.textMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? c.accent
              : c.surfaceAlt,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? c.accent
              : c.borderInteractive,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: c.accent,
        inactiveTrackColor: c.chartGrid,
        thumbColor: c.accent,
        overlayColor: c.accent.withValues(alpha: 0.12),
        trackHeight: 2,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: c.surfaceAlt,
        headerForegroundColor: c.text,
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return c.ink;
          if (states.contains(WidgetState.disabled)) return c.textMuted;
          return c.text;
        }),
        dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected) ? c.accent : null;
        }),
        todayForegroundColor: WidgetStatePropertyAll(c.text),
        todayBorder: BorderSide(color: c.borderInteractive, width: AppSize.border),
      ),
    );
  }
}
