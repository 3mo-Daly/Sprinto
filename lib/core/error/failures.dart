import 'package:equatable/equatable.dart';

/// Domain-facing failures carried in Cubit state.
///
/// Each holds a human-readable [message] built in the data layer, so the
/// presentation layer only ever renders a string — it never inspects status
/// codes or constructs error copy.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}

/// The server responded with an error.
class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

/// The request could not reach the server (offline / timeout).
class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'No internet connection. Please try again.',
  ]);
}

/// The user is not authenticated, or the session expired.
class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// A local cache operation failed.
class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Could not read cached data.']);
}
