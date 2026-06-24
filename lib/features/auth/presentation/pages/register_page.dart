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

/// Account creation. Mirrors the login page; the router routes to Home on
/// success.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    unawaited(
      context.read<AuthCubit>().register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthCubit, AuthState>(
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
                  const SizedBox(height: AppSpacing.x6),
                  const SprintoLogo(),
                  const SizedBox(height: AppSpacing.x6),
                  Text('Create account', style: context.text.displaySmall),
                  const SizedBox(height: AppSpacing.x2),
                  Text(
                    'Start organizing your work in minutes.',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x8),
                  GlassTextField(
                    controller: _nameController,
                    label: 'Full name',
                    hint: 'Maya Okafor',
                    leadingIcon: Icons.person_outline_rounded,
                    textInputAction: TextInputAction.next,
                    autofillHints: const <String>[AutofillHints.name],
                    validator: Validators.name,
                  ),
                  const SizedBox(height: AppSpacing.x4),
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
                    hint: 'At least 6 characters',
                    leadingIcon: Icons.lock_outline_rounded,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    autofillHints: const <String>[AutofillHints.newPassword],
                    validator: Validators.password,
                    onSubmitted: (_) => _submit(),
                    trailing: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 18,
                        color: context.colors.onSurfaceVariant,
                      ),
                      tooltip: _obscure ? 'Show password' : 'Hide password',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x6),
                  BlocSelector<AuthCubit, AuthState, bool>(
                    selector: (state) => state.isSubmitting,
                    builder: (context, isSubmitting) => PrimaryButton(
                      label: 'Sign up',
                      isLoading: isSubmitting,
                      onPressed: _submit,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x4),
                  Text(
                    'By signing up you agree to our Terms & Privacy Policy.',
                    textAlign: TextAlign.center,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x4),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          'Already have an account? ',
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => context.go(RouteNames.login),
                          child: Text(
                            'Log in',
                            style: context.text.bodyMedium?.copyWith(
                              color: context.colors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
