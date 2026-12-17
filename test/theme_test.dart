import 'package:consis/core/app_colors.dart';
import 'package:consis/core/app_theme.dart';
import 'package:consis/core/dimens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('tema Consis', () {
    test('gelap adalah default dan memakai aksen putih', () {
      final ThemeData theme = AppTheme.dark;
      withBrightness(theme, (colors) {
        expect(theme.brightness, Brightness.dark);
        expect(colors.accent, const Color(0xFFFFFFFF));
        expect(colors.bg, const Color(0xFF050506));
        expect(colors.borderInteractive, const Color(0xFF7A7A82));
      });
    });

    test('tema terang membalik aksen menjadi hitam', () {
      final ThemeData theme = AppTheme.light;
      withBrightness(theme, (colors) {
        expect(theme.brightness, Brightness.light);
        expect(colors.accent, const Color(0xFF0A0A0B));
        expect(colors.ink, const Color(0xFFFFFFFF));
      });
    });

    test('merah hanya untuk danger', () {
      final AppColors dark = AppColors.dark;
      expect(dark.danger, const Color(0xFFFF5A5F));
      expect(dark.accent, isNot(dark.danger));
    });

    test('border hairline 0,5 dp, focus ring 2 px, ikon 1,5 px', () {
      expect(AppSize.border, 0.5);
      expect(AppSize.focusRing, 2);
      expect(AppSize.iconStroke, 1.5);
    });

    test('radius hanya 12/16/20/28/pill', () {
      expect(
        <double>[
          AppRadius.badge,
          AppRadius.input,
          AppRadius.card,
          AppRadius.sheet,
        ],
        <double>[12, 16, 20, 28],
      );
    });
  });
}

/// The theme extension lives on [ThemeData.extensions]; this keeps the test
/// readable without building a widget tree.
void withBrightness(ThemeData theme, void Function(AppColors) check) {
  final AppColors? colors = theme.extension<AppColors>();
  expect(colors, isNotNull);
  check(colors!);
}
