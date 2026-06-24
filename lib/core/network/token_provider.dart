/// Abstraction the network layer uses to read and rotate auth tokens.
///
/// This contract lives in `core/` on purpose: the interceptors need tokens, but
/// `core` must not depend on the auth feature (that would invert the dependency
/// rule). The auth feature provides the concrete implementation and registers it
/// in the service locator, so `core` never knows the word "auth".
abstract interface class TokenProvider {
  /// The current access token, or `null` if the user is not authenticated.
  Future<String?> getAccessToken();

  /// The current refresh token, or `null` if absent.
  Future<String?> getRefreshToken();

  /// Persists a freshly issued (or rotated) token pair.
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  });

  /// Clears both tokens — used when a session ends or refresh fails.
  Future<void> clearTokens();
}
