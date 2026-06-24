import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';
import 'package:sprinto/core/widgets/primary_button.dart';

/// The empty-data illustration frame.
///
/// `empty` is a first-class state in this app — emitted when a load succeeds but
/// returns no rows — so each screen passes its own copy and (optionally) a
/// create action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.x8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _Illustration(icon: icon),
            const SizedBox(height: AppSpacing.x6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.text.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.x2),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            if (actionLabel != null && onAction != null) ...<Widget>[
              const SizedBox(height: AppSpacing.x6),
              PrimaryButton(
                label: actionLabel!,
                icon: Icons.add_rounded,
                onPressed: onAction,
                fullWidth: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The gradient-glow halo behind a frosted icon tile.
class _Illustration extends StatelessWidget {
  const _Illustration({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    return SizedBox(
      width: 132,
      height: 132,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: <Color>[
                  AppColors.violet500.withValues(alpha: 0.18),
                  AppColors.violet500.withValues(alpha: 0),
                ],
              ),
            ),
            child: const SizedBox.expand(),
          ),
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: glass.surfaceStrong,
              borderRadius: BorderRadius.circular(AppRadius.sheet),
              border: Border.all(color: glass.border),
              boxShadow: glass.elevation,
            ),
            child: Icon(icon, size: 42, color: context.colors.primary),
          ),
        ],
      ),
    );
  }
}
