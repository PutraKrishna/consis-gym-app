import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../core/constants.dart';
import '../core/dimens.dart';
import '../core/formatters.dart';
import '../state/rest_timer_controller.dart';

/// Rest timer. Shown as the third tab, and pushed full screen from the
/// session form with a back button.
class RestTimerScreen extends StatelessWidget {
  const RestTimerScreen({super.key, this.showBack = false, this.contextLabel});

  final bool showBack;

  /// Exercise name to show above the ring (from the session form).
  final String? contextLabel;

  @override
  Widget build(BuildContext context) {
    final RestTimerController timer = context.watch<RestTimerController>();
    final AppColors colors = context.colors;

    final Widget content = SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.md,
          AppSpacing.screen,
          AppSpacing.navClearance,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('ISTIRAHAT', style: context.type.overline),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              contextLabel ?? 'Timer Istirahat',
              style: context.type.h2,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xxl),
            Center(
              child: SizedBox(
                width: AppSize.timerRing,
                height: AppSize.timerRing,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    SizedBox(
                      width: AppSize.timerRing,
                      height: AppSize.timerRing,
                      child: CircularProgressIndicator(
                        value: timer.progress,
                        strokeWidth: 10,
                        strokeCap: StrokeCap.round,
                        backgroundColor: colors.chartGrid,
                        color: colors.accent,
                        semanticsLabel: 'Sisa istirahat',
                        semanticsValue: '${timer.remainingSeconds}',
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              Formatters.clock(timer.remainingSeconds),
                              style: context.type.timer,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            timer.completed ? 'Istirahat selesai' : 'tersisa',
                            style: context.type.caption.copyWith(
                              color: timer.completed
                                  ? colors.accent
                                  : colors.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                for (final int preset in kRestPresets)
                  ChoiceChip(
                    label: Text('$preset s'),
                    selected: timer.presetSeconds == preset,
                    showCheckmark: false,
                    onSelected: (_) => timer.selectPreset(preset),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                _RoundControl(
                  icon: Icons.refresh,
                  tooltip: 'Reset timer',
                  size: 44,
                  background: colors.surface,
                  foreground: colors.text,
                  onTap: timer.reset,
                ),
                const SizedBox(width: AppSpacing.xl),
                _RoundControl(
                  icon: timer.running ? Icons.pause : Icons.play_arrow,
                  tooltip: timer.running ? 'Jeda' : 'Mulai',
                  size: 72,
                  background: colors.accent,
                  foreground: colors.ink,
                  onTap: timer.toggle,
                  big: true,
                ),
                const SizedBox(width: AppSpacing.xl),
                _RoundControl(
                  icon: Icons.skip_next,
                  tooltip: 'Lewati istirahat',
                  size: 44,
                  background: colors.surface,
                  foreground: colors.text,
                  onTap: timer.skip,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            if (timer.completed)
              FilledButton(
                onPressed: () {
                  timer.reset();
                  timer.start();
                },
                child: Text('Ulangi ${timer.presetSeconds} s'),
              )
            else
              Text(
                'Bunyi + getar saat selesai',
                textAlign: TextAlign.center,
                style: context.type.caption.copyWith(color: colors.textMuted),
              ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );

    if (!showBack) {
      return Material(color: Colors.transparent, child: content);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Timer Istirahat')),
      body: content,
    );
  }
}

class _RoundControl extends StatelessWidget {
  const _RoundControl({
    required this.icon,
    required this.tooltip,
    required this.size,
    required this.background,
    required this.foreground,
    required this.onTap,
    this.big = false,
  });

  final IconData icon;
  final String tooltip;
  final double size;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: background,
          shape: CircleBorder(
            side: big
                ? BorderSide.none
                : BorderSide(
                    color: colors.borderInteractive,
                    width: AppSize.border,
                  ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(
                icon,
                size: big ? 34 : AppSize.iconAction,
                color: foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
