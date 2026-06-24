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
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x3,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: swatch.surface,
        borderRadius: AppRadius.pillRadius,
      ),
      child: Row(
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
    );
  }
}
