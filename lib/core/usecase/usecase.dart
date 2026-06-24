import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:sprinto/core/error/failures.dart';

/// Contract for a single application use case.
///
/// [Out] is the success type; [Params] is the input. Every use case returns an
/// `Either<Failure, Out>`, so error handling is explicit at the call site and
/// failures never surface as thrown exceptions above the data layer.
// A deliberate single-method contract: every feature's use cases implement it,
// giving a uniform, mockable, discoverable type. The function-typedef the lint
// suggests would lose that.
// ignore: one_member_abstracts
abstract interface class UseCase<Out, Params> {
  Future<Either<Failure, Out>> call(Params params);
}

/// Placeholder for use cases that take no input.
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => <Object?>[];
}
