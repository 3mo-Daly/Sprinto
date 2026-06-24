import 'package:fpdart/fpdart.dart';
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/core/usecase/usecase.dart';
import 'package:sprinto/features/auth/domain/entities/user.dart';
import 'package:sprinto/features/auth/domain/repositories/auth_repository.dart';

/// Resolves the launch auth state from local storage: a cached [User] when a
/// session exists, or `null` when it does not.
class CheckAuthStatus implements UseCase<User?, NoParams> {
  const CheckAuthStatus(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, User?>> call(NoParams params) =>
      _repository.checkAuthStatus();
}
