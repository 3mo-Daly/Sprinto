import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';

/// The primary call-to-action: the accent gradient with a soft glow.
///
/// When [isLoading] is true the label is swapped for an inline spinner and taps
/// are ignored — this is the in-flight affordance for the auth submit and the
/// add-task button, which keep the surrounding UI interactive.
class PrimaryButton extends StatelessWidget {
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

  static const double _height = 52;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;

    return Opacity(
      opacity: enabled ? 1 : 0.6,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: Glass.accentGradient,
          borderRadius: AppRadius.buttonRadius,
          boxShadow: enabled
              ? <BoxShadow>[
                  BoxShadow(
                    color: context.glass.glow,
                    blurRadius: 20,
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
              onTap: enabled ? onPressed : null,
              child: SizedBox(
                height: _height,
                width: fullWidth ? double.infinity : null,
                child: Center(child: _content(context)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    if (isLoading) {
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
      label,
      style: context.text.labelLarge?.copyWith(
        color: AppColors.white,
        fontSize: 15,
      ),
    );

    if (icon == null) return labelText;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 18, color: AppColors.white),
        const SizedBox(width: AppSpacing.x2),
        labelText,
      ],
    );
  }
}
