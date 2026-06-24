import 'package:fpdart/fpdart.dart';
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/features/auth/domain/entities/user.dart';

/// The auth contract the domain depends on. The data layer implements it; the
/// presentation layer only ever sees [User] and [Failure].
abstract interface class AuthRepository {
  /// Authenticates with email + password, caching the session on success.
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  });

  /// Registers a new account, caching the session on success.
  Future<Either<Failure, User>> register({
    required String name,
    required String email,
    required String password,
  });

  /// Fetches the authoritative current user from `GET /auth/me`.
  Future<Either<Failure, User>> getCurrentUser();

  /// Resolves the launch auth state from local storage.
  ///
  /// Returns the cached [User] when a token is present (optimistic auto-login),
  /// or `null` when there is no session.
  Future<Either<Failure, User?>> checkAuthStatus();

  /// Clears the local session. The API has no logout endpoint; signing out is a
  /// client-side token wipe.
  Future<Either<Failure, Unit>> logout();
}
