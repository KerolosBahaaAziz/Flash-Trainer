import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../values/keys.dart';

/// The signed-in session saved on this device (access + refresh token).
///
/// Tokens live only in secure storage (constitution IV). "Signed in on this
/// phone" means an access token is saved; it is not checked for expiry here.
class SessionStorage {
  SessionStorage({FlutterSecureStorage? secureStorage})
      : _storage = secureStorage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<String?> readAccessToken() => _storage.read(key: AppKeys.accessToken);

  Future<String?> readRefreshToken() =>
      _storage.read(key: AppKeys.refreshToken);

  /// Saves a new pair after sign-in or a refresh. The backend rotates refresh
  /// tokens, so both must be replaced together: the old refresh token no
  /// longer works.
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: AppKeys.accessToken, value: accessToken);
    await _storage.write(key: AppKeys.refreshToken, value: refreshToken);
  }

  Future<bool> hasSession() async {
    final token = await readAccessToken();
    return token != null && token.isNotEmpty;
  }

  /// Removes the saved session, e.g. after a password reset signed every
  /// device out.
  Future<void> clear() async {
    await _storage.delete(key: AppKeys.accessToken);
    await _storage.delete(key: AppKeys.refreshToken);
  }
}
