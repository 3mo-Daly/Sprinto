import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:sprinto/core/config/app_config.dart';
import 'package:sprinto/core/network/auth_event_bus.dart';
import 'package:sprinto/core/network/auth_interceptor.dart';
import 'package:sprinto/core/network/token_provider.dart';
import 'package:sprinto/core/network/token_refresh_interceptor.dart';

/// Builds and owns the configured [Dio] instance for the app.
///
/// Interceptor order matters: [AuthInterceptor] attaches the bearer on the way
/// out, then [TokenRefreshInterceptor] handles 401s on the way back. The pretty
/// logger is added last and only in debug builds, so it never ships logging to
/// production.
class DioClient {
  DioClient({
    required TokenProvider tokenProvider,
    required AuthEventBus authEventBus,
  }) : dio = _build(tokenProvider, authEventBus);

  /// The configured client the rest of the data layer talks to.
  final Dio dio;

  static Dio _build(TokenProvider tokenProvider, AuthEventBus authEventBus) {
    final dio = Dio(_baseOptions());

    // Separate, interceptor-free client for token refresh and request replay.
    // Kept here (not inside the interceptor) so it shares no interceptor chain.
    final bareDio = Dio(_baseOptions());

    dio.interceptors.add(AuthInterceptor(tokenProvider));
    dio.interceptors.add(
      TokenRefreshInterceptor(
        bareDio: bareDio,
        tokenProvider: tokenProvider,
        authEventBus: authEventBus,
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          compact: false,
        ),
      );
    }

    return dio;
  }

  static BaseOptions _baseOptions() => BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    connectTimeout: AppConfig.connectTimeout,
    receiveTimeout: AppConfig.receiveTimeout,
    sendTimeout: AppConfig.sendTimeout,
    contentType: Headers.jsonContentType,
  );
}
