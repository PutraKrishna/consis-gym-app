import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/app_router.dart';
import '../core/app_theme.dart';
import '../core/constants.dart';
import '../core/dimens.dart';
import '../core/formatters.dart';
import '../core/muscle_icons.dart';
import '../logic/one_rep_max.dart';
import '../logic/validators.dart';
import '../models/exercise.dart';
import '../models/set_entry.dart';
import '../models/workout_session.dart';
import '../state/exercise_controller.dart';
import '../state/session_controller.dart';
import '../widgets/app_text_field.dart';
import '../widgets/empty_state.dart';
import '../widgets/inline_number_field.dart';
import 'exercise_form_screen.dart';
import 'rest_timer_screen.dart';

class SessionFormScreen extends StatefulWidget {
  const SessionFormScreen({
    super.key,
    this.session,
    this.exercise,
    this.exerciseId,
  });

  /// Present when editing.
  final WorkoutSession? session;

  /// Known exercise when opened from history.
  final Exercise? exercise;

  /// Pre-selected exercise for "Catat Latihan" from a context.
  final int? exerciseId;

  bool get isEditing => session != null;

  @override
  State<SessionFormScreen> createState() => _SessionFormScreenState();
}

class _SessionFormScreenState extends State<SessionFormScreen> {
  late DateTime _date;
  Exercise? _exercise;
  final List<_SetDraft> _drafts = <_SetDraft>[];
  final TextEditingController _note = TextEditingController();
  bool _saving = false;
  bool _dirty = false;
  bool _prefilled = false;
  double? _bestBefore;
  final LayerLink _oneRmLink = LayerLink();
  OverlayEntry? _oneRmEntry;
  bool _oneRmOpen = false;

  List<String> _errors = <String>[];

  @override
  void initState() {
    super.initState();
    _date = widget.session?.date ?? DateTime.now();
    _note.text = widget.session?.note ?? '';
    _exercise = widget.exercise;
    if (widget.session != null) {
      for (final SetEntry set in widget.session!.sets) {
        _drafts.add(
          _SetDraft(
            weight: _formatInput(set.weightKg),
            reps: set.reps.toString(),
            onChanged: _markDirty,
          ),
        );
      }
    }
    Future<void>.microtask(_initialise);
  }

  Future<void> _initialise() async {
    final ExerciseController exercises = context.read<ExerciseController>();
    final SessionController sessions = context.read<SessionController>();
    if (exercises.state.hasData == false) await exercises.load();

    if (_exercise == null && widget.exerciseId != null) {
      _exercise = exercises.summaryFor(widget.exerciseId!)?.exercise;
    }

    final Exercise? exercise = _exercise;
    if (exercise?.id != null) {
      _bestBefore = await sessions.bestBeforeSession(
        exerciseId: exercise!.id!,
        date: _date,
        createdAt: widget.session?.createdAt,
        excludeSessionId: widget.session?.id,
      );
    }

    if (widget.session == null) {
      if (exercise?.id != null) {
        await _prefillFromLatest(exercise!);
      } else if (exercises.all.length == 1) {
        _exercise = exercises.all.single.exercise;
        await _prefillFromLatest(_exercise!);
      }
    }

    if (_drafts.isEmpty) {
      _drafts.add(_SetDraft(onChanged: _markDirty));
    }
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _prefillFromLatest(Exercise exercise) async {
    final SessionController sessions = context.read<SessionController>();
    final WorkoutSession? latest = await sessions.latest(exercise.id!);
    if (latest != null && latest.sets.isNotEmpty && _drafts.isEmpty) {
      for (final SetEntry set in latest.sets) {
        _drafts.add(
          _SetDraft(
            weight: _formatInput(set.weightKg),
            reps: set.reps.toString(),
            onChanged: _markDirty,
          ),
        );
      }
      _prefilled = true;
    }
  }

  String _formatInput(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toString().replaceAll('.', ',');
  }

  void _markDirty() {
    if (!_dirty) _dirty = true;
    setState(() {});
  }

  @override
  void dispose() {
    final OverlayEntry? entry = _oneRmEntry;
    _oneRmEntry = null;
    if (entry != null) entry.remove();
    for (final _SetDraft draft in _drafts) {
      draft.dispose();
    }
    _note.dispose();
    super.dispose();
  }

  Future<void> _refreshBestBefore() async {
    final int? exerciseId = _exercise?.id;
    if (exerciseId == null) {
      if (mounted) setState(() => _bestBefore = null);
      return;
    }
    final double? best = await context.read<SessionController>()
        .bestBeforeSession(
          exerciseId: exerciseId,
          date: _date,
          createdAt: widget.session?.createdAt,
          excludeSessionId: widget.session?.id,
        );
    if (!mounted) return;
    setState(() => _bestBefore = best);
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year, now.month, now.day),
      helpText: 'Tanggal sesi',
    );
    if (picked == null) return;
    setState(() {
      _date = picked;
      _dirty = true;
    });
    await _refreshBestBefore();
  }

  Future<void> _pickExercise() async {
    final ExerciseController exercises = context.read<ExerciseController>();
    if (exercises.state.hasData == false) await exercises.load();
    if (!mounted) return;

    if (exercises.all.isEmpty) {
      final bool? add = await showModalBottomSheet<bool>(
        context: context,
        showDragHandle: true,
        builder: (BuildContext context) {
          return SafeArea(
            child: EmptyState(
              icon: Icons.fitness_center,
              title: 'Belum ada gerakan',
              message: 'Tambahkan gerakan dulu untuk mencatat sesi.',
              actionLabel: 'Tambah gerakan',
              onAction: () => Navigator.of(context).pop(true),
            ),
          );
        },
      );
      if (add == true && mounted) {
        await AppRouter.push<bool>(context, const ExerciseFormScreen());
        if (!mounted) return;
        await exercises.load();
        if (!mounted) return;
        await _pickExercise();
      }
      return;
    }

    final Exercise? picked = await showModalBottomSheet<Exercise>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.7,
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
                    AppSpacing.sm,
                  ),
                  child: Text('Pilih gerakan', style: context.type.h3),
                ),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: exercises.all.length,
                    itemBuilder: (BuildContext context, int index) {
                      final ExerciseSummary summary = exercises.all[index];
                      final AppColors colors = context.colors;
                      return ListTile(
                        leading: Icon(
                          muscleGroupIcon(summary.exercise.muscleGroup),
                          color: colors.textMuted,
                        ),
                        title: Text(summary.exercise.name),
                        subtitle: Text(summary.exercise.muscleGroup),
                        trailing: summary.bestOneRepMax == null
                            ? null
                            : Text(
                                Formatters.weight(summary.bestOneRepMax!),
                                style: context.type.caption,
                              ),
                        onTap: () => Navigator.of(context).pop(summary.exercise),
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
    if (picked == null || !mounted) return;

    final bool changed = _exercise?.id != picked.id;
    setState(() {
      _exercise = picked;
      if (changed) {
        _prefilled = false;
        for (final _SetDraft draft in _drafts) {
          draft.dispose();
        }
        _drafts.clear();
      }
      _dirty = true;
    });
    _bestBefore = await context.read<SessionController>().bestBeforeSession(
      exerciseId: picked.id!,
      date: _date,
      createdAt: widget.session?.createdAt,
      excludeSessionId: widget.session?.id,
    );
    if (!mounted) return;
    if (_drafts.isEmpty) {
      await _prefillFromLatest(picked);
      if (!mounted) return;
      setState(() {
        if (_drafts.isEmpty) {
          _drafts.add(_SetDraft(onChanged: _markDirty));
        }
      });
    }
  }

  void _addSet({bool focus = true}) {
    HapticFeedback.selectionClick();
    final _SetDraft draft = _SetDraft(onChanged: _markDirty);
    setState(() {
      _drafts.add(draft);
      _dirty = true;
    });
    if (focus) {
      Future<void>.microtask(draft.weightFocus.requestFocus);
    }
  }

  void _removeSet(int index) {
    if (index < 0 || index >= _drafts.length) return;
    final _SetDraft draft = _drafts[index];
    setState(() {
      _drafts.removeAt(index);
      _dirty = true;
    });
    draft.dispose();
  }

  void _focusNextRep(int index) {
    if (index < _drafts.length) _drafts[index].repsFocus.requestFocus();
  }

  void _focusNextSet(int index) {
    if (index + 1 < _drafts.length) {
      _drafts[index + 1].weightFocus.requestFocus();
    } else {
      _addSet();
    }
  }

  List<SetEntry> _validSets() {
    final List<SetEntry> sets = <SetEntry>[];
    for (int i = 0; i < _drafts.length; i++) {
      final _SetDraft draft = _drafts[i];
      final String? weightError = validateWeight(draft.weight.text);
      final String? repsError = validateReps(draft.reps.text);
      if (weightError == null && repsError == null) {
        sets.add(
          SetEntry(
            setIndex: i + 1,
            weightKg: parseWeight(draft.weight.text)!,
            reps: int.parse(draft.reps.text.trim()),
          ),
        );
      }
    }
    return sets;
  }

  /// Marks each set that would hold the record, in row order.
  List<bool> _rowPrFlags() {
    double? best = _bestBefore;
    final List<bool> flags = <bool>[];
    for (final _SetDraft draft in _drafts) {
      final String? weightError = validateWeight(draft.weight.text);
      final String? repsError = validateReps(draft.reps.text);
      if (weightError != null || repsError != null) {
        flags.add(false);
        continue;
      }
      final double rm = estimateOneRepMax(
        parseWeight(draft.weight.text)!,
        int.parse(draft.reps.text.trim()),
      );
      final bool pr = best == null || rm > best;
      if (pr) best = rm;
      flags.add(pr);
    }
    return flags;
  }

  double? _candidatePr() {
    double? best = _bestBefore;
    for (final SetEntry set in _validSets()) {
      final double rm = set.oneRepMax;
      if (best == null || rm > best) best = rm;
    }
    return best == _bestBefore ? null : best;
  }

  Future<void> _save() async {
    final List<String> errors = <String>[];
    if (_exercise == null) errors.add('Pilih gerakan terlebih dahulu');
    final List<SetEntry> sets = _validSets();
    if (sets.isEmpty) errors.add('Tambahkan minimal 1 set yang valid');
    if (sets.length != _drafts.length) {
      errors.add('Periksa beban dan repetisi setiap set');
    }
    errors.addAll(<String>[
      if (validateSessionDate(_date) != null) validateSessionDate(_date)!,
      if (validateNote(_note.text) != null) validateNote(_note.text)!,
    ]);
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;

    setState(() => _saving = true);
    final SessionController controller = context.read<SessionController>();
    final WorkoutSession session = WorkoutSession(
      id: widget.session?.id,
      exerciseId: _exercise!.id!,
      date: _date,
      note: _note.text.trim().isEmpty ? null : _note.text.trim(),
      sets: sets,
      createdAt: widget.session?.createdAt ?? DateTime.now(),
    );

    try {
      final SessionSaveResult result = await controller.save(session);
      if (!mounted) return;
      Navigator.of(context).pop(result);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errors = <String>['Gagal menyimpan sesi. Coba lagi.'];
      });
    }
  }

  Future<void> _delete() async {
    final WorkoutSession? session = widget.session;
    if (session?.id == null) return;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Hapus sesi?'),
          content: const Text('Set pada sesi ini ikut terhapus.'),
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
    final bool ok = await context.read<SessionController>().delete(session!.id!);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus sesi')),
      );
    }
  }

  Future<void> _confirmDiscard() async {
    final bool? leave = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Buang perubahan?'),
          content: const Text('Perubahan pada sesi ini belum disimpan.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(foregroundColor: context.colors.danger),
              child: const Text('Tinggalkan'),
            ),
          ],
        );
      },
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  void _toggleOneRmHelp() {
    if (_oneRmOpen) {
      _closeOneRmHelp();
      return;
    }
    final OverlayEntry entry = OverlayEntry(
      builder: (BuildContext overlayContext) {
        return Stack(
          children: <Widget>[
            Positioned.fill(
              child: GestureDetector(
                key: const Key('onerm-help-barrier'),
                behavior: HitTestBehavior.opaque,
                onTap: _closeOneRmHelp,
              ),
            ),
            CompositedTransformFollower(
              link: _oneRmLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.topRight,
              followerAnchor: Alignment.bottomRight,
              offset: const Offset(0, -8),
              child: Material(
                type: MaterialType.transparency,
                child: const _OneRmHintBubble(),
              ),
            ),
          ],
        );
      },
    );
    _oneRmEntry = entry;
    setState(() => _oneRmOpen = true);
    Overlay.of(context, rootOverlay: true).insert(entry);
  }

  void _closeOneRmHelp() {
    final OverlayEntry? entry = _oneRmEntry;
    if (entry == null) return;
    _oneRmEntry = null;
    entry.remove();
    if (mounted) setState(() => _oneRmOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final List<bool> prFlags = _rowPrFlags();
    final List<SetEntry> valid = _validSets();
    final double volume = valid.fold<double>(
      0,
      (sum, set) => sum + set.weightKg * set.reps,
    );
    final double? candidate = _candidatePr();

    return PopScope(
      canPop: !_dirty || _saving,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.isEditing ? 'Edit Sesi' : 'Catat Sesi'),
          actions: <Widget>[
            if (widget.isEditing)
              IconButton(
                onPressed: _saving ? null : _delete,
                tooltip: 'Hapus sesi',
                icon: Icon(Icons.delete_outline, color: colors.danger),
              ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.xs,
            AppSpacing.screen,
            AppSpacing.xxl,
          ),
          children: <Widget>[
            _PickerCard(
              icon: Icons.calendar_today_outlined,
              label: 'Tanggal',
              value: Formatters.dateLong(_date),
              onTap: _pickDate,
            ),
            const SizedBox(height: AppSpacing.sm),
            _PickerCard(
              icon: Icons.fitness_center,
              label: 'Gerakan',
              value: _exercise == null
                  ? 'Pilih gerakan'
                  : '${_exercise!.name} · ${_exercise!.muscleGroup}',
              muted: _exercise == null,
              onTap: _pickExercise,
            ),
            if (_prefilled) ...<Widget>[
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: <Widget>[
                  Icon(Icons.replay, size: 14, color: colors.textMuted),
                  const SizedBox(width: 4),
                  Text(
                    'Sama seperti terakhir',
                    style: context.type.caption,
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: <Widget>[
                SizedBox(
                  width: 26,
                  child: Text('SET', style: context.type.overline),
                ),
                Expanded(
                  child: Text('BEBAN × REP', style: context.type.overline),
                ),
                Text('1RM', style: context.type.overline),
                CompositedTransformTarget(
                  link: _oneRmLink,
                  child: IconButton(
                    onPressed: _toggleOneRmHelp,
                    tooltip: 'Apa itu 1RM?',
                    padding: EdgeInsets.zero,
                    iconSize: 20,
                    style: IconButton.styleFrom(
                      foregroundColor: _oneRmOpen
                          ? colors.accent
                          : colors.text,
                      minimumSize: const Size(44, 44),
                      maximumSize: const Size(44, 44),
                      padding: EdgeInsets.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.help_outline),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            for (int i = 0; i < _drafts.length; i++) ...<Widget>[
              _SetRow(
                key: ObjectKey(_drafts[i]),
                index: i + 1,
                draft: _drafts[i],
                isPr: prFlags[i],
                onRemove: () => _removeSet(i),
                onWeightSubmitted: () => _focusNextRep(i),
                onRepsSubmitted: () => _focusNextSet(i),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            TextButton.icon(
              onPressed: () => _addSet(),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Tambah set'),
              style: TextButton.styleFrom(
                minimumSize: const Size(AppSize.minTouch, 44),
                foregroundColor: colors.text,
              ),
            ),
            if (candidate != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: <Widget>[
                  Icon(Icons.emoji_events, size: 18, color: colors.accent),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'Potensi PR ${Formatters.weight(candidate)}',
                    style: context.type.bodyStrong,
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            _TimerStrip(),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _note,
              label: 'Catatan',
              hint: 'Opsional, mis. tempo, RPE, atau catatan form',
              maxLength: kMaxSessionNoteLength,
              textInputAction: TextInputAction.newline,
              onChanged: (_) => _markDirty(),
            ),
            if (_errors.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              for (final String error in _errors)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        Icons.error_outline,
                        size: 16,
                        color: colors.danger,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          error,
                          style: context.type.caption.copyWith(
                            color: colors.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '${valid.length} set · ${Formatters.volume(volume)}',
                      style: context.type.bodyStrong.copyWith(
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  ),
                  Text(
                    _exercise?.name ?? '',
                    style: context.type.caption,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          widget.isEditing ? 'Simpan Perubahan' : 'Simpan Sesi',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SetDraft {
  _SetDraft({
    String weight = '',
    String reps = '',
    this.onChanged,
  }) {
    weightController.text = weight;
    repsController.text = reps;
    weightController.addListener(_notify);
    repsController.addListener(_notify);
  }

  final TextEditingController weightController = TextEditingController();
  final TextEditingController repsController = TextEditingController();
  final FocusNode weightFocus = FocusNode();
  final FocusNode repsFocus = FocusNode();
  final VoidCallback? onChanged;

  TextEditingController get weight => weightController;
  TextEditingController get reps => repsController;

  void _notify() => onChanged?.call();

  void dispose() {
    weightController.dispose();
    repsController.dispose();
    weightFocus.dispose();
    repsFocus.dispose();
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({
    super.key,
    required this.index,
    required this.draft,
    required this.isPr,
    required this.onRemove,
    required this.onWeightSubmitted,
    required this.onRepsSubmitted,
  });

  final int index;
  final _SetDraft draft;
  final bool isPr;
  final VoidCallback onRemove;
  final VoidCallback onWeightSubmitted;
  final VoidCallback onRepsSubmitted;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final String? weightError = validateWeight(draft.weight.text);
    final String? repsError = validateReps(draft.reps.text);
    final bool hasInput =
        draft.weight.text.isNotEmpty && draft.reps.text.isNotEmpty;
    final bool valid = weightError == null && repsError == null && hasInput;
    final double? rm = valid
        ? estimateOneRepMax(
            parseWeight(draft.weight.text)!,
            int.parse(draft.reps.text.trim()),
          )
        : null;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.input),
        border: Border.all(color: colors.border, width: AppSize.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              SizedBox(
                width: 26,
                child: Text(
                  '$index',
                  textAlign: TextAlign.center,
                  style: context.type.bodyStrong.copyWith(
                    color: colors.textMuted,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 4),
              InlineNumberField(
                controller: draft.weight,
                focusNode: draft.weightFocus,
                semanticLabel: 'Beban set $index',
                textStyle: context.type.setValue,
                onChanged: (_) => draft.onChanged?.call(),
                onSubmitted: (_) => onWeightSubmitted(),
              ),
              const SizedBox(width: 2),
              Text(
                'kg',
                style: context.type.caption.copyWith(fontSize: 11),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  '×',
                  style: context.type.caption.copyWith(
                    color: colors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ),
              InlineNumberField(
                controller: draft.reps,
                focusNode: draft.repsFocus,
                semanticLabel: 'Repetisi set $index',
                textStyle: context.type.setValue,
                keyboardType: TextInputType.number,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                onChanged: (_) => draft.onChanged?.call(),
                onSubmitted: (_) => onRepsSubmitted(),
              ),
              const SizedBox(width: 2),
              Text(
                'rep',
                style: context.type.caption.copyWith(fontSize: 11),
              ),
              const Spacer(),
              if (rm == null)
                Text('—', style: context.type.rmInline.copyWith(color: colors.textMuted))
              else
                Text(
                  Formatters.weight(rm),
                  style: context.type.rmInline.copyWith(color: colors.accent),
                ),
              SizedBox(
                width: 44,
                height: 44,
                child: IconButton(
                  onPressed: onRemove,
                  tooltip: 'Hapus set $index',
                  iconSize: 18,
                  padding: EdgeInsets.zero,
                  icon: Icon(Icons.close, color: colors.textMuted),
                ),
              ),
            ],
          ),
          if (isPr) ...<Widget>[
            Padding(
              padding: const EdgeInsets.only(
                left: 30,
                top: AppSpacing.xxs,
                bottom: AppSpacing.xxs,
              ),
              child: Row(
                children: <Widget>[
                  Icon(Icons.emoji_events, size: 14, color: colors.accent),
                  const SizedBox(width: 6),
                  Text(
                    'Personal Record · ${Formatters.weight(rm ?? 0)}',
                    style: context.type.caption.copyWith(
                      color: colors.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (hasInput && !valid) ...<Widget>[
            Padding(
              padding: const EdgeInsets.only(left: 30, top: 2),
              child: Text(
                weightError ?? repsError!,
                style: context.type.caption.copyWith(color: colors.danger),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PickerCard extends StatelessWidget {
  const _PickerCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.muted = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(AppRadius.input),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: colors.border, width: AppSize.border),
            borderRadius: BorderRadius.circular(AppRadius.input),
          ),
          child: Row(
            children: <Widget>[
              Icon(icon, size: AppSize.iconInline, color: colors.textMuted),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(label.toUpperCase(), style: context.type.overline),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: context.type.bodyStrong.copyWith(
                        color: muted ? colors.textMuted : colors.text,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 20, color: colors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimerStrip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => AppRouter.push<void>(
          context,
          const RestTimerScreen(showBack: true),
        ),
        borderRadius: BorderRadius.circular(AppRadius.input),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            children: <Widget>[
              Icon(Icons.timer_outlined, size: AppSize.iconInline, color: colors.textMuted),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Istirahat $kDefaultRestSeconds d',
                  style: context.type.body,
                ),
              ),
              Icon(Icons.chevron_right, size: 20, color: colors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Speech-bubble hint shown above the 1RM help button. The palette is
/// inverted (accent background, ink text) so it pops without adding colour.
class _OneRmHintBubble extends StatelessWidget {
  const _OneRmHintBubble();

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    const double width = 286;
    const double tailHeight = 10;

    return Semantics(
      container: true,
      liveRegion: true,
      label:
          'Apa itu 1RM? Perkiraan beban terberat yang bisa kamu angkat sekali. '
          'Consis memakai rumus Epley, yaitu beban dikali satu plus repetisi '
          'dibagi tiga puluh. Misalnya 100 kg kali 10 sama dengan 133,3 kg.',
      child: ExcludeSemantics(
        child: SizedBox(
          width: width,
          child: CustomPaint(
            painter: _HintBubblePainter(
              color: colors.accent,
              tailCenterX: width - 22,
              tailHeight: tailHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.sm + tailHeight,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Apa itu 1RM?',
                    style: context.type.label.copyWith(
                      color: colors.ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Perkiraan beban terberat yang bisa kamu angkat sekali. '
                    'Consis memakai rumus Epley, yaitu beban × '
                    '(1 + repetisi/30). Misalnya 100 kg × 10 = 133,3 kg.',
                    style: context.type.caption.copyWith(
                      color: colors.ink.withValues(alpha: 0.78),
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HintBubblePainter extends CustomPainter {
  const _HintBubblePainter({
    required this.color,
    required this.tailCenterX,
    required this.tailHeight,
  });

  final Color color;
  final double tailCenterX;
  final double tailHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final double bodyBottom = size.height - tailHeight;
    final Path bubble = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, bodyBottom),
          const Radius.circular(AppRadius.input),
        ),
      );
    const double halfBase = 6.5;
    const double tipHalf = 1.5;
    const double tipRadiusY = 1.8;
    final Path tail = Path()
      ..moveTo(tailCenterX - halfBase, bodyBottom - 0.5)
      ..lineTo(tailCenterX - tipHalf, size.height - tipRadiusY)
      ..cubicTo(
        tailCenterX - tipHalf,
        size.height - 0.5,
        tailCenterX - 0.8,
        size.height,
        tailCenterX,
        size.height,
      )
      ..cubicTo(
        tailCenterX + 0.8,
        size.height,
        tailCenterX + tipHalf,
        size.height - 0.5,
        tailCenterX + tipHalf,
        size.height - tipRadiusY,
      )
      ..lineTo(tailCenterX + halfBase, bodyBottom - 0.5)
      ..close();
    final Path shape = Path.combine(PathOperation.union, bubble, tail);

    canvas.drawShadow(shape, const Color(0xCC000000), 10, true);
    canvas.drawPath(
      shape,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(covariant _HintBubblePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.tailCenterX != tailCenterX ||
        oldDelegate.tailHeight != tailHeight;
  }
}
