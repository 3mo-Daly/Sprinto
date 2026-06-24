import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/core/usecase/usecase.dart';
import 'package:sprinto/features/auth/domain/entities/user.dart';
import 'package:sprinto/features/auth/domain/repositories/auth_repository.dart';

/// Registers a new account.
class Register implements UseCase<User, RegisterParams> {
  const Register(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, User>> call(RegisterParams params) {
    return _repository.register(
      name: params.name,
      email: params.email,
      password: params.password,
    );
  }
}

class RegisterParams extends Equatable {
  const RegisterParams({
    required this.name,
    required this.email,
    required this.password,
  });

  final String name;
  final String email;
  final String password;

  @override
  List<Object?> get props => <Object?>[name, email, password];
}
