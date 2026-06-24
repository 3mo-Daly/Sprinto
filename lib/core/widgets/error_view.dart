import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';
import 'package:sprinto/core/widgets/glass_card.dart';
import 'package:sprinto/core/widgets/primary_button.dart';

/// The whole-screen failure frame, shown when there is no data to fall back on.
///
/// It renders the human-readable [message] the Cubit carries (built in the data
/// layer) and wires [onRetry] back to the screen's Cubit — the widget never
/// inspects status codes or composes error copy itself.
class ErrorView extends StatelessWidget {
  const ErrorView({
    required this.message,
    required this.onRetry,
    super.key,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.x6),
        child: GlassCard(
          strong: true,
          padding: const EdgeInsets.all(AppSpacing.x6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: context.status.error.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.cloud_off_rounded,
                  size: 30,
                  color: AppColors.statusError,
                ),
              ),
              const SizedBox(height: AppSpacing.x4),
              Text(
                'Something went wrong',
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
              const SizedBox(height: AppSpacing.x5),
              PrimaryButton(
                label: 'Retry',
                icon: Icons.refresh_rounded,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
