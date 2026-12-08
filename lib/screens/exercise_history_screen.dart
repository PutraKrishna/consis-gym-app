import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/app_router.dart';
import '../core/app_theme.dart';
import '../core/async_state.dart';
import '../core/dimens.dart';
import '../core/formatters.dart';
import '../logic/personal_record.dart';
import '../logic/stats.dart';
import '../models/exercise.dart';
import '../models/workout_session.dart';
import '../state/exercise_controller.dart';
import '../state/session_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/gradient_card.dart';
import '../widgets/one_rm_chart.dart';
import '../widgets/pr_badge.dart';
import '../widgets/section_header.dart';
import '../widgets/skeleton.dart';
import 'exercise_form_screen.dart';
import 'session_form_screen.dart';

class ExerciseHistoryScreen extends StatefulWidget {
  const ExerciseHistoryScreen({super.key, required this.exercise});

  final Exercise exercise;

  @override
  State<ExerciseHistoryScreen> createState() => _ExerciseHistoryScreenState();
}

class _ExerciseHistoryScreenState extends State<ExerciseHistoryScreen> {
  ChartRange _range = ChartRange.all;

  @override
  void initState() {
    super.initState();
    final SessionController sessions = context.read<SessionController>();
    Future<void>.microtask(
      () => sessions.loadHistory(widget.exercise),
    );
  }

  Future<void> _editExercise() async {
    final ExerciseController exercises = context.read<ExerciseController>();
    final bool? saved = await AppRouter.push<bool>(
      context,
      ExerciseFormScreen(exercise: widget.exercise),
    );
    if (saved == true && mounted) {
      await exercises.load();
    }
  }

  Future<void> _deleteExercise() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Hapus gerakan?'),
          content: Text(
            'Semua sesi dan set untuk "${widget.exercise.name}" ikut terhapus.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(foregroundColor: context.colors.danger),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;
    final bool ok = await context.read<ExerciseController>().delete(
      widget.exercise.id!,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus gerakan')),
      );
    }
  }

  Future<void> _openForm({WorkoutSession? session}) async {
    final SessionSaveResult? result = await AppRouter.push<SessionSaveResult>(
      context,
      SessionFormScreen(
        exercise: widget.exercise,
        session: session,
        exerciseId: widget.exercise.id,
      ),
    );
    if (!mounted || result == null) return;
    await context.read<ExerciseController>().load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: result.prImproved
            ? AppDurations.snackbarPr
            : AppDurations.snackbar,
        content: Text(
          result.prImproved
              ? 'PR baru: ${widget.exercise.name} '
                  '${Formatters.weight(result.bestOneRepMax ?? 0)}'
              : 'Sesi disimpan',
        ),
      ),
    );
  }

  Future<void> _deleteSession(SessionPerformance performance) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Hapus sesi?'),
          content: Text(
            'Sesi ${Formatters.dateLong(performance.date)} dan '
            '${performance.setCount} set akan dihapus.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(foregroundColor: context.colors.danger),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;
    final bool ok = await context.read<SessionController>().delete(
      performance.session.id!,
    );
    if (!mounted) return;
    if (ok) {
      await context.read<ExerciseController>().load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sesi dihapus')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus sesi')),
      );
    }
  }

  Future<void> _showSessionMenu(SessionPerformance performance) async {
    final String? action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) {
        final AppColors colors = context.colors;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Edit sesi'),
                onTap: () => Navigator.of(context).pop('edit'),
              ),
              ListTile(
                leading: Icon(Icons.delete_outline, color: colors.danger),
                title: Text('Hapus sesi',
                    style: TextStyle(color: colors.danger)),
                onTap: () => Navigator.of(context).pop('delete'),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        );
      },
    );
    if (!mounted || action == null) return;
    if (action == 'edit') {
      await _openForm(session: performance.session);
    } else {
      await _deleteSession(performance);
    }
  }

  void _showData(ExerciseHistory history) {
    final List<SessionPerformance> rows = history.performances.reversed
        .toList(growable: false);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (BuildContext context) {
        final AppColors colors = context.colors;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.72,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.xs,
                    AppSpacing.screen,
                    AppSpacing.xs,
                  ),
                  child: Text('Data 1RM', style: context.type.h3),
                ),
                if (rows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.screen),
                    child: Text(
                      'Belum ada data.',
                      style: context.type.body.copyWith(color: colors.textMuted),
                    ),
                  )
                else
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screen,
                        0,
                        AppSpacing.screen,
                        AppSpacing.lg,
                      ),
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              flex: 3,
                              child: Text('TANGGAL',
                                  style: context.type.overline),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text('SET TERBAIK',
                                  style: context.type.overline),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text('1RM',
                                  textAlign: TextAlign.right,
                                  style: context.type.overline),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        for (final SessionPerformance row in rows)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.xs,
                            ),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    Formatters.dateShort(row.date),
                                    style: context.type.body,
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    '${row.bestSet.weightKg.toString().replaceAll('.', ',')} kg '
                                    '× ${row.bestSet.reps}',
                                    style: context.type.caption.copyWith(
                                      color: colors.text,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                        Formatters.weight(row.best1RM),
                                        style: context.type.bodyStrong,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAllPrs(ExerciseHistory history) {
    final List<SetPerformance> prs = history.prEvents.reversed.toList(
      growable: false,
    );
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.6,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.xs,
                    AppSpacing.screen,
                    AppSpacing.xs,
                  ),
                  child: Text('Semua rekor', style: context.type.h3),
                ),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: prs.length,
                    itemBuilder: (BuildContext context, int index) {
                      final SetPerformance pr = prs[index];
                      return ListTile(
                        leading: const Icon(Icons.emoji_events),
                        title: Text(Formatters.dateLong(pr.date)),
                        subtitle: Text(
                          '${pr.weightKg.toString().replaceAll('.', ',')} kg '
                          '× ${pr.reps}',
                        ),
                        trailing: Text(
                          Formatters.weight(pr.oneRepMax),
                          style: context.type.bodyStrong,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final SessionController controller = context.watch<SessionController>();
    final AsyncState<ExerciseHistory> state = controller.state;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(widget.exercise.name, style: context.type.h3),
            Text(widget.exercise.muscleGroup, style: context.type.caption),
          ],
        ),
        actions: <Widget>[
          PopupMenuButton<String>(
            tooltip: 'Menu gerakan',
            onSelected: (String value) {
              if (value == 'edit') {
                _editExercise();
              } else {
                _deleteExercise();
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'edit',
                child: Text('Edit gerakan'),
              ),
              PopupMenuItem<String>(
                value: 'delete',
                child: Text(
                  'Hapus gerakan',
                  style: TextStyle(color: context.colors.danger),
                ),
              ),
            ],
          ),
        ],
      ),
      body: switch (state) {
        AsyncLoading<ExerciseHistory>() => const SkeletonList(rows: 3),
        AsyncError<ExerciseHistory>(:final String message) => ListView(
          padding: const EdgeInsets.only(top: AppSpacing.xl),
          children: <Widget>[
            ErrorState(
              message: message,
              onRetry: () => controller.loadHistory(widget.exercise),
            ),
          ],
        ),
        AsyncData<ExerciseHistory>(data: final ExerciseHistory history) => RefreshIndicator(
          onRefresh: () => controller.loadHistory(widget.exercise),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.xs,
              AppSpacing.screen,
              AppSpacing.xxl,
            ),
            children: <Widget>[
              _Header(history: history),
              const SizedBox(height: AppSpacing.lg),
              if (history.sessions.isEmpty)
                EmptyState(
                  icon: Icons.fitness_center,
                  title: 'Belum ada sesi',
                  message: 'Catat sesi pertama untuk ${widget.exercise.name}.',
                  actionLabel: 'Catat sesi',
                  onAction: () => _openForm(),
                )
              else ...<Widget>[
                GradientCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Perkembangan 1RM',
                              style: context.type.h3,
                            ),
                          ),
                          Text(
                            '${history.chartPoints.length} sesi',
                            style: context.type.caption,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _RangeChips(
                        range: _range,
                        onChanged: (ChartRange range) =>
                            setState(() => _range = range),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Builder(
                        builder: (BuildContext context) {
                          final List<ChartPoint> filtered = filterChartPoints(
                            history.chartPoints,
                            _range,
                          );
                          if (filtered.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.xl,
                              ),
                              child: Column(
                                children: <Widget>[
                                  Text(
                                    'Tidak ada data pada rentang ini.',
                                    style: context.type.caption,
                                  ),
                                  TextButton(
                                    onPressed: () => setState(
                                      () => _range = ChartRange.all,
                                    ),
                                    child: const Text('Tampilkan semua'),
                                  ),
                                ],
                              ),
                            );
                          }
                          return OneRmChart(
                            points: filtered,
                            exerciseName: widget.exercise.name,
                          );
                        },
                      ),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.circle,
                            size: 8,
                            color: context.colors.accent,
                          ),
                          const SizedBox(width: 6),
                          Text('PR', style: context.type.caption),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () => _showData(history),
                            icon: const Icon(Icons.table_rows_outlined, size: 18),
                            label: const Text('Lihat data'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.section),
                if (history.prEvents.isNotEmpty) ...<Widget>[
                  SectionHeader(
                    title: 'Rekor terbaru',
                    actionLabel: history.prEvents.length > 5
                        ? 'Lihat semua'
                        : null,
                    onAction: history.prEvents.length > 5
                        ? () => _showAllPrs(history)
                        : null,
                  ),
                  _PrTimeline(events: history.prEvents.reversed.take(5).toList()),
                  const SizedBox(height: AppSpacing.section),
                ],
                SectionHeader(title: 'Sesi'),
                for (final SessionPerformance performance
                    in history.performances.reversed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _SessionTile(
                      performance: performance,
                      onTap: () => _openForm(session: performance.session),
                      onMenu: () => _showSessionMenu(performance),
                    ),
                  ),
                const SizedBox(height: AppSpacing.xs),
                OutlinedButton.icon(
                  onPressed: () => _openForm(),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Catat sesi lain'),
                ),
              ],
            ],
          ),
        ),
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.history});

  final ExerciseHistory history;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final double? best = history.bestOneRepMax;
    final bool hasPr = history.prEvents.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text('1RM TERBAIK', style: context.type.overline),
            ),
            Text(
              '${history.sessions.length} sesi',
              style: context.type.caption,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomLeft,
                child: Text(
                  best == null ? '—' : Formatters.weight(best),
                  style: context.type.display,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            if (best != null && hasPr)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: const PrBadge(),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          '${history.sessions.length} sesi · '
          '${Formatters.volume(history.totalVolume)} volume',
          style: context.type.caption.copyWith(color: colors.textMuted),
        ),
      ],
    );
  }
}

class _RangeChips extends StatelessWidget {
  const _RangeChips({required this.range, required this.onChanged});

  final ChartRange range;
  final ValueChanged<ChartRange> onChanged;

  static const List<({ChartRange value, String label})> _options =
      <({ChartRange value, String label})>[
        (value: ChartRange.oneMonth, label: '1B'),
        (value: ChartRange.threeMonths, label: '3B'),
        (value: ChartRange.oneYear, label: '1T'),
        (value: ChartRange.all, label: 'Semua'),
      ];

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _options.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (BuildContext context, int index) {
          final ({ChartRange value, String label}) option = _options[index];
          final bool selected = option.value == range;
          return ChoiceChip(
            label: Text(option.label),
            selected: selected,
            showCheckmark: false,
            visualDensity: VisualDensity.compact,
            labelStyle: context.type.caption.copyWith(
              color: selected ? colors.ink : colors.text,
              fontWeight: FontWeight.w600,
            ),
            onSelected: (_) => onChanged(option.value),
          );
        },
      ),
    );
  }
}

class _PrTimeline extends StatelessWidget {
  const _PrTimeline({required this.events});

  final List<SetPerformance> events;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Column(
      children: <Widget>[
        for (final SetPerformance event in events)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: colors.surfaceAlt,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.border, width: AppSize.border),
                  ),
                  child: Icon(
                    Icons.emoji_events,
                    size: 14,
                    color: colors.accent,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${event.weightKg.toString().replaceAll('.', ',')} kg × ${event.reps}',
                        style: context.type.bodyStrong,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        Formatters.dateLong(event.date),
                        style: context.type.caption,
                      ),
                    ],
                  ),
                ),
                Text(
                  Formatters.weight(event.oneRepMax),
                  style: context.type.bodyStrong.copyWith(
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({
    required this.performance,
    required this.onTap,
    required this.onMenu,
  });

  final SessionPerformance performance;
  final VoidCallback onTap;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.xxs,
            AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: colors.border, width: AppSize.border),
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            Formatters.dateShort(performance.date),
                            style: context.type.bodyStrong,
                          ),
                        ),
                        if (performance.hasPr) ...<Widget>[
                          const SizedBox(width: AppSpacing.xs),
                          const PrBadge(small: true),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${performance.setCount} set · '
                      '${Formatters.volume(performance.totalVolume)}',
                      style: context.type.caption,
                    ),
                    if ((performance.session.note ?? '').trim().isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.xxs),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.notes,
                              size: 13,
                              color: colors.textMuted,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              performance.session.note!.trim(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.type.caption.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Text(
                Formatters.weight(performance.best1RM),
                style: context.type.bodyStrong.copyWith(
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              IconButton(
                onPressed: onMenu,
                tooltip: 'Menu sesi',
                iconSize: 20,
                icon: Icon(Icons.more_vert, color: colors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
