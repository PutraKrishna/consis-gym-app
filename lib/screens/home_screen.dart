import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/app_router.dart';
import '../core/async_state.dart';
import '../core/dimens.dart';
import '../core/app_theme.dart';

import '../core/formatters.dart';
import '../models/exercise.dart';
import '../state/exercise_controller.dart';
import '../state/home_controller.dart';
import '../state/profile_controller.dart';
import '../state/session_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/gradient_card.dart';
import '../widgets/consistency_heatmap.dart';
import '../widgets/pr_badge.dart';
import '../widgets/press_scale.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/section_header.dart';
import '../widgets/skeleton.dart';
import '../widgets/sparkline.dart';
import '../widgets/theme_toggle.dart';
import 'exercise_history_screen.dart';
import 'profile_screen.dart';
import 'session_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenExercises,
    required this.onOpenTimer,
  });

  final VoidCallback onOpenExercises;
  final VoidCallback onOpenTimer;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(context.read<HomeController>().load);
    Future<void>.microtask(context.read<ExerciseController>().load);
    Future<void>.microtask(context.read<ProfileController>().load);
  }

  Future<void> _openSession() async {
    final ExerciseController exercises = context.read<ExerciseController>();
    if (exercises.all.isEmpty) {
      final int inserted = await exercises.seedExamples();
      if (!mounted) return;
      if (inserted > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('6 gerakan contoh ditambahkan')),
        );
      }
      return;
    }
    final SessionSaveResult? result = await AppRouter.push<SessionSaveResult>(
      context,
      const SessionFormScreen(),
    );
    if (!mounted) return;
    if (result != null) {
      final String name =
          exercises.summaryFor(result.exerciseId)?.exercise.name ?? 'Latihan';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: result.prImproved
              ? AppDurations.snackbarPr
              : AppDurations.snackbar,
          content: Text(
            result.prImproved
                ? 'PR baru: $name ${Formatters.weight(result.bestOneRepMax ?? 0)}'
                : 'Sesi disimpan',
          ),
        ),
      );
      await exercises.load();
      if (!mounted) return;
      await context.read<HomeController>().load();
    }
  }

  Future<void> _openHistory(Exercise exercise) async {
    await AppRouter.push<void>(context, ExerciseHistoryScreen(exercise: exercise));
    if (!mounted) return;
    await context.read<HomeController>().load();
  }

  Future<void> _seed() async {
    final int inserted = await context.read<ExerciseController>().seedExamples();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          inserted > 0
              ? '$inserted gerakan contoh ditambahkan'
              : 'Gerakan contoh sudah ada',
        ),
      ),
    );
    await context.read<HomeController>().load();
  }

  @override
  Widget build(BuildContext context) {
    final HomeController controller = context.watch<HomeController>();
    final AsyncState<HomeData> state = controller.state;
    final AppColors colors = context.colors;

    return SafeArea(
      bottom: false,
      child: switch (state) {
        AsyncLoading<HomeData>() => const SkeletonHome(),
        AsyncError<HomeData>(:final String message) => ListView(
          padding: const EdgeInsets.only(top: AppSpacing.xl),
          children: <Widget>[
            ErrorState(message: message, onRetry: controller.load),
          ],
        ),
        AsyncData<HomeData>(:final HomeData data) => RefreshIndicator(
          onRefresh: controller.load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.xs,
              AppSpacing.screen,
              AppSpacing.navClearance,
            ),
            children: <Widget>[
              _Header(data: data),              const SizedBox(height: AppSpacing.lg),
              _WeeklyHero(
                data: data,
                onEmptyPrimary: data.exerciseCount == 0 ? _seed : _openSession,
                onEmptySecondary: data.exerciseCount == 0
                    ? widget.onOpenExercises
                    : _seed,
              ),
              const SizedBox(height: AppSpacing.cardGap),
              PressScale(
                pressedScale: 0.985,
                child: _CatatCard(onTap: _openSession),
              ),
              const SizedBox(height: AppSpacing.cardGap),
              Row(
                children: <Widget>[
                  Expanded(
                    child: PressScale(
                      pressedScale: 0.97,
                      child: _QuickAction(
                        icon: Icons.fitness_center,
                        label: 'Gerakan',
                        onTap: widget.onOpenExercises,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.cardGap),
                  Expanded(
                    child: PressScale(
                      pressedScale: 0.97,
                      child: _QuickAction(
                        icon: Icons.timer_outlined,
                        label: 'Timer',
                        onTap: widget.onOpenTimer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.section),
              if (data.hasSessions) ...<Widget>[
                SectionHeader(
                  title: 'Konsistensi',
                ),
                GradientCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: ConsistencyHeatmap(data: data.consistency),
                ),
                const SizedBox(height: AppSpacing.section),
              ],
              if (data.latestPr != null) ...<Widget>[
                SectionHeader(
                  title: 'PR terbaru',
                  actionLabel: 'Lihat',
                  onAction: () => _openPr(data),
                ),
                PressScale(
                  pressedScale: 0.98,
                  child: _PrCard(
                    pr: data.latestPr!,
                    onTap: () => _openPr(data),
                  ),
                ),
                const SizedBox(height: AppSpacing.section),
              ],
              SectionHeader(
                title: 'Sesi terakhir',
                actionLabel: data.recentSessions.isEmpty ? null : 'Semua',
                onAction: data.recentSessions.isEmpty
                    ? null
                    : widget.onOpenExercises,
              ),
              if (data.recentSessions.isEmpty)
                Text(
                  'Belum ada sesi tercatat.',
                  style: context.type.body.copyWith(color: colors.textMuted),
                )
              else
                for (final RecentSessionSummary session in data.recentSessions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: PressScale(
                      pressedScale: 0.98,
                      child: _RecentTile(
                        session: session,
                        onTap: () => _openRecent(session),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      },
    );
  }

  Future<void> _openPr(HomeData data) async {
    final ExerciseController exercises = context.read<ExerciseController>();
    final ExerciseSummary? summary = exercises.summaryFor(
      data.latestPr!.exerciseId,
    );
    if (summary != null) await _openHistory(summary.exercise);
  }

  Future<void> _openRecent(RecentSessionSummary recent) async {
    final ExerciseController exercises = context.read<ExerciseController>();
    final ExerciseSummary? summary = exercises.summaryFor(
      recent.session.exerciseId,
    );
    if (summary != null) await _openHistory(summary.exercise);
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.data});

  final HomeData data;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final ProfileController profile = context.watch<ProfileController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                Formatters.dateOverline(DateTime.now()),
                style: context.type.overline,
              ),
            ),
            const ThemeToggle(),
            const SizedBox(width: AppSpacing.xs),
            ProfileAvatar(
              name: profile.name,
              photoPath: profile.photoPath,
              onTap: () => _openProfile(context),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text('Halo, ${profile.name}', style: context.type.h1),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          'Latih. Catat. Konsisten.',
          style: context.type.body.copyWith(color: colors.textMuted),
        ),
      ],
    );
  }

  Future<void> _openProfile(BuildContext context) async {
    final bool? saved = await AppRouter.push<bool>(
      context,
      const ProfileScreen(),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil disimpan')),
      );
    }
  }
}

class _WeeklyHero extends StatelessWidget {
  const _WeeklyHero({
    required this.data,
    required this.onEmptyPrimary,
    required this.onEmptySecondary,
  });

  final HomeData data;
  final VoidCallback onEmptyPrimary;
  final VoidCallback onEmptySecondary;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final WeeklyStatsView? stats = data.weekly.isEmpty
        ? null
        : WeeklyStatsView(
            volume: data.weekly.volume,
            delta: data.weekly.deltaPercent,
            sessions: data.weekly.sessions,
            sets: data.weekly.sets,
            prs: data.weekly.prs,
            daily: data.weekly.elapsedDailyVolume,
          );

    return GradientCard(
      semanticLabel: stats == null
          ? 'Belum ada latihan minggu ini'
          : 'Volume minggu ini ${Formatters.volume(stats.volume)}',
      child: stats == null
          ? EmptyState(
              icon: Icons.fitness_center,
              title: 'Belum ada latihan minggu ini.',
              message: 'Mulai dari sesi pertama, yuk.',
              actionLabel: data.exerciseCount == 0
                  ? 'Isi contoh gerakan'
                  : 'Catat sesi pertama',
              onAction: onEmptyPrimary,
              secondaryLabel: data.exerciseCount == 0
                  ? 'Tambah gerakan'
                  : 'Isi contoh gerakan',
              onSecondary: onEmptySecondary,
              padded: false,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text('VOLUME MINGGU INI',
                          style: context.type.overline),
                    ),
                    _DeltaChip(percent: stats.delta),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(Formatters.volume(stats.volume), style: context.type.h1),
                const SizedBox(height: AppSpacing.sm),
                Sparkline(
                  values: stats.daily,
                  semanticLabel:
                      'Volume harian minggu ini, total ${Formatters.volume(stats.volume)}',
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${stats.sessions} sesi · ${stats.sets} set · ${stats.prs} PR',
                  style: context.type.caption.copyWith(color: colors.textMuted),
                ),
              ],
            ),
    );
  }
}

class WeeklyStatsView {
  const WeeklyStatsView({
    required this.volume,
    required this.delta,
    required this.sessions,
    required this.sets,
    required this.prs,
    required this.daily,
  });

  final double volume;
  final double? delta;
  final int sessions;
  final int sets;
  final int prs;
  final List<double> daily;
}

class _DeltaChip extends StatelessWidget {
  const _DeltaChip({required this.percent});

  final double? percent;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 2),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: colors.border, width: AppSize.border),
      ),
      child: Text(
        Formatters.signedPercent(percent),
        style: context.type.label.copyWith(fontSize: 12),
      ),
    );
  }
}

class _CatatCard extends StatelessWidget {
  const _CatatCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Semantics(
      button: true,
      label: 'Catat Latihan',
      child: Material(
        color: colors.accent,
        borderRadius: BorderRadius.circular(AppRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              children: <Widget>[
                Icon(Icons.add, color: colors.ink, size: AppSize.iconAction),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Catat Latihan',
                    style: context.type.bodyStrong.copyWith(color: colors.ink),
                  ),
                ),
                Icon(Icons.arrow_forward, color: colors.ink, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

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
          height: 62,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            border: Border.all(color: colors.border, width: AppSize.border),
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Row(
            children: <Widget>[
              Icon(icon, size: AppSize.iconInline, color: colors.textMuted),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  label,
                  style: context.type.bodyStrong,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrCard extends StatelessWidget {
  const _PrCard({required this.pr, required this.onTap});

  final PrHighlight pr;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return GradientCard(
      highlighted: true,
      onTap: onTap,
      semanticLabel:
          'PR ${pr.exerciseName}, ${Formatters.weight(pr.oneRepMax)}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.surfaceAlt,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.border,
                    width: AppSize.border,
                  ),
                ),
                child: Icon(
                  Icons.emoji_events,
                  color: colors.accent,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  pr.exerciseName,
                  style: context.type.bodyStrong,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              const PrBadge(),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  Formatters.dateShort(pr.date),
                  style: context.type.caption.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ),
              Text(
                Formatters.weight(pr.oneRepMax),
                style: context.type.h3,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecentTile extends StatelessWidget {
  const _RecentTile({required this.session, required this.onTap});

  final RecentSessionSummary session;
  final VoidCallback onTap;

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
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: colors.border, width: AppSize.border),
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.surfaceAlt,
                  borderRadius: BorderRadius.circular(AppRadius.badge),
                ),
                child: Icon(
                  Icons.fitness_center,
                  size: AppSize.iconInline,
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(session.exerciseName, style: context.type.bodyStrong),
                    const SizedBox(height: 2),
                    Text(
                      '${Formatters.relativeDate(session.session.date)} · '
                      '${session.session.sets.length} set',
                      style: context.type.caption,
                    ),
                  ],
                ),
              ),
              Text(
                Formatters.weight(session.bestOneRepMax),
                style: context.type.bodyStrong.copyWith(
                  fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: AppSpacing.xxs),
              Icon(Icons.chevron_right, size: 20, color: colors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
