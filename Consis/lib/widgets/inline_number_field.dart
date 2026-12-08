import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_colors.dart';
import '../core/dimens.dart';

/// Borderless number input that reads as text while idle.
///
/// Width follows its content so `100` and `102,5` leave no dead space. Focus
/// shows the only box the design allows: fill + 1 px border + 2 px ring.
class InlineNumberField extends StatefulWidget {
  const InlineNumberField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.semanticLabel,
    required this.textStyle,
    this.keyboardType = const TextInputType.numberWithOptions(decimal: true),
    this.inputFormatters,
    this.textAlign = TextAlign.left,
    this.minWidth = 24,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String semanticLabel;
  final TextStyle textStyle;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextAlign textAlign;
  final double minWidth;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  @override
  State<InlineNumberField> createState() => _InlineNumberFieldState();
}

class _InlineNumberFieldState extends State<InlineNumberField> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChanged);
    widget.controller.addListener(_onTextChanged);
  }

  void _onFocusChanged() {
    if (_focused != widget.focusNode.hasFocus) {
      setState(() => _focused = widget.focusNode.hasFocus);
    }
  }

  void _onTextChanged() => setState(() {});

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChanged);
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  double _width(BuildContext context) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: widget.controller.text.isEmpty ? '0' : widget.controller.text,
        style: widget.textStyle,
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    return (painter.width + 14).clamp(widget.minWidth, 140);
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Semantics(
      label: widget.semanticLabel,
      textField: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AnimatedContainer(
            duration: AppDurations.fast,
            padding: const EdgeInsets.all(AppSize.focusRing),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.badge + 2),
              border: Border.all(
                color: _focused
                    ? colors.accent.withValues(alpha: 0.45)
                    : Colors.transparent,
                width: AppSize.focusRing,
              ),
            ),
            child: AnimatedContainer(
              duration: AppDurations.fast,
              width: _width(context),
              height: AppSize.setInputHeight,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _focused ? colors.surfaceAlt : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.badge),
                border: Border.all(
                  color: _focused ? colors.borderInteractive : Colors.transparent,
                  width: AppSize.border,
                ),
              ),
              child: TextField(
                controller: widget.controller,
                focusNode: widget.focusNode,
                enabled: widget.enabled,
                keyboardType: widget.keyboardType,
                inputFormatters: widget.inputFormatters,
                textAlign: widget.textAlign,
                textAlignVertical: TextAlignVertical.center,
                style: widget.textStyle,
                cursorColor: colors.accent,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                decoration: const InputDecoration(
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
