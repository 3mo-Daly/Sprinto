import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';

/// A pill filter chip: the accent gradient when selected, a glass surface with a
/// hairline border otherwise. Shared by the Home project filters and the task
/// filters on Project Details so they read identically.
class GlassFilterChip extends StatelessWidget {
  const GlassFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pillRadius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.x4,
            vertical: AppSpacing.x2,
          ),
          decoration: BoxDecoration(
            gradient: selected ? Glass.accentGradient : null,
            color: selected ? null : glass.surfaceStrong,
            borderRadius: AppRadius.pillRadius,
            border: Border.all(
              color: selected ? Colors.transparent : glass.border,
            ),
          ),
          child: Text(
            label,
            style: context.text.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: selected
                  ? context.colors.onPrimary
                  : context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
