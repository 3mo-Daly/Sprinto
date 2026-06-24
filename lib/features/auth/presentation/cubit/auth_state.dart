part of 'auth_cubit.dart';

/// Tri-state auth status. `unknown` is the launch gate (splash); the router
/// parks there until [AuthCubit.checkAuthStatus] resolves.
enum AuthStatus { unknown, authenticated, unauthenticated }

@freezed
abstract class AuthState with _$AuthState {
  const factory AuthState({
    @Default(AuthStatus.unknown) AuthStatus status,
    User? user,
    String? errorMessage,
    @Default(false) bool isSubmitting,
  }) = _AuthState;
}
