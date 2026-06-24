import 'package:fpdart/fpdart.dart';
import 'package:sprinto/core/error/exceptions.dart';
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:sprinto/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:sprinto/features/auth/domain/entities/user.dart';
import 'package:sprinto/features/auth/domain/repositories/auth_repository.dart';

/// Coordinates the remote and local auth datasources and translates data-layer
/// exceptions into domain [Failure]s.
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
  }) : _remote = remote,
       _local = local;

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  @override
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _remote.login(email: email, password: password);
      await _local.cacheSession(response);
      return Right(response.user);
    } on AppException catch (error) {
      return Left(_toFailure(error));
    }
  }

  @override
  Future<Either<Failure, User>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _remote.register(
        name: name,
        email: email,
        password: password,
      );
      await _local.cacheSession(response);
      return Right(response.user);
    } on AppException catch (error) {
      return Left(_toFailure(error));
    }
  }

  @override
  Future<Either<Failure, User>> getCurrentUser() async {
    try {
      final user = await _remote.getCurrentUser();
      await _local.cacheUser(user);
      return Right(user);
    } on AppException catch (error) {
      return Left(_toFailure(error));
    }
  }

  @override
  Future<Either<Failure, User?>> checkAuthStatus() async {
    try {
      final token = await _local.getAccessToken();
      if (token == null || token.isEmpty) {
        return const Right<Failure, User?>(null);
      }
      // A token exists: hand back the cached user for an instant, offline-capable
      // auto-login. The Cubit revalidates against `/auth/me` in the background.
      final user = await _local.getCachedUser();
      return Right<Failure, User?>(user);
    } on AppException catch (error) {
      return Left(_toFailure(error));
    }
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      await _local.clearSession();
      return const Right(unit);
    } on AppException catch (error) {
      return Left(_toFailure(error));
    }
  }

  /// Exhaustive mapping from data-layer exceptions to domain failures.
  Failure _toFailure(AppException exception) {
    return switch (exception) {
      NetworkException() => NetworkFailure(exception.message),
      AuthException() => AuthFailure(exception.message),
      CacheException() => CacheFailure(exception.message),
      ServerException() => ServerFailure(exception.message),
    };
  }
}
