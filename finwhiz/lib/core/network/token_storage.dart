import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../storage/safe_secure_storage.dart';

/// Persists JWT access/refresh tokens in the platform secure keystore.
///
/// **PersistencePolicy:**
/// - **PERSIST:** `access_token`, `refresh_token`, `user_id`, `theme_mode`
/// - **NEVER PERSIST:** `AuthState` discriminant, `isLoading`, `isValidating`, OTP countdown seconds, OTP code value, raw password, 2FA pending credentials
class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
      : _storage = SafeSecureStorage(storage ?? appSecureStorage);
  static final TokenStorage instance = TokenStorage();

  final SafeSecureStorage _storage;

  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(_accessKey, accessToken);
    await _storage.write(_refreshKey, refreshToken);
  }

  Future<String?> get accessToken => _storage.read(_accessKey);
  Future<String?> get refreshToken => _storage.read(_refreshKey);

  Future<void> clear() async {
    await _storage.delete(_accessKey);
    await _storage.delete(_refreshKey);
  }
}
