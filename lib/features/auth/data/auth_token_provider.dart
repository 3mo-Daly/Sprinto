import 'package:sprinto/core/network/token_provider.dart';
import 'package:sprinto/features/auth/data/datasources/auth_local_datasource.dart';

/// The concrete [TokenProvider] the network layer uses.
///
/// It adapts [AuthLocalDataSource] to the core-owned [TokenProvider] contract.
/// This is the seam that keeps `core/network` ignorant of the auth feature: the
/// interceptors depend on the abstraction, and this implementation is injected
/// through the service locator.
class AuthTokenProvider implements TokenProvider {
  const AuthTokenProvider(this._local);

  final AuthLocalDataSource _local;

  @override
  Future<String?> getAccessToken() => _local.getAccessToken();

  @override
  Future<String?> getRefreshToken() => _local.getRefreshToken();

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) =>
      _local.cacheTokens(accessToken: accessToken, refreshToken: refreshToken);

  @override
  Future<void> clearTokens() => _local.clearSession();
}
