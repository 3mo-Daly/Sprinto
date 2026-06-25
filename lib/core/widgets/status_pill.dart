import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/app_typography.dart';
import 'package:sprinto/core/theme/theme_extensions.dart';

/// A soft-tinted status chip.
///
/// Deliberately knows nothing about domain enums — it renders whatever
/// [StatusSwatch] and [label] it is given. Each feature maps its own status
/// enum to a swatch from [AppStatusColors], so colors are never hardcoded at a
/// call site and stay theme-aware.
class StatusPill extends StatelessWidget {
  const StatusPill({
    required this.label,
    required this.swatch,
    this.showDot = true,
    super.key,
  });

  final String label;
  final StatusSwatch swatch;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    // The surface color eases; the label/dot cross-fade. Both only animate when
    // the swatch/label actually change (a status change), so scrolling a list of
    // pills costs nothing.
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x3,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: swatch.surface,
        borderRadius: AppRadius.pillRadius,
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) =>
            FadeTransition(opacity: animation, child: child),
        child: Row(
          key: ValueKey<String>(label),
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (showDot) ...<Widget>[
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: swatch.foreground,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: const TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontSize: 12,
                height: 1,
                fontWeight: AppTypography.semiBold,
              ).copyWith(color: swatch.foreground),
            ),
          ],
        ),
      ),
    );
  }
}
