import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// A thin, domain-agnostic wrapper over [FlutterSecureStorage].
///
/// It exposes plain get/set/delete by key and knows nothing about auth or
/// tokens — the auth feature layers that meaning on top. Keeping it generic
/// means it can be reused for any future secret and mocked trivially in tests.
class SecureStorageService {
  SecureStorageService(this._storage);

  final FlutterSecureStorage _storage;

  // Opt into the EncryptedSharedPreferences backend so both JWTs are encrypted
  // at rest under a KeyStore-held key — the refresh token in particular must
  // never sit in plaintext.
  static const AndroidOptions _androidOptions = AndroidOptions(
    encryptedSharedPreferences: true,
  );

  // Keep secrets readable after first unlock but never migrated to a new device
  // via iCloud backups.
  static const IOSOptions _iosOptions = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  );

  Future<String?> read(String key) => _storage.read(
    key: key,
    aOptions: _androidOptions,
    iOptions: _iosOptions,
  );

  Future<void> write(String key, String value) => _storage.write(
    key: key,
    value: value,
    aOptions: _androidOptions,
    iOptions: _iosOptions,
  );

  Future<void> delete(String key) => _storage.delete(
    key: key,
    aOptions: _androidOptions,
    iOptions: _iosOptions,
  );
}
