import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keychain / Android Keystore backed storage for sensitive tokens.
///
/// Replaces the previous approach of keeping the access token inside the
/// `currentUser` JSON blob in [SharedPreferences]. SharedPreferences is an
/// unencrypted plist / XML file on disk and is recoverable from unencrypted
/// device backups and from any process with FS access on a rooted /
/// jailbroken device.
class SecureTokenStorage {
  SecureTokenStorage._();

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const _kAccessToken = 'onne_access_token';

  static Future<String?> getAccessToken() async {
    try {
      return await _storage.read(key: _kAccessToken);
    } catch (_) {
      return null;
    }
  }

  static Future<void> setAccessToken(String? token) async {
    try {
      if (token == null || token.isEmpty) {
        await _storage.delete(key: _kAccessToken);
      } else {
        await _storage.write(key: _kAccessToken, value: token);
      }
    } catch (_) {
      // Secure storage can throw on some emulators / corrupted keystore.
      // Failing to write is non-fatal for auth flow — the caller will fall
      // back to the SharedPreferences copy during the migration window.
    }
  }

  static Future<void> clear() async {
    try {
      await _storage.delete(key: _kAccessToken);
    } catch (_) {}
  }
}
