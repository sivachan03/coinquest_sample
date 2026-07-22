import 'package:dio/dio.dart';
import 'package:coinquest_app/core/storage/secure_storage.dart';
import '../services/auth_service.dart';

class AuthResult {
  final bool success;
  final String? role;
  final String? errorMessage;
  final bool parentLinked;

  const AuthResult({
    required this.success,
    this.role,
    this.errorMessage,
    this.parentLinked = false,
  });
}

class AuthRepository {
  final AuthService _service = AuthService();

  // ── Signup ─────────────────────────────────────────────
  Future<AuthResult> signup({
    required bool isJunior,
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = isJunior
          ? await _service.signupJunior(data)
          : await _service.signupSenior(data);

      final tokens = response.data['tokens'];
      final role = response.data['role'] as String;
      final parentLinked = response.data['parent_linked'] as bool? ?? false;

      await SecureStorage.saveSession(
        accessToken: tokens['access'],
        refreshToken: tokens['refresh'],
        email: data['email'],
        role: role,
      );

      return AuthResult(success: true, role: role, parentLinked: parentLinked);
    } on DioException catch (e) {
      return AuthResult(success: false, errorMessage: _extractError(e));
    }
  }

  // ── Login (email + password) ───────────────────────────
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _service.login(email: email, password: password);

      const role = 'junior'; // TODO: Replace with response.data['role']

      await SecureStorage.saveSession(
        accessToken: response.data['access'],
        refreshToken: response.data['refresh'],
        email: email,
        role: role,
      );

      return const AuthResult(success: true, role: role);
    } on DioException catch (e) {
      return AuthResult(success: false, errorMessage: _extractError(e));
    }
  }

  // ── Login with PIN ─────────────────────────────────────
  Future<AuthResult> loginWithPin({
    required String email,
    required String pin,
  }) async {
    try {
      final response = await _service.loginPin(email: email, pin: pin);

      final tokens = response.data['tokens'];
      final role = response.data['role'] as String;

      await SecureStorage.saveSession(
        accessToken: tokens['access'],
        refreshToken: tokens['refresh'],
        email: email,
        role: role,
      );

      return AuthResult(success: true, role: role);
    } on DioException catch (e) {
      return AuthResult(success: false, errorMessage: _extractError(e));
    }
  }

  // ── Logout ─────────────────────────────────────────────
  Future<void> logout() async {
    await SecureStorage.clearSession();
  }

  // ── Error extraction ───────────────────────────────────
  String _extractError(DioException e) {
    final data = e.response?.data;
    if (data is Map && data.isNotEmpty) {
      final messages = data.values
          .expand((v) => v is List ? v : [v])
          .map((v) => v.toString())
          .where((s) => s.isNotEmpty)
          .toList();
      if (messages.isNotEmpty) return messages.join(', ');
    }
    if (data is String && data.isNotEmpty) return data;
    return e.message ?? 'Something went wrong. Please try again.';
  }
}
