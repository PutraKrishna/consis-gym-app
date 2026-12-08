import 'package:material_ui/material_ui.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../core/dimens.dart';
import '../core/formatters.dart';
import '../core/muscle_icons.dart';
import '../state/exercise_controller.dart';

/// 72 dp list card: numbers win over the name (best 1RM on the trailing edge).
class ExerciseTile extends StatelessWidget {
  const ExerciseTile({
    super.key,
    required this.summary,
    required this.onTap,
    required this.onMenu,
  });

  final ExerciseSummary summary;
  final VoidCallback onTap;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final String? best = summary.bestOneRepMax == null
        ? null
        : Formatters.weight(summary.bestOneRepMax!);

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.xxs),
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
                  muscleGroupIcon(summary.exercise.muscleGroup),
                  size: AppSize.iconInline,
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      summary.exercise.name,
                      style: context.type.bodyStrong,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${summary.exercise.muscleGroup} · '
                      '${summary.sessionCount} sesi',
                      style: context.type.caption,
                    ),
                  ],
                ),
              ),
              if (best != null)
                Text(
                  best,
                  style: context.type.bodyStrong.copyWith(
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              Icon(Icons.chevron_right, size: 20, color: colors.textMuted),
              IconButton(
                onPressed: onMenu,
                tooltip: 'Menu ${summary.exercise.name}',
                iconSize: 20,
                constraints: const BoxConstraints(
                  minWidth: AppSize.minTouch,
                  minHeight: AppSize.minTouch,
                ),
                icon: Icon(Icons.more_vert, color: colors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
