import 'package:material_ui/material_ui.dart';

import '../core/app_colors.dart';
import '../core/dimens.dart';
import '../core/app_theme.dart';


/// Section title with an optional trailing text action ("Lihat", "Semua").
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.only(bottom: AppSpacing.sm),
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Padding(
      padding: padding,
      child: Row(
        children: <Widget>[
          Expanded(child: Text(title, style: context.type.h3)),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                ),
                foregroundColor: colors.textMuted,
              ),
              child: Text(actionLabel!, style: context.type.label),
            ),
        ],
      ),
    );
  }
}
