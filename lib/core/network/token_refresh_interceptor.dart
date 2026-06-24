import 'package:dio/dio.dart';
import 'package:sprinto/core/constants/api_endpoints.dart';
import 'package:sprinto/core/network/auth_event_bus.dart';
import 'package:sprinto/core/network/token_provider.dart';

/// Refreshes an expired access token on a 401 and replays the failed request.
///
/// This is a [QueuedInterceptorsWrapper] so its `onError` callbacks are
/// processed one at a time. That serialization, together with the dedup guard
/// below, is what makes refresh single-flight: when several requests 401 at
/// once, the first refreshes and the rest see the already-rotated token and skip
/// straight to a replay. The net effect is exactly one `/auth/refresh` call per
/// burst of concurrent 401s.
class TokenRefreshInterceptor extends QueuedInterceptorsWrapper {
  TokenRefreshInterceptor({
    required Dio bareDio,
    required TokenProvider tokenProvider,
    required AuthEventBus authEventBus,
  }) : _bareDio = bareDio,
       _tokenProvider = tokenProvider,
       _authEventBus = authEventBus;

  /// An interceptor-free Dio used for both the `/auth/refresh` call and the
  /// replay. Using it for refresh prevents the refresh request from recursing
  /// back into this interceptor (an infinite loop). Using it for the replay
  /// avoids re-entering this interceptor's serialized error queue — replaying
  /// through the main client would deadlock if the replay 401s again (the
  /// original error task would await a replay whose own error task is queued
  /// behind it). We inject the refreshed bearer by hand instead, which has the
  /// same effect as letting AuthInterceptor re-run.
  final Dio _bareDio;
  final TokenProvider _tokenProvider;
  final AuthEventBus _authEventBus;

  /// Marks a request that has already been retried once, so a second 401 on the
  /// same request can never start another refresh/replay cycle.
  static const String _retriedKey = 'retried';

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Only 401s are our concern; everything else passes straight through.
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    final options = err.requestOptions;

    // Loop guard: a replayed request that 401s again must not be retried.
    if (options.extra[_retriedKey] == true) {
      return handler.next(err);
    }

    final sentToken = _bearerOf(options);

    // Unauthenticated requests (login, register) can 401 for reasons that have
    // nothing to do with token expiry — never trigger a refresh for those.
    if (sentToken == null || sentToken.isEmpty) {
      return handler.next(err);
    }

    final currentToken = await _tokenProvider.getAccessToken();

    // Dedup guard: if the stored token already differs from the one this request
    // carried, a concurrent 401 refreshed it first — just replay with current.
    if (currentToken != null &&
        currentToken.isNotEmpty &&
        currentToken != sentToken) {
      return _replay(options, currentToken, handler);
    }

    final refreshed = await _refreshTokens();
    if (refreshed == null) {
      // Refresh failed: the session is already being torn down. Reject so the
      // caller's future completes with the original error.
      return handler.reject(err);
    }

    return _replay(options, refreshed, handler);
  }

  /// Performs the rotation. Returns the new access token, or `null` on failure.
  Future<String?> _refreshTokens() async {
    final refreshToken = await _tokenProvider.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _endSession();
      return null;
    }

    try {
      final response = await _bareDio.post<Map<String, dynamic>>(
        ApiEndpoints.refresh,
        data: <String, dynamic>{'refresh_token': refreshToken},
      );
      final data = response.data!;
      final access = data['access_token'] as String;
      final refresh = data['refresh_token'] as String;

      // The backend rotates and invalidates the old refresh token, so we must
      // persist the new pair, not just the access token.
      await _tokenProvider.saveTokens(
        accessToken: access,
        refreshToken: refresh,
      );
      return access;
    } on DioException {
      await _endSession();
      return null;
    }
  }

  /// Replays [options] with [token] on the interceptor-free Dio.
  Future<void> _replay(
    RequestOptions options,
    String token,
    ErrorInterceptorHandler handler,
  ) async {
    options.headers['Authorization'] = 'Bearer $token';
    options.extra[_retriedKey] = true;
    try {
      final response = await _bareDio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (error) {
      handler.next(error);
    }
  }

  Future<void> _endSession() async {
    await _tokenProvider.clearTokens();
    _authEventBus.emitSessionExpired();
  }

  /// Extracts the raw token from a request's `Authorization: Bearer <token>`.
  String? _bearerOf(RequestOptions options) {
    final header = options.headers['Authorization'];
    if (header is String && header.startsWith('Bearer ')) {
      return header.substring('Bearer '.length);
    }
    return null;
  }
}
