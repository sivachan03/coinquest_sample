import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';

import 'package:coinquest_app/core/constants/app_colors.dart';
import 'package:coinquest_app/core/routing/app_router.dart';
import 'package:coinquest_app/core/services/biometric_service.dart';
import 'package:coinquest_app/core/storage/secure_storage.dart';
// import 'package:coinquest_app/data/repositories/auth_repo.dart'; // Wait, let's verify if auth_repository.dart is auth_repository.dart or auth_repo.dart
// Ah! Let's look at the imports in other files. It was:
// import 'package:coinquest_app/data/repositories/auth_repository.dart';
import 'package:coinquest_app/data/repositories/auth_repository.dart';

enum LoginStep { credentials, biometrics, pin }

class LoginScreen extends StatefulWidget {
  final bool startWithPin;

  const LoginScreen({super.key, this.startWithPin = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  static const double _horizontalPadding = 24;

  // ─── Controllers ───
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _authRepo = AuthRepository();

  // ─── State ───
  bool _isLoading = false;
  String? _errorMessage;
  LoginStep _currentStep = LoginStep.credentials;
  bool _obscurePassword = true;
  bool _isFreshLogin = false;

  // ─── Biometrics ───
  bool _hasBiometrics = false;
  BiometricType? _biometricType;

  // ─── PIN ───
  String _pin = '';
  final int _pinLength = 4;
  bool _pinError = false;
  bool _pinSuccess = false;
  bool _isVerifyingPin = false;

  // ─── Animations ───
  late AnimationController _shakeController;
  late AnimationController _pinShakeController;
  late AnimationController _pinSuccessController;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _checkBiometrics().then((_) {
      _determineInitialStep();
    });
  }

  void _initAnimations() {
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _pinShakeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _pinSuccessController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  Future<void> _checkBiometrics() async {
    final available = await BiometricService.getAvailableBiometrics();
    if (mounted) {
      setState(() {
        _hasBiometrics = available.isNotEmpty;
        if (available.contains(BiometricType.face)) {
          _biometricType = BiometricType.face;
        } else if (available.contains(BiometricType.fingerprint)) {
          _biometricType = BiometricType.fingerprint;
        }
      });
    }
  }

  Future<void> _determineInitialStep() async {
    final savedEmail = await SecureStorage.getEmail();
    if (savedEmail == null) {
      _setStep(LoginStep.credentials);
      return;
    }

    final hasSession = await SecureStorage.hasSession();
    if (hasSession) {
      if (_hasBiometrics) {
        _setStep(LoginStep.biometrics);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _onBiometricLogin();
        });
      } else {
        _setStep(LoginStep.pin);
      }
    } else {
      _setStep(LoginStep.pin);
    }
  }

  void _setStep(LoginStep step) {
    if (mounted) {
      setState(() => _currentStep = step);
    }
  }

  // ═══════════════════════════════════════════════════════
  // CREDENTIALS STEP
  // ═══════════════════════════════════════════════════════

  Future<void> _onLogin() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _authRepo.login(
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
    );

    setState(() => _isLoading = false);

    if (result.success) {
      if (mounted) {
        setState(() => _isFreshLogin = true);
        if (_hasBiometrics) {
          _setStep(LoginStep.biometrics);
        } else {
          _setStep(LoginStep.pin);
        }
      }
    } else {
      setState(() {
        _errorMessage = result.errorMessage;
        _shakeController.forward(from: 0.0);
      });
    }
  }

  // ═══════════════════════════════════════════════════════
  // BIOMETRICS STEP
  // ═══════════════════════════════════════════════════════

  Future<void> _onBiometricLogin() async {
    HapticFeedback.mediumImpact();

    final authenticated = await BiometricService.authenticate();
    if (!authenticated) return;

    final hasSession = await SecureStorage.hasSession();
    final savedEmail = await SecureStorage.getEmail();

    if (!hasSession || savedEmail == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Please log in with password first',
              style: GoogleFonts.inter(color: AppColors.onSurface),
            ),
            backgroundColor: AppColors.surfaceContainerHigh,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
      return;
    }

    final role = await SecureStorage.getRole();
    if (mounted) {
      if (_isFreshLogin) {
        _setStep(LoginStep.pin);
      } else {
        context.go(role == 'junior' ? AppRoutes.home : AppRoutes.proHome);
      }
    }
  }

  void _skipBiometrics() {
    _setStep(LoginStep.pin);
  }

  // ═══════════════════════════════════════════════════════
  // PIN STEP
  // ═══════════════════════════════════════════════════════

  void _onNumberPressed(String number) {
    if (_pin.length < _pinLength && !_pinSuccess) {
      HapticFeedback.lightImpact();
      setState(() {
        _pin += number;
        _pinError = false;
      });

      if (_pin.length == _pinLength) {
        _validatePin();
      }
    }
  }

  void _onBackspacePressed() {
    if (_pin.isNotEmpty && !_pinSuccess) {
      HapticFeedback.lightImpact();
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
        _pinError = false;
      });
    }
  }

  Future<void> _validatePin() async {
    if (_isVerifyingPin) return;
    setState(() => _isVerifyingPin = true);

    final email = await SecureStorage.getEmail();
    if (email == null) {
      _switchAccount();
      return;
    }

    final result = await _authRepo.loginWithPin(email: email, pin: _pin);

    if (result.success) {
      setState(() {
        _pinSuccess = true;
        _isVerifyingPin = false;
      });
      _pinSuccessController.forward();
      HapticFeedback.mediumImpact();

      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          context.go(
            result.role == 'junior' ? AppRoutes.home : AppRoutes.proHome,
          );
        }
      });
    } else {
      setState(() {
        _pinError = true;
        _isVerifyingPin = false;
      });
      _pinShakeController.forward(from: 0.0);
      HapticFeedback.heavyImpact();

      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) {
          setState(() {
            _pin = '';
            _pinError = false;
          });
        }
      });
    }
  }

  // ═══════════════════════════════════════════════════════
  // SWITCH ACCOUNT
  // ═══════════════════════════════════════════════════════

  Future<void> _switchAccount() async {
    await SecureStorage.clearSession();
    setState(() {
      _pin = '';
      _pinError = false;
      _pinSuccess = false;
      _errorMessage = null;
      _emailCtrl.clear();
      _passwordCtrl.clear();
      _isFreshLogin = false;
    });
    _setStep(LoginStep.credentials);
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _shakeController.dispose();
    _pinShakeController.dispose();
    _pinSuccessController.dispose();
    super.dispose();
  }

  // ═══════════════════════════════════════════════════════
  // BUILD
  // ═══════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: (!widget.startWithPin && _currentStep != LoginStep.credentials)
            ? IconButton(
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: AppColors.onSurface,
                  size: 18,
                ),
                onPressed: () {
                  if (_currentStep == LoginStep.pin) {
                    _setStep(_hasBiometrics ? LoginStep.biometrics : LoginStep.credentials);
                  } else if (_currentStep == LoginStep.biometrics) {
                    _setStep(LoginStep.credentials);
                  }
                },
              )
            : (widget.startWithPin
                ? null // returning users shouldn't have a welcome back button, they can switch account instead
                : IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: AppColors.onSurface,
                      size: 18,
                    ),
                    onPressed: () => context.go(AppRoutes.welcome),
                  )),
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (Widget child, Animation<double> animation) {
            final inAnimation = Tween<Offset>(
              begin: const Offset(0.08, 0.0),
              end: Offset.zero,
            ).animate(animation);
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: inAnimation,
                child: child,
              ),
            );
          },
          child: SizedBox(
            key: ValueKey<LoginStep>(_currentStep),
            width: double.infinity,
            child: _buildCurrentStep(),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case LoginStep.credentials:
        return _buildCredentialsStep();
      case LoginStep.biometrics:
        return _buildBiometricsStep();
      case LoginStep.pin:
        return _buildPinStep();
    }
  }

  // ═══════════════════════════════════════════════════════
  // CREDENTIALS STEP UI
  // ═══════════════════════════════════════════════════════

  Widget _buildCredentialsStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome Back',
            style: GoogleFonts.manrope(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Log in with your email and password.',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          _buildField(
            _emailCtrl,
            'Email',
            keyboardType: TextInputType.emailAddress,
          ),
          _buildField(
            _passwordCtrl,
            'Password',
            obscure: _obscurePassword,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: AppColors.onSurfaceVariant,
                size: 20,
              ),
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            AnimatedBuilder(
              animation: _shakeController,
              builder: (context, child) {
                final shake = _errorMessage != null
                    ? _shakeController.value *
                          10 *
                          (1 - _shakeController.value)
                    : 0.0;
                return Transform.translate(
                  offset: Offset(shake, 0),
                  child: Text(
                    _errorMessage!,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.error,
                    ),
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _onLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(64),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Log In',
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onPrimary,
                      ),
                    ),
            ),
          ),
          const Spacer(),
          if (widget.startWithPin)
            Center(
              child: TextButton(
                onPressed: _switchAccount,
                child: Text(
                  'Switch Account',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  // BIOMETRICS STEP UI
  // ═══════════════════════════════════════════════════════

  Widget _buildBiometricsStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(flex: 2),
          _buildLogo(),
          const SizedBox(height: 24),
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFFDDB7FF), Color(0xFFFFE083)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(bounds),
            child: Text(
              'CoinQuest',
              style: GoogleFonts.manrope(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'UNLOCK WITH BIOMETRICS',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 3,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 48),
          GestureDetector(
            onTap: _onBiometricLogin,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surfaceContainer.withOpacity(0.6),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.3),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.15),
                    blurRadius: 30,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Icon(
                _biometricType == BiometricType.face
                    ? Icons.face_rounded
                    : Icons.fingerprint_rounded,
                color: AppColors.primary,
                size: 54,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            _biometricType == BiometricType.face
                ? 'Tap to use Face ID'
                : 'Tap to use Fingerprint',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const Spacer(flex: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: _skipBiometrics,
                child: Text(
                  'Use PIN instead',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 24),
              TextButton(
                onPressed: _switchAccount,
                child: Text(
                  'Switch Account',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  // PIN STEP UI
  // ═══════════════════════════════════════════════════════

  Widget _buildPinStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
      child: Column(
        children: [
          const Spacer(flex: 2),
          _buildLogo(),
          const SizedBox(height: 24),
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFFDDB7FF), Color(0xFFFFE083)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(bounds),
            child: Text(
              'CoinQuest',
              style: GoogleFonts.manrope(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ENTER SECURE PIN',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 3,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 32),
          AnimatedBuilder(
            animation: _pinShakeController,
            builder: (context, child) {
              final shake = _pinError
                  ? _pinShakeController.value *
                        10 *
                        (1 - _pinShakeController.value)
                  : 0.0;
              return Transform.translate(
                offset: Offset(shake, 0),
                child: _buildPinDots(),
              );
            },
          ),
          const Spacer(flex: 2),
          _buildNumberPad(),
          const SizedBox(height: 24),
          Center(
            child: TextButton(
              onPressed: _switchAccount,
              child: Text(
                'Switch Account',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  // SHARED WIDGETS
  // ═══════════════════════════════════════════════════════

  Widget _buildLogo() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFFDDB7FF), Color(0xFFB76DFF)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.35),
            blurRadius: 30,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              '\$',
              style: GoogleFonts.manrope(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: AppColors.onPrimary,
              ),
            ),
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 2),
                ),
                child: Center(
                  child: Text(
                    '₹',
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController controller,
    String label, {
    bool obscure = false,
    TextInputType? keyboardType,
    Widget? suffixIcon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        style: GoogleFonts.inter(color: AppColors.onSurface),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.inter(
            color: AppColors.onSurfaceVariant,
            fontSize: 13,
          ),
          suffixIcon: suffixIcon,
          filled: true,
          fillColor: AppColors.surfaceContainer.withOpacity(0.6),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildPinDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pinLength, (index) {
        final bool isFilled = index < _pin.length;
        final bool isActive = index == _pin.length && !_pinSuccess;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 10),
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isFilled
                ? (_pinError
                    ? AppColors.error
                    : _pinSuccess
                        ? AppColors.tertiary
                        : AppColors.primary)
                : Colors.transparent,
            border: Border.all(
              color: isFilled
                  ? Colors.transparent
                  : isActive
                      ? AppColors.primary.withOpacity(0.8)
                      : AppColors.outline.withOpacity(0.4),
              width: 2,
            ),
            boxShadow: isFilled && !_pinError
                ? [
                    BoxShadow(
                      color: (_pinSuccess ? AppColors.tertiary : AppColors.primary)
                          .withOpacity(0.4),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: isFilled
              ? Center(
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _pinError
                          ? Colors.white
                          : _pinSuccess
                              ? Colors.white
                              : AppColors.onPrimary,
                    ),
                  ),
                )
              : null,
        );
      }),
    );
  }

  Widget _buildNumberPad() {
    return Column(
      children: [
        _buildNumberRow(['1', '2', '3']),
        const SizedBox(height: 16),
        _buildNumberRow(['4', '5', '6']),
        const SizedBox(height: 16),
        _buildNumberRow(['7', '8', '9']),
        const SizedBox(height: 16),
        _buildBottomRow(),
      ],
    );
  }

  Widget _buildNumberRow(List<String> numbers) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: numbers.map((n) => _buildNumberButton(n)).toList(),
    );
  }

  Widget _buildNumberButton(String number) {
    return GestureDetector(
      onTap: () => _onNumberPressed(number),
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surfaceContainer.withOpacity(0.4),
          border: Border.all(
            color: AppColors.outline.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            number,
            style: GoogleFonts.manrope(
              fontSize: 26,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _hasBiometrics
            ? GestureDetector(
                onTap: _onBiometricLogin,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surfaceContainer.withOpacity(0.2),
                  ),
                  child: Icon(
                    _biometricType == BiometricType.face
                        ? Icons.face_rounded
                        : Icons.fingerprint_rounded,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
              )
            : const SizedBox(width: 72, height: 72),
        _buildNumberButton('0'),
        GestureDetector(
          onTap: _onBackspacePressed,
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceContainer.withOpacity(0.2),
            ),
            child: Icon(
              Icons.backspace_outlined,
              color: AppColors.onSurfaceVariant.withOpacity(0.7),
              size: 24,
            ),
          ),
        ),
      ],
    );
  }
}
