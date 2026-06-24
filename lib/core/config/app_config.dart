/// Environment configuration resolved at build time.
///
/// The API base URL is injected with `--dart-define=API_BASE_URL=...` so the
/// same binary can target local, staging, or production backends without a code
/// change. The default is a placeholder; see the README for the real value.
abstract final class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://dalyy-sprinto-backend.hf.space',
  );

  /// Generous timeouts: the backend runs on a free tier and may cold-start.
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);
}
