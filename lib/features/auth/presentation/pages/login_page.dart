import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sprinto/core/router/route_names.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';
import 'package:sprinto/core/utils/validators.dart';
import 'package:sprinto/core/widgets/app_snackbar.dart';
import 'package:sprinto/core/widgets/glass_text_field.dart';
import 'package:sprinto/core/widgets/primary_button.dart';
import 'package:sprinto/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:sprinto/features/auth/presentation/widgets/sprinto_logo.dart';

/// Email + password sign-in. On success the router's redirect routes to Home,
/// so this page never navigates imperatively on auth.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    unawaited(
      context.read<AuthCubit>().login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthCubit, AuthState>(
        // A failed login is an event, not state — show it once from a listener.
        listenWhen: (previous, current) =>
            current.errorMessage != null &&
            previous.errorMessage != current.errorMessage,
        listener: (context, state) =>
            AppSnackbar.showError(context, state.errorMessage!),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.x6,
              AppSpacing.x8,
              AppSpacing.x6,
              AppSpacing.x6,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SizedBox(height: AppSpacing.x8),
                  const SprintoLogo(),
                  const SizedBox(height: AppSpacing.x6),
                  Text('Welcome back', style: context.text.displaySmall),
                  const SizedBox(height: AppSpacing.x2),
                  Text(
                    'Log in to pick up where you left off.',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x8),
                  GlassTextField(
                    controller: _emailController,
                    label: 'Email',
                    hint: 'you@sprinto.app',
                    leadingIcon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const <String>[AutofillHints.email],
                    validator: Validators.email,
                  ),
                  const SizedBox(height: AppSpacing.x4),
                  GlassTextField(
                    controller: _passwordController,
                    label: 'Password',
                    hint: '••••••••',
                    leadingIcon: Icons.lock_outline_rounded,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    autofillHints: const <String>[AutofillHints.password],
                    validator: Validators.password,
                    onSubmitted: (_) => _submit(),
                    trailing: _ObscureToggle(
                      obscured: _obscure,
                      onTap: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x6),
                  BlocSelector<AuthCubit, AuthState, bool>(
                    selector: (state) => state.isSubmitting,
                    builder: (context, isSubmitting) => PrimaryButton(
                      label: 'Log in',
                      isLoading: isSubmitting,
                      onPressed: _submit,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x6),
                  Center(child: _SwitchAuthLink()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ObscureToggle extends StatelessWidget {
  const _ObscureToggle({required this.obscured, required this.onTap});

  final bool obscured;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(
        obscured ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        size: 18,
        color: context.colors.onSurfaceVariant,
      ),
      tooltip: obscured ? 'Show password' : 'Hide password',
    );
  }
}

class _SwitchAuthLink extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(
          "Don't have an account? ",
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        GestureDetector(
          onTap: () => context.go(RouteNames.register),
          child: Text(
            'Sign up',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
