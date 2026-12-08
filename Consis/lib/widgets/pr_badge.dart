import 'package:material_ui/material_ui.dart';

import '../core/app_colors.dart';
import '../core/dimens.dart';
import '../core/app_theme.dart';


/// White pill with a trophy. Never colour-only: always includes the "PR" text.
class PrBadge extends StatelessWidget {
  const PrBadge({super.key, this.label = 'PR', this.small = false});

  final String label;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? AppSpacing.xs : AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: colors.accent,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.emoji_events,
            size: small ? 12 : 14,
            color: colors.ink,
            semanticLabel: 'Trofi',
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: context.type.overline.copyWith(
              color: colors.ink,
              fontSize: small ? 10 : 11,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}
