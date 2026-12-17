import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../core/constants.dart';
import '../core/dimens.dart';
import '../core/formatters.dart';
import '../state/rest_timer_controller.dart';
import '../widgets/app_text_field.dart';
import '../widgets/press_scale.dart';
import '../widgets/timer_ring_glow.dart';

/// Rest timer. Shown as the third tab, and pushed full screen from the
/// session form with a back button.
class RestTimerScreen extends StatefulWidget {
  const RestTimerScreen({super.key, this.showBack = false, this.contextLabel});

  final bool showBack;

  /// Exercise name to show above the ring (from the session form).
  final String? contextLabel;

  @override
  State<RestTimerScreen> createState() => _RestTimerScreenState();
}

class _RestTimerScreenState extends State<RestTimerScreen> {
  @override
  void initState() {
    super.initState();
    final RestTimerController timer = context.read<RestTimerController>();
    Future<void>.microtask(timer.loadCustomPresets);
  }

  Future<void> _openCustomPicker(RestTimerController timer) async {
    final int? seconds = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return _CustomRestSheet(initialSeconds: timer.presetSeconds);
      },
    );
    if (seconds == null || !mounted) return;
    await timer.addCustomPreset(seconds);
  }

  @override
  Widget build(BuildContext context) {
    final RestTimerController timer = context.watch<RestTimerController>();
    final AppColors colors = context.colors;
    final Duration ringDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 250);

    final Widget content = SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.md,
              AppSpacing.screen,
              0,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                widget.contextLabel ?? 'Timer Istirahat',
                style: context.type.h2,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.xl,
                    AppSpacing.screen,
                    AppSpacing.xl,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - AppSpacing.xl * 2)
                          .clamp(0.0, double.infinity),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Center(
                          child: SizedBox(
                            width: AppSize.timerRing,
                            height: AppSize.timerRing,
                            child: Stack(
                              alignment: Alignment.center,
                              children: <Widget>[
                                TweenAnimationBuilder<double>(
                                  tween: Tween<double>(
                                    begin: 0,
                                    end: timer.running || timer.completed
                                        ? 1
                                        : 0,
                                  ),
                                  duration:
                                      MediaQuery.disableAnimationsOf(context)
                                      ? Duration.zero
                                      : AppDurations.fast,
                                  curve: Curves.easeOut,
                                  builder:
                                      (
                                        BuildContext context,
                                        double glow,
                                        Widget? child,
                                      ) {
                                        return TweenAnimationBuilder<double>(
                                          tween: Tween<double>(
                                            begin: 0,
                                            end: timer.progress,
                                          ),
                                          duration: ringDuration,
                                          curve: Curves.linear,
                                          builder:
                                              (
                                                BuildContext context,
                                                double shownProgress,
                                                Widget? child,
                                              ) {
                                                return TimerRingGlow(
                                                  color: colors.accent,
                                                  intensity: glow,
                                                  progress: shownProgress,
                                                  size: AppSize.timerRing,
                                                );
                                              },
                                        );
                                      },
                                ),
                                SizedBox(
                                  width: AppSize.timerRing,
                                  height: AppSize.timerRing,
                                  child: TweenAnimationBuilder<double>(
                                    tween: Tween<double>(
                                      begin: 0,
                                      end: timer.progress,
                                    ),
                                    duration: ringDuration,
                                    curve: Curves.linear,
                                    builder:
                                        (
                                          BuildContext context,
                                          double shownProgress,
                                          Widget? child,
                                        ) {
                                          return CircularProgressIndicator(
                                            value: shownProgress,
                                            strokeWidth: 10,
                                            strokeCap: StrokeCap.round,
                                            backgroundColor: colors.chartGrid,
                                            color: colors.accent,
                                            semanticsLabel: 'Sisa istirahat',
                                            semanticsValue:
                                                '${timer.remainingSeconds}',
                                          );
                                        },
                                  ),
                                ),
                                Semantics(
                                  button: true,
                                  label: 'Atur waktu istirahat',
                                  child: InkResponse(
                                    onTap: () => _openCustomPicker(timer),
                                    radius: AppSize.timerRing / 2,
                                    containedInkWell: true,
                                    child: Padding(
                                      padding: const EdgeInsets.all(
                                        AppSpacing.xxl,
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              Formatters.clock(
                                                timer.remainingSeconds,
                                              ),
                                              style: context.type.timer,
                                            ),
                                          ),
                                          const SizedBox(
                                            height: AppSpacing.xxs,
                                          ),
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: <Widget>[
                                                Text(
                                                  timer.completed
                                                      ? 'Istirahat selesai'
                                                      : 'tersisa',
                                                  style: context.type.caption
                                                      .copyWith(
                                                        color: timer.completed
                                                            ? colors.accent
                                                            : colors.textMuted,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                                const SizedBox(
                                                  width: AppSpacing.xxs,
                                                ),
                                                Icon(
                                                  Icons.edit_outlined,
                                                  size: 13,
                                                  color: colors.textMuted,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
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
                              _PresetPill(
                                label: '$preset d',
                                selected: timer.presetSeconds == preset,
                                onTap: () => timer.selectPreset(preset),
                              ),
                            for (final int custom in timer.customPresets)
                              _PresetPill(
                                label: '$custom d',
                                selected: timer.presetSeconds == custom,
                                custom: true,
                                onTap: () => timer.selectPreset(custom),
                                onDelete: () {
                                  timer.removeCustomPreset(custom);
                                },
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
                              icon: timer.running
                                  ? Icons.pause
                                  : Icons.play_arrow,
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
                          ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 200),
                            child: FilledButton(
                              onPressed: () {
                                timer.reset();
                                timer.start();
                              },
                              child: Text('Ulangi ${timer.presetSeconds} d'),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );

    if (!widget.showBack) {
      return Material(color: Colors.transparent, child: content);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Timer Istirahat')),
      body: content,
    );
  }
}

/// 36 dp pill; a selected custom preset reveals a close icon to delete it.
class _PresetPill extends StatelessWidget {
  const _PresetPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.custom = false,
    this.onDelete,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool custom;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final Color foreground = selected ? colors.ink : colors.text;
    final bool showDelete = custom && selected && onDelete != null;

    return PressScale(
      pressedScale: 0.94,
      child: Semantics(
        button: true,
        selected: selected,
        label: 'Istirahat $label',
        child: Material(
          color: selected ? colors.accent : colors.surfaceAlt,
          shape: StadiumBorder(
            side: BorderSide(
              color: selected ? colors.accent : colors.borderInteractive,
              width: AppSize.border,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              height: AppSize.chipHeight,
              padding: EdgeInsets.only(
                left: AppSpacing.sm,
                right: showDelete ? AppSpacing.xxs : AppSpacing.sm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    label,
                    style: context.type.label.copyWith(color: foreground),
                  ),
                  if (showDelete) ...<Widget>[
                    const SizedBox(width: AppSpacing.xxs),
                    Tooltip(
                      message: 'Hapus preset $label',
                      child: InkResponse(
                        onTap: onDelete,
                        radius: 18,
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.xxs),
                          child: Icon(Icons.close, size: 16, color: foreground),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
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
    return PressScale(
      pressedScale: big ? 0.94 : 0.93,
      child: Semantics(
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
      ),
    );
  }
}

/// Bottom sheet to enter a custom rest duration in minutes and seconds.
class _CustomRestSheet extends StatefulWidget {
  const _CustomRestSheet({required this.initialSeconds});

  final int initialSeconds;

  @override
  State<_CustomRestSheet> createState() => _CustomRestSheetState();
}

class _CustomRestSheetState extends State<_CustomRestSheet> {
  late final TextEditingController _minutes = TextEditingController(
    text: '${widget.initialSeconds ~/ 60}',
  );
  late final TextEditingController _seconds = TextEditingController(
    text: '${widget.initialSeconds % 60}'.padLeft(2, '0'),
  );

  int get _totalSeconds {
    final int minutes = int.tryParse(_minutes.text.trim()) ?? 0;
    final int seconds = int.tryParse(_seconds.text.trim()) ?? 0;
    return minutes * 60 + seconds;
  }

  String? get _error {
    final int minutes = int.tryParse(_minutes.text.trim()) ?? 0;
    final int seconds = int.tryParse(_seconds.text.trim()) ?? 0;
    if (seconds > 59) return 'Detik harus 0–59';
    if (minutes > 60) return 'Maksimal 60 menit';
    final int total = _totalSeconds;
    if (total < kMinRestSeconds) return 'Minimal $kMinRestSeconds detik';
    if (total > kMaxRestSeconds) return 'Maksimal 60 menit';
    return null;
  }

  @override
  void dispose() {
    _minutes.dispose();
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final String? error = _error;
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.screen,
        right: AppSpacing.screen,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('Atur waktu istirahat', style: context.type.h3),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                'Durasi akan disimpan sebagai pill dan bisa dihapus kapan saja.',
                style: context.type.caption.copyWith(color: colors.textMuted),
              ),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Text(
                  Formatters.clock(_totalSeconds),
                  style: context.type.h1,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: <Widget>[
                  Expanded(
                    child: AppTextField(
                      key: const Key('custom-minutes'),
                      controller: _minutes,
                      label: 'Menit',
                      hint: '0',
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppTextField(
                      key: const Key('custom-seconds'),
                      controller: _seconds,
                      label: 'Detik',
                      hint: '00',
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      textInputAction: TextInputAction.done,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              if (error != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: <Widget>[
                    Icon(Icons.error_outline, size: 14, color: colors.danger),
                    const SizedBox(width: 4),
                    Text(
                      error,
                      style: context.type.caption.copyWith(
                        color: colors.danger,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: error == null
                    ? () => Navigator.of(context).pop(_totalSeconds)
                    : null,
                child: const Text('Pakai & Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
