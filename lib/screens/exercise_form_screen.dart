import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../core/constants.dart';
import '../core/dimens.dart';
import '../core/muscle_icons.dart';
import '../logic/validators.dart';
import '../models/exercise.dart';
import '../state/exercise_controller.dart';
import '../widgets/app_text_field.dart';

class ExerciseFormScreen extends StatefulWidget {
  const ExerciseFormScreen({super.key, this.exercise});

  final Exercise? exercise;

  bool get isEditing => exercise != null;

  @override
  State<ExerciseFormScreen> createState() => _ExerciseFormScreenState();
}

class _ExerciseFormScreenState extends State<ExerciseFormScreen> {
  late final TextEditingController _name;
  String? _group;
  String? _nameError;
  String? _groupError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.exercise?.name ?? '');
    _group = widget.exercise?.muscleGroup;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String? nameError = validateExerciseName(_name.text);
    final String? groupError = validateMuscleGroup(_group);
    setState(() {
      _nameError = nameError;
      _groupError = groupError;
    });
    if (nameError != null || groupError != null) return;

    setState(() => _saving = true);
    final ExerciseController controller = context.read<ExerciseController>();
    final Exercise exercise =
        widget.exercise?.copyWith(
          name: _name.text.trim(),
          muscleGroup: _group,
        ) ??
        Exercise(
          name: _name.text.trim(),
          muscleGroup: _group!,
          createdAt: DateTime.now(),
        );

    final String? error = await controller.save(exercise);
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      setState(() => _nameError = error);
      return;
    }
    Navigator.of(context).pop(true);
  }

  Future<void> _delete() async {
    final Exercise? exercise = widget.exercise;
    if (exercise?.id == null) return;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Hapus gerakan?'),
          content: Text(
            'Semua sesi dan set untuk "${exercise!.name}" ikut terhapus.',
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
      exercise!.id!,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus gerakan')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Gerakan' : 'Gerakan Baru'),
        actions: <Widget>[
          if (widget.isEditing)
            IconButton(
              onPressed: _saving ? null : _delete,
              tooltip: 'Hapus gerakan',
              icon: Icon(Icons.delete_outline, color: colors.danger),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.sm,
          AppSpacing.screen,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          AppTextField(
            controller: _name,
            label: 'Nama gerakan',
            hint: 'Bench Press',
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            maxLength: kMaxExerciseNameLength,
            errorText: _nameError,
            helperText: 'Contoh: Bench Press',
            onChanged: (_) {
              if (_nameError != null) setState(() => _nameError = null);
            },
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Kelompok otot', style: context.type.label),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              for (final String group in kMuscleGroups)
                _GroupChip(
                  group: group,
                  selected: _group == group,
                  onTap: () {
                    setState(() {
                      _group = group;
                      _groupError = null;
                    });
                  },
                ),
            ],
          ),
          if (_groupError != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: <Widget>[
                Icon(Icons.error_outline, size: 14, color: colors.danger),
                const SizedBox(width: 4),
                Text(
                  _groupError!,
                  style: context.type.caption.copyWith(color: colors.danger),
                ),
              ],
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.xs,
          AppSpacing.screen,
          AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
        ),
        child: FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Simpan Gerakan'),
        ),
      ),
    );
  }
}

class _GroupChip extends StatelessWidget {
  const _GroupChip({
    required this.group,
    required this.selected,
    required this.onTap,
  });

  final String group;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return ChoiceChip(
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
      avatar: Icon(
        muscleGroupIcon(group),
        size: 18,
        color: selected ? colors.ink : colors.textMuted,
      ),
      label: Text(group),
      labelStyle: context.type.label.copyWith(
        color: selected ? colors.ink : colors.text,
      ),
      side: BorderSide(
        color: selected ? colors.accent : colors.borderInteractive,
        width: AppSize.border,
      ),
    );
  }
}
