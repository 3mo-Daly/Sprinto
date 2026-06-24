import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';

/// A secondary, low-emphasis button: a translucent glass fill with a hairline
/// border and no glow. Pairs with the primary button for secondary actions.
class GhostButton extends StatelessWidget {
  const GhostButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.fullWidth = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool fullWidth;

  static const double _height = 52;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: glass.surfaceStrong,
        borderRadius: AppRadius.buttonRadius,
        border: Border.all(color: glass.border),
      ),
      child: ClipRRect(
        borderRadius: AppRadius.buttonRadius,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              height: _height,
              width: fullWidth ? double.infinity : null,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (icon != null) ...<Widget>[
                      Icon(icon, size: 18, color: context.colors.onSurface),
                      const SizedBox(width: AppSpacing.x2),
                    ],
                    Text(
                      label,
                      style: context.text.labelLarge?.copyWith(fontSize: 15),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
