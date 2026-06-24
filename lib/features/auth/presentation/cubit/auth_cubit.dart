import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sprinto/core/network/auth_event_bus.dart';
import 'package:sprinto/core/usecase/usecase.dart';
import 'package:sprinto/features/auth/domain/entities/user.dart';
import 'package:sprinto/features/auth/domain/usecases/check_auth_status.dart';
import 'package:sprinto/features/auth/domain/usecases/get_current_user.dart';
import 'package:sprinto/features/auth/domain/usecases/login.dart';
import 'package:sprinto/features/auth/domain/usecases/logout.dart';
import 'package:sprinto/features/auth/domain/usecases/register.dart';

part 'auth_state.dart';
part 'auth_cubit.freezed.dart';

/// The single global source of truth for authentication.
///
/// Provided above the router so the router's redirect can read it. It also
/// listens to the [AuthEventBus]: an unrecoverable 401 deep in the network layer
/// surfaces here as a transition to `unauthenticated`, which the router then
/// reacts to — the one networking-triggered logout in the app.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required Login login,
    required Register register,
    required Logout logout,
    required GetCurrentUser getCurrentUser,
    required CheckAuthStatus checkAuthStatus,
    required AuthEventBus authEventBus,
  }) : _login = login,
       _register = register,
       _logout = logout,
       _getCurrentUser = getCurrentUser,
       _checkAuthStatus = checkAuthStatus,
       _authEventBus = authEventBus,
       super(const AuthState()) {
    _sessionExpiredSub = _authEventBus.stream.listen((event) {
      if (event == AuthEvent.sessionExpired) _onSessionExpired();
    });
  }

  final Login _login;
  final Register _register;
  final Logout _logout;
  final GetCurrentUser _getCurrentUser;
  final CheckAuthStatus _checkAuthStatus;
  final AuthEventBus _authEventBus;

  late final StreamSubscription<AuthEvent> _sessionExpiredSub;

  /// Resolves the launch state. Called once by the splash gate.
  Future<void> checkAuthStatus() async {
    final result = await _checkAuthStatus(const NoParams());
    if (isClosed) return;

    result.match(
      (_) => emit(const AuthState(status: AuthStatus.unauthenticated)),
      (user) {
        if (user == null) {
          emit(const AuthState(status: AuthStatus.unauthenticated));
        } else {
          // Optimistic: trust the cached user immediately (works offline), then
          // revalidate against the server in the background.
          emit(AuthState(status: AuthStatus.authenticated, user: user));
          unawaited(_revalidate());
        }
      },
    );
  }

  Future<void> login({required String email, required String password}) async {
    emit(state.copyWith(isSubmitting: true, errorMessage: null));
    final result = await _login(LoginParams(email: email, password: password));
    if (isClosed) return;

    result.match(
      (failure) => emit(
        state.copyWith(isSubmitting: false, errorMessage: failure.message),
      ),
      (user) => emit(
        AuthState(status: AuthStatus.authenticated, user: user),
      ),
    );
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(isSubmitting: true, errorMessage: null));
    final result = await _register(
      RegisterParams(name: name, email: email, password: password),
    );
    if (isClosed) return;

    result.match(
      (failure) => emit(
        state.copyWith(isSubmitting: false, errorMessage: failure.message),
      ),
      (user) => emit(
        AuthState(status: AuthStatus.authenticated, user: user),
      ),
    );
  }

  Future<void> logout() async {
    await _logout(const NoParams());
    if (isClosed) return;
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  /// Silently refreshes the cached user from `/auth/me`. A transient failure
  /// (e.g. offline) is ignored so the optimistic session stays; a 401 is handled
  /// by the refresh interceptor, which emits `sessionExpired`.
  Future<void> _revalidate() async {
    final result = await _getCurrentUser(const NoParams());
    if (isClosed) return;
    result.match(
      (_) {},
      (user) => emit(state.copyWith(user: user)),
    );
  }

  void _onSessionExpired() {
    if (isClosed) return;
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  @override
  Future<void> close() async {
    await _sessionExpiredSub.cancel();
    return super.close();
  }
}
