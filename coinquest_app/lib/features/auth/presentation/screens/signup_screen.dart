import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import 'package:coinquest_app/core/constants/app_colors.dart';
import 'package:coinquest_app/core/routing/app_router.dart';
import 'package:coinquest_app/data/repositories/auth_repository.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authRepo = AuthRepository();

  final _emailCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _parentEmailCtrl = TextEditingController();
  final _parentPhoneCtrl = TextEditingController();

  DateTime? _dob;
  bool _isLoading = false;
  String? _errorMessage;

  // Derived from DOB — null until a date is picked.
  bool? get _isJunior {
    if (_dob == null) return null;
    final age = _calculateAge(_dob!);
    if (age >= 13 && age <= 15) return true;
    if (age >= 16 && age <= 18) return false;
    return null; // outside supported range
  }

  int _calculateAge(DateTime dob) {
    final now = DateTime.now();
    int age = now.year - dob.year;
    if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) age--;
    return age;
  }

  Future<void> _pickDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2010),
      firstDate: DateTime(1995),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _dob = picked);
  }

  Future<void> _onSignup() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dob == null) {
      setState(() => _errorMessage = 'Please select your date of birth.');
      return;
    }
    final isJunior = _isJunior;
    if (isJunior == null) {
      setState(() => _errorMessage = 'CoinQuest is currently for ages 13-18 only.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final data = {
      'email': _emailCtrl.text.trim(),
      'username': _usernameCtrl.text.trim(),
      'phone_number': _phoneCtrl.text.trim(),
      'date_of_birth': _dob!.toIso8601String().split('T').first,
      'password': _passwordCtrl.text,
      'pin': _pinCtrl.text,
      if (isJunior) 'parent_email': _parentEmailCtrl.text.trim(),
      if (isJunior) 'parent_phone': _parentPhoneCtrl.text.trim(),
    };

    final result = await _authRepo.signup(isJunior: isJunior, data: data);

    setState(() => _isLoading = false);

    if (result.success) {
      if (mounted) context.go(isJunior ? AppRoutes.home : AppRoutes.proHome);
    } else {
      setState(() => _errorMessage = result.errorMessage);
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _usernameCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _pinCtrl.dispose();
    _parentEmailCtrl.dispose();
    _parentPhoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.onSurface, size: 18),
          onPressed: () => context.go(AppRoutes.welcome),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Create Your Account',
                    style: GoogleFonts.manrope(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.onSurface)),
                const SizedBox(height: 6),
                Text('Your date of birth decides your CoinQuest experience.',
                    style: GoogleFonts.inter(fontSize: 13, color: AppColors.onSurfaceVariant)),
                const SizedBox(height: 24),

                _buildField(_usernameCtrl, 'Username', validator: (v) => v!.isEmpty ? 'Required' : null),
                _buildField(_emailCtrl, 'Email', keyboardType: TextInputType.emailAddress,
                    validator: (v) => v!.contains('@') ? null : 'Enter a valid email'),
                _buildField(_phoneCtrl, 'Phone Number', keyboardType: TextInputType.phone,
                    validator: (v) => v!.isEmpty ? 'Required' : null),

                const SizedBox(height: 8),
                _buildDobPicker(),

                if (_isJunior == true) ...[
                  const SizedBox(height: 16),
                  Text('PARENT CONTACT (Required for ages 13-15)',
                      style: GoogleFonts.jetBrainsMono(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.secondary, letterSpacing: 1)),
                  const SizedBox(height: 10),
                  _buildField(_parentEmailCtrl, "Parent's Email", keyboardType: TextInputType.emailAddress),
                  _buildField(_parentPhoneCtrl, "Parent's Phone", keyboardType: TextInputType.phone),
                ],

                const SizedBox(height: 8),
                _buildField(_passwordCtrl, 'Password', obscure: true,
                    validator: (v) => v!.length < 8 ? 'Minimum 8 characters' : null),
                _buildField(_pinCtrl, '4-Digit PIN', obscure: true, keyboardType: TextInputType.number, maxLength: 4,
                    validator: (v) => v!.length != 4 ? 'Must be exactly 4 digits' : null),

                if (_errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(_errorMessage!, style: GoogleFonts.inter(fontSize: 13, color: AppColors.error)),
                ],

                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _onSignup,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(64)),
                    ),
                    child: _isLoading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text('Create Account',
                            style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.onPrimary)),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDobPicker() {
    return GestureDetector(
      onTap: _pickDob,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer.withOpacity(0.6),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outlineVariant.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _dob == null ? 'Date of Birth' : '${_dob!.day}/${_dob!.month}/${_dob!.year}',
              style: GoogleFonts.inter(fontSize: 14, color: _dob == null ? AppColors.onSurfaceVariant : AppColors.onSurface),
            ),
            Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.onSurfaceVariant),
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
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        maxLength: maxLength,
        validator: validator,
        style: GoogleFonts.inter(color: AppColors.onSurface),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.inter(color: AppColors.onSurfaceVariant, fontSize: 13),
          filled: true,
          fillColor: AppColors.surfaceContainer.withOpacity(0.6),
          counterText: '',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
      ),
    );
  }
}