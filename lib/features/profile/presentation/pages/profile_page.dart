import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';
import 'package:sprinto/core/widgets/glass_card.dart';
import 'package:sprinto/features/auth/domain/entities/user.dart';
import 'package:sprinto/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:sprinto/features/profile/presentation/widgets/theme_mode_selector.dart';

/// The You tab: the signed-in user's identity and appearance settings.
///
/// Deliberately data-layer-free — it reads the current user from [AuthCubit] and
/// drives the ThemeCubit. It never re-fetches a user we already hold.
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
            _Identity(user: user),
            const SizedBox(height: AppSpacing.x8),
            const _SectionLabel('Appearance'),
            const SizedBox(height: AppSpacing.x2),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const _IconChip(icon: Icons.palette_outlined),
                      const SizedBox(width: AppSpacing.x3),
                      Text('Theme', style: context.text.bodyLarge),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.x4),
                  const ThemeModeSelector(),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.x6),
            _LogoutButton(onTap: () => context.read<AuthCubit>().logout()),
            const SizedBox(height: AppSpacing.x5),
            Center(
              child: Text(
                'Sprinto · v1.0.0',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Identity extends StatelessWidget {
  const _Identity({required this.user});

  final User? user;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Container(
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
            user?.initials ?? '?',
            style: context.text.displaySmall?.copyWith(color: AppColors.white),
          ),
        ),
        const SizedBox(height: AppSpacing.x4),
        Text(user?.name ?? 'Sprinto user', style: context.text.headlineSmall),
        const SizedBox(height: AppSpacing.x1),
        Text(
          user?.email ?? '',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text.toUpperCase(),
        style: context.text.labelMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _IconChip extends StatelessWidget {
  const _IconChip({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.colors.primaryContainer,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, size: 18, color: context.colors.primary),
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
