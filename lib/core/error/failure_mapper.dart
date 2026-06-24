import 'package:sprinto/core/error/exceptions.dart';
import 'package:sprinto/core/error/failures.dart';

/// Maps a data-layer [AppException] to its domain [Failure].
///
/// Shared by every repository so the translation lives in one exhaustive place.
extension AppExceptionMapper on AppException {
  Failure toFailure() => switch (this) {
    NetworkException() => NetworkFailure(message),
    AuthException() => AuthFailure(message),
    CacheException() => CacheFailure(message),
    ServerException() => ServerFailure(message),
  };
}
