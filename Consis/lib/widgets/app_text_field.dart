import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../core/dimens.dart';

/// Standard 52 dp input: 1 px interactive border, plus a visible 2 px focus
/// ring when active. Error text sits directly under the field.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    this.label,
    this.hint,
    this.errorText,
    this.helperText,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.maxLength,
    this.onChanged,
    this.onSubmitted,
    this.prefixIcon,
    this.suffixIcon,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String? label;
  final String? hint;
  final String? errorText;
  final String? helperText;
  final bool autofocus;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool enabled;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late final FocusNode _focusNode = FocusNode()
    ..addListener(_onFocusChanged);
  bool _focused = false;
  late bool _hasText = widget.controller.text.isNotEmpty;

  void _onFocusChanged() {
    if (_focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final bool hasText = widget.controller.text.isNotEmpty;
    if (hasText != _hasText) setState(() => _hasText = hasText);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    if (widget.label == null) return _field(colors);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(widget.label!, style: context.type.label),
        const SizedBox(height: AppSpacing.xs),
        _field(colors),
      ],
    );
  }

  Widget _field(AppColors colors) {
    final bool showError = widget.errorText != null && widget.errorText!.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(2),
          child: AnimatedContainer(
            duration: AppDurations.fast,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.input + 2),
              border: Border.all(
                color: _focused
                    ? colors.accent.withValues(alpha: 0.45)
                    : Colors.transparent,
                width: AppSize.focusRing,
              ),
            ),
            padding: const EdgeInsets.all(2),
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              autofocus: widget.autofocus,
              enabled: widget.enabled,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              inputFormatters: widget.inputFormatters,
              textCapitalization: widget.textCapitalization,
              maxLength: widget.maxLength,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              style: context.type.body,
              decoration: InputDecoration(
                hintText: widget.hint,
                counterText: '',
                prefixIcon: widget.prefixIcon,
                suffixIcon: widget.suffixIcon,
                errorText: null,
              ),
            ),
          ),
        ),
        if (showError || widget.helperText != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs, left: AppSpacing.xxs),
            child: Row(
              children: <Widget>[
                if (showError) ...<Widget>[
                  Icon(Icons.error_outline, size: 14, color: colors.danger),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Text(
                    showError ? widget.errorText! : widget.helperText!,
                    style: context.type.caption.copyWith(
                      color: showError ? colors.danger : colors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
