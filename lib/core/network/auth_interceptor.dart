import 'package:dio/dio.dart';
import 'package:sprinto/core/network/token_provider.dart';

/// Attaches the bearer access token to every outgoing request.
///
/// Deliberately a plain [InterceptorsWrapper] (request-side only): adding a
/// header is synchronous-ish, ordered work with no need for the serialized
/// queue that the token-refresh interceptor uses. Requests without a stored
/// token (login, register) simply go out unauthenticated.
class AuthInterceptor extends InterceptorsWrapper {
  AuthInterceptor(this._tokenProvider);

  final TokenProvider _tokenProvider;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenProvider.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}
