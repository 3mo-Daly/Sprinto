import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sprinto/app.dart';
import 'package:sprinto/core/di/injection.dart';
import 'package:sprinto/features/auth/presentation/cubit/auth_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();

  // Kick off the launch auth check once; the splash gate shows until it settles.
  unawaited(getIt<AuthCubit>().checkAuthStatus());

  runApp(const SprintoApp());
}
