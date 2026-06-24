import 'dart:convert';

import 'package:sprinto/core/error/exceptions.dart';
import 'package:sprinto/core/storage/secure_storage_service.dart';
import 'package:sprinto/features/auth/data/models/auth_response_model.dart';
import 'package:sprinto/features/auth/data/models/user_model.dart';

/// Persists the session in secure storage.
///
/// Both tokens AND the user object live in the keychain/keystore. Caching the
/// user lets the Profile screen stay personalized on a cold, offline launch.
/// This layers session meaning on top of the generic [SecureStorageService].
abstract interface class AuthLocalDataSource {
  /// Stores the full session (both tokens + user) after login/register.
  Future<void> cacheSession(AuthResponseModel response);

  /// Stores only the rotated token pair (used after a refresh).
  Future<void> cacheTokens({
    required String accessToken,
    required String refreshToken,
  });

  /// Replaces the cached user (used after a silent `GET /auth/me`).
  Future<void> cacheUser(UserModel user);

  Future<UserModel?> getCachedUser();
  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();

  /// Wipes the entire session.
  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  const AuthLocalDataSourceImpl(this._storage);

  final SecureStorageService _storage;

  static const String _accessKey = 'auth_access_token';
  static const String _refreshKey = 'auth_refresh_token';
  static const String _userKey = 'auth_user';

  @override
  Future<void> cacheSession(AuthResponseModel response) async {
    await cacheTokens(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
    );
    await cacheUser(response.user);
  }

  @override
  Future<void> cacheTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(_accessKey, accessToken);
    await _storage.write(_refreshKey, refreshToken);
  }

  @override
  Future<void> cacheUser(UserModel user) =>
      _storage.write(_userKey, jsonEncode(user.toJson()));

  @override
  Future<UserModel?> getCachedUser() async {
    final raw = await _storage.read(_userKey);
    if (raw == null) return null;
    try {
      return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      // Corrupt cache should not crash launch; treat it as no cached user.
      throw const CacheException();
    }
  }

  @override
  Future<String?> getAccessToken() => _storage.read(_accessKey);

  @override
  Future<String?> getRefreshToken() => _storage.read(_refreshKey);

  @override
  Future<void> clearSession() async {
    await _storage.delete(_accessKey);
    await _storage.delete(_refreshKey);
    await _storage.delete(_userKey);
  }
}
