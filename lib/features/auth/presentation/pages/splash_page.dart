import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';
import 'package:sprinto/features/auth/presentation/widgets/sprinto_logo.dart';

/// The launch gate, shown while the auth status is being resolved.
///
/// It holds no logic — the auth check is kicked off once where the global
/// `AuthCubit` is provided, and the router redirects away the instant the status
/// settles.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const SprintoLogo(size: 72),
            const SizedBox(height: AppSpacing.x5),
            Text('Sprinto', style: context.text.displaySmall),
            const SizedBox(height: AppSpacing.x2),
            Text(
              'Calm, focused task management.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.x8),
            SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: context.colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
