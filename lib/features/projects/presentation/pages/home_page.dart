import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';
import 'package:sprinto/features/auth/domain/entities/user.dart';
import 'package:sprinto/features/auth/presentation/cubit/auth_cubit.dart';

/// The authenticated landing screen.
///
/// At this build stage it confirms the auth loop end-to-end: it greets the
/// signed-in user (read from the global [AuthCubit]) and offers sign-out. The
/// project list, search, and the shared bottom nav are added in the projects
/// phase; sign-out moves to the Profile tab once that exists.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthCubit, User?>((cubit) => cubit.state.user);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Signed in as',
                          style: context.text.labelMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.x1),
                        Text(
                          user?.name ?? 'there',
                          style: context.text.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => context.read<AuthCubit>().logout(),
                    icon: const Icon(Icons.logout_rounded),
                    tooltip: 'Log out',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
