import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';
import 'package:sprinto/features/auth/domain/entities/user.dart';
import 'package:sprinto/features/auth/presentation/cubit/auth_cubit.dart';

/// The You tab: the signed-in user's identity and sign-out.
///
/// Intentionally thin — it reads the current user from [AuthCubit] and never
/// re-fetches. The theme toggle and settings rows are added in the profile
/// phase, where this screen drives the ThemeCubit.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthCubit, User?>((cubit) => cubit.state.user);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPad,
            AppSpacing.x6,
            AppSpacing.screenPad,
            AppSpacing.bottomNavInset,
          ),
          children: <Widget>[
            Center(
              child: Column(
                children: <Widget>[
                  _Avatar(initials: user?.initials ?? '?'),
                  const SizedBox(height: AppSpacing.x4),
                  Text(
                    user?.name ?? 'Sprinto user',
                    style: context.text.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.x1),
                  Text(
                    user?.email ?? '',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.x8),
            _LogoutButton(onTap: () => context.read<AuthCubit>().logout()),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      height: 88,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: Glass.accentGradient,
        boxShadow: <BoxShadow>[
          BoxShadow(color: context.glass.glow, blurRadius: 22),
        ],
      ),
      child: Text(
        initials,
        style: context.text.displaySmall?.copyWith(color: AppColors.white),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.buttonRadius,
        child: Container(
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.status.error.surface,
            borderRadius: AppRadius.buttonRadius,
            border: Border.all(
              color: AppColors.statusError.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.logout_rounded,
                size: 18,
                color: AppColors.statusError,
              ),
              const SizedBox(width: AppSpacing.x2),
              Text(
                'Log out',
                style: context.text.labelLarge?.copyWith(
                  color: AppColors.statusError,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
