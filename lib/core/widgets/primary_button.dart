import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';

/// The primary call-to-action: the accent gradient with a soft glow.
///
/// When [isLoading] is true the label is swapped for an inline spinner and taps
/// are ignored — this is the in-flight affordance for the auth submit and the
/// add-task button, which keep the surrounding UI interactive. Pressing scales
/// the button down slightly and lifts the glow for tactile feedback.
class PrimaryButton extends StatefulWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  static const double _height = 52;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.isLoading;

    return AnimatedScale(
      scale: _pressed ? 0.97 : 1,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Opacity(
        opacity: enabled ? 1 : 0.6,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: Glass.accentGradient,
            borderRadius: AppRadius.buttonRadius,
            boxShadow: enabled
                ? <BoxShadow>[
                    BoxShadow(
                      color: context.glass.glow,
                      blurRadius: _pressed ? 28 : 20,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: ClipRRect(
            borderRadius: AppRadius.buttonRadius,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: enabled ? widget.onPressed : null,
                onHighlightChanged: enabled
                    ? (value) => setState(() => _pressed = value)
                    : null,
                child: SizedBox(
                  height: _height,
                  width: widget.fullWidth ? double.infinity : null,
                  child: Center(child: _content(context)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    if (widget.isLoading) {
      return const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.4,
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
        ),
      );
    }

    final labelText = Text(
      widget.label,
      style: context.text.labelLarge?.copyWith(
        color: AppColors.white,
        fontSize: 15,
      ),
    );

    if (widget.icon == null) return labelText;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(widget.icon, size: 18, color: AppColors.white),
        const SizedBox(width: AppSpacing.x2),
        labelText,
      ],
    );
  }
}
