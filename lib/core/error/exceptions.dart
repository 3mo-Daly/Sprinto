/// Data-layer exceptions.
///
/// These are thrown inside datasources and translated to domain `Failure`s by
/// the repositories. They never escape the `data/` layer.
sealed class AppException implements Exception {
  const AppException(this.message);

  /// A human-readable message, already parsed from the API error shape.
  final String message;

  @override
  String toString() => message;
}

/// The server returned a non-2xx response (parsed from the FastAPI error body).
class ServerException extends AppException {
  const ServerException(super.message, {this.statusCode});

  final int? statusCode;
}

/// The request never completed: no connectivity, timeout, or a dropped socket.
///
/// This is the signal the read-through cache watches for to fall back to the
/// last-known data.
class NetworkException extends AppException {
  const NetworkException([
    super.message = 'No internet connection. Please try again.',
  ]);
}

/// Authentication failed unrecoverably (e.g. refresh rejected).
class AuthException extends AppException {
  const AuthException([super.message = 'Your session has expired.']);
}

/// A local cache read/write failed.
class CacheException extends AppException {
  const CacheException([super.message = 'Could not read cached data.']);
}
