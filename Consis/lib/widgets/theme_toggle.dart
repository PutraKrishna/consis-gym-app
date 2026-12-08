import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/dimens.dart';
import '../state/theme_controller.dart';

/// Pill toggle with the current theme icon inside its circular thumb:
/// a moon for dark mode and a sun for light mode.
class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeController theme = context.watch<ThemeController>();
    final AppColors colors = context.colors;
    final bool dark = theme.isDark;
    final Duration duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppDurations.fast;

    return Semantics(
      button: true,
      toggled: dark,
      label: dark
          ? 'Mode gelap aktif. Ketuk untuk mode terang'
          : 'Mode terang aktif. Ketuk untuk mode gelap',
      child: Tooltip(
        message: dark ? 'Mode gelap' : 'Mode terang',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: theme.toggle,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: SizedBox(
              width: 60,
              height: AppSize.minTouch,
              child: Center(
                child: AnimatedContainer(
                  duration: duration,
                  width: 56,
                  height: 32,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: colors.surfaceAlt,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(
                      color: colors.borderInteractive,
                      width: AppSize.border,
                    ),
                  ),
                  child: AnimatedAlign(
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    alignment: dark
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: colors.accent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        dark ? Icons.dark_mode : Icons.light_mode,
                        size: 15,
                        color: colors.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
