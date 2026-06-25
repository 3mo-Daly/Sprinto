import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprinto/core/di/injection.dart';
import 'package:sprinto/core/network/network_status.dart';
import 'package:sprinto/core/router/app_router.dart';
import 'package:sprinto/core/theme/app_theme.dart';
import 'package:sprinto/core/theme/cubit/theme_cubit.dart';
import 'package:sprinto/core/widgets/aurora_background.dart';
import 'package:sprinto/core/widgets/offline_banner.dart';
import 'package:sprinto/features/auth/presentation/cubit/auth_cubit.dart';

/// The root widget: provides the two global Cubits, wires the router, and paints
/// the aurora backdrop once behind the (transparent) navigator.
class SprintoApp extends StatelessWidget {
  const SprintoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<AuthCubit>.value(value: getIt<AuthCubit>()),
        BlocProvider<ThemeCubit>.value(value: getIt<ThemeCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp.router(
            title: 'Sprinto',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeState.mode,
            routerConfig: getIt<AppRouter>().router,
            // The backdrop is painted here so it persists across route changes
            // and every Scaffold can stay transparent on top of it; the offline
            // banner sits above the router so feature screens stay unchanged.
            builder: (context, child) => AuroraBackground(
              child: OfflineBanner(
                isOffline: getIt<NetworkStatus>().isOffline,
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          );
        },
      ),
    );
  }
}
