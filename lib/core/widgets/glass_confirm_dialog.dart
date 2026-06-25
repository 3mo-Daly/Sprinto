import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';

/// A glass confirmation dialog for destructive actions.
///
/// Returns `true` when confirmed. The confirm action is styled rose to signal
/// that it cannot be undone.
abstract final class GlassConfirmDialog {
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Delete',
    String cancelLabel = 'Cancel',
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => _GlassConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
      ),
    );
    return result ?? false;
  }
}

class _GlassConfirmDialog extends StatelessWidget {
  const _GlassConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(AppSpacing.x6),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.x6),
        decoration: BoxDecoration(
          color: Color.alphaBlend(glass.surfaceStrong, context.colors.surface),
          borderRadius: AppRadius.cardRadius,
          border: Border.all(color: glass.border),
          boxShadow: glass.elevationStrong,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: context.text.titleLarge),
            const SizedBox(height: AppSpacing.x2),
            Text(
              message,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.x6),
            Row(
              children: <Widget>[
                Expanded(
                  child: _DialogButton(
                    label: cancelLabel,
                    onTap: () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: AppSpacing.x3),
                Expanded(
                  child: _DialogButton(
                    label: confirmLabel,
                    destructive: true,
                    onTap: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final color = destructive
        ? AppColors.statusError
        : context.colors.onSurface;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.buttonRadius,
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: destructive ? context.status.error.surface : glass.surface,
            borderRadius: AppRadius.buttonRadius,
            border: Border.all(
              color: destructive
                  ? AppColors.statusError.withValues(alpha: 0.35)
                  : glass.border,
            ),
          ),
          child: Text(
            label,
            style: context.text.labelLarge?.copyWith(
              color: color,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}
