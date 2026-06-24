import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';

/// Transient, in-context feedback (a rose error or an emerald success).
///
/// Always fired from a `BlocListener`, never a `BlocBuilder`: a snackbar is an
/// event, not a piece of state, so rebuilding the tree must not re-show it.
abstract final class AppSnackbar {
  /// Shows a rose error snackbar — used for failed mutations and offline writes.
  static void showError(BuildContext context, String message) {
    _show(context, message, AppColors.statusError, Icons.error_outline_rounded);
  }

  /// Shows an emerald success snackbar — used to confirm a completed action.
  static void showSuccess(BuildContext context, String message) {
    _show(context, message, AppColors.statusDone, Icons.check_circle_outline);
  }

  static void _show(
    BuildContext context,
    String message,
    Color accent,
    IconData icon,
  ) {
    final glass = context.glass;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          margin: const EdgeInsets.all(AppSpacing.x4),
          padding: EdgeInsets.zero,
          content: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.x4,
              vertical: AppSpacing.x3,
            ),
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                glass.surfaceStrong,
                context.colors.surface,
              ),
              borderRadius: AppRadius.buttonRadius,
              border: Border.all(color: accent.withValues(alpha: 0.35)),
              boxShadow: glass.elevation,
            ),
            child: Row(
              children: <Widget>[
                Icon(icon, color: accent, size: 20),
                const SizedBox(width: AppSpacing.x3),
                Expanded(
                  child: Text(message, style: context.text.bodyMedium),
                ),
              ],
            ),
          ),
        ),
      );
  }
}
