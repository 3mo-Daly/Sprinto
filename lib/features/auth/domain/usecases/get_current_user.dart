import 'package:fpdart/fpdart.dart';
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/core/usecase/usecase.dart';
import 'package:sprinto/features/auth/domain/entities/user.dart';
import 'package:sprinto/features/auth/domain/repositories/auth_repository.dart';

/// Fetches the authoritative current user (`GET /auth/me`).
///
/// Used to silently refresh the cached user after an optimistic auto-login.
class GetCurrentUser implements UseCase<User, NoParams> {
  const GetCurrentUser(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, User>> call(NoParams params) =>
      _repository.getCurrentUser();
}
