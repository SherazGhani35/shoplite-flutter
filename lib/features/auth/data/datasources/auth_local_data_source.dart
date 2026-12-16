import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Saves, reads and deletes the auth tokens on the device.
///
/// It uses flutter_secure_storage (Keychain on iOS, Keystore on Android),
/// so the tokens are encrypted and not stored as plain text.
class AuthLocalDataSource {
  // The storage is passed in, so tests can give it a mock.
  const AuthLocalDataSource(this._storage);

  final FlutterSecureStorage _storage;

  // Private key names: only this class knows how the tokens are stored.
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';

  /// Saves both tokens after a login or refresh.
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    // Future.wait runs both writes at the same time and waits for both.
    await Future.wait([
      _storage.write(key: _accessTokenKey, value: accessToken),
      _storage.write(key: _refreshTokenKey, value: refreshToken),
    ]);
  }

  /// Returns null when no one is logged in.
  Future<String?> getAccessToken() => _storage.read(key: _accessTokenKey);

  /// Returns null when no one is logged in.
  Future<String?> getRefreshToken() => _storage.read(key: _refreshTokenKey);

  /// Deletes both tokens on log out or when a refresh fails.
  Future<void> clearTokens() async {
    // Only our keys are deleted. deleteAll() would also remove any other
    // secure data the app saves later.
    await Future.wait([
      _storage.delete(key: _accessTokenKey),
      _storage.delete(key: _refreshTokenKey),
    ]);
  }
}
