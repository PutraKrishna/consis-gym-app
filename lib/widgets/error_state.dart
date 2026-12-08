import 'package:material_ui/material_ui.dart';

import '../core/app_colors.dart';
import '../core/dimens.dart';
import '../core/app_theme.dart';


/// Error state with no stack traces: icon, message and a retry action.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    this.message = 'Gagal memuat data. Coba lagi.',
    required this.onRetry,
    this.compact = false,
  });

  final String message;
  final VoidCallback onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Container(
      width: double.infinity,
      margin: EdgeInsets.all(compact ? 0 : AppSpacing.screen),
      padding: const EdgeInsets.all(AppSpacing.card),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: colors.border, width: AppSize.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.error_outline, size: 28, color: colors.danger),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            style: context.type.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton(
            onPressed: onRetry,
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: colors.borderInteractive,
                width: AppSize.border,
              ),
            ),
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }
}
