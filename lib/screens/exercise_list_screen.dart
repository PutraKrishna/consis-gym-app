import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/app_router.dart';
import '../core/app_theme.dart';
import '../core/async_state.dart';
import '../core/constants.dart';
import '../core/dimens.dart';
import '../state/exercise_controller.dart';
import '../widgets/app_text_field.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/exercise_tile.dart';
import '../widgets/press_scale.dart';
import '../widgets/skeleton.dart';
import 'exercise_form_screen.dart';
import 'exercise_history_screen.dart';

class ExerciseListScreen extends StatefulWidget {
  const ExerciseListScreen({super.key});

  @override
  State<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends State<ExerciseListScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(context.read<ExerciseController>().load);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openForm({int? exerciseId}) async {
    final ExerciseController controller = context.read<ExerciseController>();
    final summary = exerciseId == null ? null : controller.summaryFor(exerciseId);
    await AppRouter.push<bool>(
      context,
      ExerciseFormScreen(exercise: summary?.exercise),
    );
  }

  Future<void> _confirmDelete(ExerciseSummary summary) async {
    final ExerciseController controller = context.read<ExerciseController>();
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Hapus gerakan?'),
          content: Text(
            'Semua sesi dan set untuk "${summary.exercise.name}" ikut terhapus. '
            'Tindakan ini tidak bisa dibatalkan.',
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
    if (confirmed != true) return;
    final bool ok = await controller.delete(summary.exercise.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Gerakan dihapus' : 'Gagal menghapus gerakan'),
      ),
    );
  }

  Future<void> _showMenu(ExerciseSummary summary) async {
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
                title: const Text('Edit gerakan'),
                onTap: () => Navigator.of(context).pop('edit'),
              ),
              ListTile(
                leading: Icon(Icons.delete_outline, color: colors.danger),
                title: Text('Hapus gerakan',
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
      await _openForm(exerciseId: summary.exercise.id);
    } else if (action == 'delete') {
      await _confirmDelete(summary);
    }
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
  }

  @override
  Widget build(BuildContext context) {
    final ExerciseController controller = context.watch<ExerciseController>();
    final AppColors colors = context.colors;
    final AsyncState<List<ExerciseSummary>> state = controller.state;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: state.hasData
          ? FloatingActionButton.extended(
              onPressed: () => _openForm(),
              backgroundColor: colors.accent,
              foregroundColor: colors.ink,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.input),
              ),
              icon: const Icon(Icons.add, size: 20),
              label: Text(
                'Gerakan',
                style: context.type.label.copyWith(color: colors.ink),
              ),
            )
          : null,
      body: SafeArea(
        bottom: false,
        child: switch (state) {
          AsyncLoading<List<ExerciseSummary>>() => Column(
            children: <Widget>[
              _Header(onAdd: () => _openForm()),
              const Expanded(child: SkeletonList()),
            ],
          ),
          AsyncError<List<ExerciseSummary>>(:final String message) => Column(
            children: <Widget>[
              _Header(onAdd: () => _openForm()),
              Expanded(
                child: ErrorState(message: message, onRetry: controller.load),
              ),
            ],
          ),
          AsyncData<List<ExerciseSummary>>() => Column(
            children: <Widget>[
              _Header(onAdd: () => _openForm()),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screen,
                ),
                child: AppTextField(
                  controller: _search,
                  hint: 'Cari gerakan…',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  textInputAction: TextInputAction.search,
                  onChanged: controller.setQuery,
                  suffixIcon: controller.query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Hapus pencarian',
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            _search.clear();
                            controller.setQuery('');
                          },
                        ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _GroupFilter(controller: controller),
              const SizedBox(height: AppSpacing.xs),
              Expanded(
                child: _Body(
                  controller: controller,
                  onSeed: _seed,
                  onAdd: () => _openForm(),
                  onMenu: _showMenu,
                ),
              ),
            ],
          ),
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.sm,
      ),
      child: Row(
        children: <Widget>[
          Expanded(child: Text('Gerakan', style: context.type.h1)),
          IconButton(
            onPressed: onAdd,
            tooltip: 'Tambah gerakan',
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

class _GroupFilter extends StatelessWidget {
  const _GroupFilter({required this.controller});

  final ExerciseController controller;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final List<String?> groups = <String?>[null, ...kMuscleGroups];
    return SizedBox(
      height: AppSize.chipHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
        itemCount: groups.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (BuildContext context, int index) {
          final String? group = groups[index];
          final bool selected = controller.muscleFilter == group;
          return ChoiceChip(
            label: Text(group ?? 'Semua'),
            selected: selected,
            showCheckmark: false,
            side: BorderSide(
              color: selected ? colors.accent : colors.borderInteractive,
              width: AppSize.border,
            ),
            labelStyle: context.type.label.copyWith(
              color: selected ? colors.ink : colors.text,
            ),
            onSelected: (_) => controller.setMuscleFilter(group),
          );
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.controller,
    required this.onSeed,
    required this.onAdd,
    required this.onMenu,
  });

  final ExerciseController controller;
  final Future<void> Function() onSeed;
  final VoidCallback onAdd;
  final Future<void> Function(ExerciseSummary) onMenu;

  @override
  Widget build(BuildContext context) {
    final List<ExerciseSummary> visible = controller.visible;
    final bool empty = controller.all.isEmpty;

    if (empty) {
      return ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.navClearanceFab),
        children: <Widget>[
          EmptyState(
            icon: Icons.fitness_center,
            title: 'Belum ada gerakan',
            message: 'Tambahkan gerakan pertama atau isi contoh untuk mulai.',
            actionLabel: 'Tambah gerakan',
            onAction: onAdd,
            secondaryLabel: 'Isi 6 contoh',
            onSecondary: onSeed,
          ),
        ],
      );
    }

    if (visible.isEmpty) {
      return ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.navClearanceFab),
        children: <Widget>[
          EmptyState(
            icon: Icons.search_off,
            title: 'Tidak ada gerakan yang cocok',
            message: 'Coba kata kunci lain atau hapus filter.',
            actionLabel: 'Hapus filter',
            onAction: controller.clearFilters,
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.xs,
        AppSpacing.screen,
        AppSpacing.navClearanceFab,
      ),
      itemCount: visible.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (BuildContext context, int index) {
        final ExerciseSummary summary = visible[index];
        return PressScale(
          pressedScale: 0.98,
          child: ExerciseTile(
            summary: summary,
            onTap: () => AppRouter.push<void>(
              context,
              ExerciseHistoryScreen(exercise: summary.exercise),
            ),
            onMenu: () => onMenu(summary),
          ),
        );
      },
    );
  }
}
