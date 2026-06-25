import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';

/// A labelled glass input with an accent focus ring.
///
/// The label sits above the field (not floating) to match the design system,
/// and a soft accent ring appears on focus. Validation is delegated to
/// [validator] so it composes inside a [Form].
class GlassTextField extends StatefulWidget {
  const GlassTextField({
    required this.controller,
    required this.label,
    this.hint,
    this.leadingIcon,
    this.trailing,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onSubmitted,
    this.enabled = true,
    this.autofillHints,
    this.maxLines = 1,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? leadingIcon;
  final Widget? trailing;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final Iterable<String>? autofillHints;
  final int maxLines;

  @override
  State<GlassTextField> createState() => _GlassTextFieldState();
}

class _GlassTextFieldState extends State<GlassTextField> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus != _focused) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final accent = context.colors.primary;
    final iconColor = _focused ? accent : AppColors.lightTextMuted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: AppSpacing.x2),
          child: Text(
            widget.label.toUpperCase(),
            style: context.text.labelMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            borderRadius: AppRadius.buttonRadius,
            boxShadow: _focused
                ? <BoxShadow>[
                    // Mimics the design's `0 0 0 4px accent-soft` focus ring.
                    BoxShadow(
                      color: context.colors.primaryContainer,
                      spreadRadius: 4,
                    ),
                  ]
                : null,
          ),
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            obscureText: widget.obscureText,
            maxLines: widget.obscureText ? 1 : widget.maxLines,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            validator: widget.validator,
            onFieldSubmitted: widget.onSubmitted,
            enabled: widget.enabled,
            autofillHints: widget.autofillHints,
            style: context.text.bodyMedium,
            cursorColor: accent,
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: context.text.bodyMedium?.copyWith(
                color: AppColors.lightTextMuted,
              ),
              filled: true,
              fillColor: glass.surfaceStrong,
              prefixIcon: widget.leadingIcon == null
                  ? null
                  : Icon(widget.leadingIcon, size: 18, color: iconColor),
              suffixIcon: widget.trailing,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.x4,
                vertical: AppSpacing.x4,
              ),
              border: _border(glass.border),
              enabledBorder: _border(glass.border),
              focusedBorder: _border(accent, width: 1.5),
              errorBorder: _border(AppColors.statusError),
              focusedErrorBorder: _border(AppColors.statusError, width: 1.5),
              disabledBorder: _border(glass.border),
              errorStyle: context.text.bodySmall?.copyWith(
                color: AppColors.statusError,
              ),
            ),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: AppRadius.buttonRadius,
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
