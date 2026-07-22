import 'package:dio/dio.dart';
import 'package:coinquest_app/core/config/app_config.dart';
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
    if (AppConfig.useMockBackend) {
      return _mockSignup(isJunior: isJunior, data: data);
    }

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
    if (AppConfig.useMockBackend) {
      return _mockLogin(email: email, password: password);
    }

    try {
      final response = await _service.login(email: email, password: password);

      // TODO: replace with real role once backend sends it.
      const role = 'junior';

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
    if (AppConfig.useMockBackend) {
      return _mockLoginWithPin(email: email, pin: pin);
    }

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

  // ═══════════════════════════════════════════════════════
  // MOCK / PROTOTYPE MODE — no network calls at all.
  // Delete this whole section (and the AppConfig checks above)
  // once the real backend is wired back in.
  // ═══════════════════════════════════════════════════════

  static const String _mockPin = '1234';
  static const String _mockRole =
      'junior'; // change to 'senior' to demo pro screens

  Future<AuthResult> _mockSignup({
    required bool isJunior,
    required Map<String, dynamic> data,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600)); // feels real

    final role = isJunior ? 'junior' : 'senior';

    await SecureStorage.saveSession(
      accessToken: 'mock_access_token',
      refreshToken: 'mock_refresh_token',
      email: data['email'] as String,
      role: role,
    );

    return AuthResult(success: true, role: role, parentLinked: isJunior);
  }

  Future<AuthResult> _mockLogin({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    if (email.isEmpty || password.isEmpty) {
      return const AuthResult(
        success: false,
        errorMessage: 'Please enter both email and password.',
      );
    }

    // Any non-empty email/password "succeeds" in prototype mode.
    await SecureStorage.saveSession(
      accessToken: 'mock_access_token',
      refreshToken: 'mock_refresh_token',
      email: email,
      role: _mockRole,
    );

    return const AuthResult(success: true, role: _mockRole);
  }

  Future<AuthResult> _mockLoginWithPin({
    required String email,
    required String pin,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));

    if (pin != _mockPin) {
      return const AuthResult(success: false, errorMessage: 'Incorrect PIN.');
    }

    await SecureStorage.saveSession(
      accessToken: 'mock_access_token',
      refreshToken: 'mock_refresh_token',
      email: email,
      role: _mockRole,
    );

    return const AuthResult(success: true, role: _mockRole);
  }
}
