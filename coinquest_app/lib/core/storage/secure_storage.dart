import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  // ── Keys ───────────────────────────────────────────────
  static const _accessToken = 'access_token';
  static const _refreshToken = 'refresh_token';
  static const _email = 'email';
  static const _role = 'role';
  static const _userId = 'user_id';

  // ── Save / Update ──────────────────────────────────────
  static Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    required String email,
    required String role,
    int? userId,
  }) async {
    await Future.wait([
      _storage.write(key: _accessToken, value: accessToken),
      _storage.write(key: _refreshToken, value: refreshToken),
      _storage.write(key: _email, value: email),
      _storage.write(key: _role, value: role),
      if (userId != null) _storage.write(key: _userId, value: userId.toString()),
    ]);
  }

  // ── Read ───────────────────────────────────────────────
  static Future<String?> getAccessToken() =>
      _storage.read(key: _accessToken);

  static Future<String?> getRefreshToken() =>
      _storage.read(key: _refreshToken);

  static Future<String?> getEmail() =>
      _storage.read(key: _email);

  static Future<String?> getRole() =>
      _storage.read(key: _role);

  static Future<int?> getUserId() async {
    final raw = await _storage.read(key: _userId);
    return raw != null ? int.tryParse(raw) : null;
  }

  // ── Check ──────────────────────────────────────────────
  static Future<bool> hasSession() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  // ── Clear (this is what you were missing) ──────────────
  static Future<void> clearSession() async {
    await _storage.deleteAll();
  }

  // ── Partial updates ────────────────────────────────────
  static Future<void> saveRole(String role) async {
    await _storage.write(key: _role, value: role);
  }

  static Future<void> saveAccessToken(String token) async {
    await _storage.write(key: _accessToken, value: token);
  }
}