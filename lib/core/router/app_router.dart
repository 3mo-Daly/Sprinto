import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sprinto/core/di/injection.dart';
import 'package:sprinto/core/router/route_names.dart';
import 'package:sprinto/core/widgets/scaffold_with_nav.dart';
import 'package:sprinto/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:sprinto/features/auth/presentation/pages/login_page.dart';
import 'package:sprinto/features/auth/presentation/pages/register_page.dart';
import 'package:sprinto/features/auth/presentation/pages/splash_page.dart';
import 'package:sprinto/features/profile/presentation/pages/profile_page.dart';
import 'package:sprinto/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:sprinto/features/projects/presentation/pages/home_page.dart';
import 'package:sprinto/features/projects/presentation/project_details_args.dart';
import 'package:sprinto/features/tasks/presentation/cubit/tasks_cubit.dart';
import 'package:sprinto/features/tasks/presentation/pages/project_details_page.dart';

/// Owns the app's [GoRouter] and its single, centralized auth redirect.
///
/// Login, logout, and a networking-triggered `SessionExpired` all flow through
/// the global [AuthCubit]; bridging its stream into `refreshListenable` means
/// every one of those re-evaluates routing in exactly one place.
class AppRouter {
  AppRouter(this._authCubit);

  final AuthCubit _authCubit;

  late final GoRouter router = GoRouter(
    initialLocation: RouteNames.splash,
    refreshListenable: _GoRouterRefreshStream(_authCubit.stream),
    redirect: _redirect,
    routes: <RouteBase>[
      GoRoute(
        path: RouteNames.splash,
        pageBuilder: (context, state) => _fadePage(const SplashPage(), state),
      ),
      GoRoute(
        path: RouteNames.login,
        pageBuilder: (context, state) => _fadePage(const LoginPage(), state),
      ),
      GoRoute(
        path: RouteNames.register,
        pageBuilder: (context, state) => _fadePage(const RegisterPage(), state),
      ),
      // Tabs share the floating glass nav via the shell; only the body swaps.
      ShellRoute(
        builder: (context, state, child) => ScaffoldWithNav(child: child),
        routes: <RouteBase>[
          GoRoute(
            path: RouteNames.home,
            pageBuilder: (context, state) => _fadePage(
              // ProjectsCubit is scoped to this route and disposed with it.
              BlocProvider<ProjectsCubit>(
                create: (_) {
                  final cubit = getIt<ProjectsCubit>();
                  unawaited(cubit.loadProjects());
                  return cubit;
                },
                child: const HomePage(),
              ),
              state,
            ),
          ),
          GoRoute(
            path: RouteNames.profile,
            pageBuilder: (context, state) =>
                _fadePage(const ProfilePage(), state),
          ),
        ],
      ),
      // Pushed above the shell (full screen, nav hidden) for the hero transition.
      // The Project is handed over via `extra`; without it we bounce to Home.
      GoRoute(
        path: RouteNames.projectDetails,
        redirect: (context, state) =>
            state.extra is ProjectDetailsArgs ? null : RouteNames.home,
        pageBuilder: (context, state) {
          final args = state.extra! as ProjectDetailsArgs;
          return _fadePage(
            // Share the Home-scoped ProjectsCubit (so edits/deletes reflect
            // there) and scope a TasksCubit to this route with the project id.
            BlocProvider<ProjectsCubit>.value(
              value: args.projectsCubit,
              child: BlocProvider<TasksCubit>(
                create: (_) {
                  final cubit = getIt<TasksCubit>(param1: args.project.id);
                  unawaited(cubit.loadTasks());
                  return cubit;
                },
                child: ProjectDetailsPage(projectId: args.project.id),
              ),
            ),
            state,
          );
        },
      ),
    ],
  );

  /// The guard. `unknown` parks on splash; `unauthenticated` is confined to the
  /// auth pages; `authenticated` is bounced off splash/auth onto Home.
  String? _redirect(BuildContext context, GoRouterState state) {
    final status = _authCubit.state.status;
    final location = state.matchedLocation;
    final atSplash = location == RouteNames.splash;
    final atAuth =
        location == RouteNames.login || location == RouteNames.register;

    switch (status) {
      case AuthStatus.unknown:
        return atSplash ? null : RouteNames.splash;
      case AuthStatus.unauthenticated:
        return atAuth ? null : RouteNames.login;
      case AuthStatus.authenticated:
        return atSplash || atAuth ? RouteNames.home : null;
    }
  }
}

/// A consistent fade transition for every route.
CustomTransitionPage<void> _fadePage(Widget child, GoRouterState state) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 250),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
        child: child,
      );
    },
  );
}

/// Bridges a [Stream] (here, `AuthCubit.stream`) to a [Listenable] so GoRouter
/// re-runs its redirect whenever auth state changes.
class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
