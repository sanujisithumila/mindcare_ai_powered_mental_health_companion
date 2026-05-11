import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/auth_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/audio_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/data_privacy_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/utils/validators.dart';
import 'package:mindcare_ai_powered_mental_health_companion/components/auth/password_strength_indicator.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/consent/data_consent_dialog.dart';
import 'package:flutter/services.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  final AuthService _authService = AuthService();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _agreedToTerms = false;
  bool _isLoading = false;

  // Letter-by-letter for "Get Started"
  final String _titleText = "Get Started";
  int _visibleLetters = 0;
  Timer? _letterTimer;

  @override
  void initState() {
    super.initState();
    AudioService().stop();
    _passwordController.addListener(() => setState(() {}));
    _startTitleAnimation();
  }

  void _startTitleAnimation() {
    _letterTimer = Timer.periodic(const Duration(milliseconds: 80), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_visibleLetters < _titleText.length) {
          _visibleLetters++;
        } else {
          timer.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _letterTimer?.cancel();
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool _hasFormData() {
    return _fullNameController.text.trim().isNotEmpty ||
        _emailController.text.trim().isNotEmpty ||
        _phoneController.text.trim().isNotEmpty ||
        _passwordController.text.trim().isNotEmpty ||
        _confirmController.text.trim().isNotEmpty;
  }

  Future<bool> _handleBackPress() async {
    if (!_hasFormData()) {
      return true;
    }

    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text('Discard Changes?'),
            content: const Text(
              'You have unsaved changes. Are you sure you want to go back?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Discard'),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade600,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Dismiss',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF00BFA5),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<bool> _emailAlreadyExists(String email) async {
    // Primary check in Firebase Authentication.
    try {
      // ignore: deprecated_member_use
      final methods = await FirebaseAuth.instance.fetchSignInMethodsForEmail(
        email,
      );
      if (methods.isNotEmpty) return true;
    } on FirebaseAuthException {
      // Fall back to users collection check below.
    }

    // Fallback for projects where auth method lookup is restricted.
    final emailLower = email.toLowerCase();
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .where('email', isEqualTo: emailLower)
        .limit(1)
        .get();

    if (doc.docs.isNotEmpty) return true;

    final originalCaseDoc = await FirebaseFirestore.instance
        .collection('users')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();
    return originalCaseDoc.docs.isNotEmpty;
  }

  Future<void> _register() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    if (!_agreedToTerms) {
      _showErrorSnackBar('Please agree to the Terms & Conditions');
      return;
    }

    final fullName = _fullNameController.text.trim();
    final email = _emailController.text.trim().toLowerCase();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text.trim();

    // Step 1: Check if email is already registered before showing consent
    setState(() => _isLoading = true);
    try {
      if (!mounted) return;
      final emailExists = await _emailAlreadyExists(email);
      if (emailExists) {
        _showErrorSnackBar(
          'This email is already registered. Please use another email.',
        );
        return;
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      if (e.code == 'invalid-email') {
        _showErrorSnackBar('Invalid email address format.');
        return;
      }
      // other errors — proceed to signup which will surface them
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }

    if (!mounted) return;

    // Step 2: Attempt signup first so duplicate-email errors are shown
    // before consent is displayed.
    setState(() => _isLoading = true);
    try {
      final user = await _authService.signUp(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
      );

      if (user == null || !mounted) return;

      // Step 3: Show consent dialog only after successful registration.
      final consents = await showDialog<Map<String, bool>>(
        context: context,
        barrierDismissible: false,
        builder: (context) => const DataConsentDialog(),
      );

      if (!mounted) return;

      if (consents != null) {
        await DataPrivacyService().saveConsentRecord(
          userId: user.uid,
          consents: consents,
        );
      }

      if (!mounted) return;

      _showSuccessSnackBar('Account created successfully! Please log in.');
      Navigator.pushReplacementNamed(context, '/login');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      String errorMessage;
      switch (e.code) {
        case 'email-already-in-use':
          errorMessage =
              'This email is already registered. Please use another email.';
          break;
        case 'weak-password':
          errorMessage = 'Password must be at least 6 characters.';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid email address format.';
          break;
        default:
          errorMessage = 'Registration failed. Please try again.';
      }
      _showErrorSnackBar(errorMessage);
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackBar('Registration failed. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _handleBackPress();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          body: Stack(
            children: [
              _buildGradientBackground(),
              _buildBackButton(),
              _buildSignupForm(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGradientBackground() {
    return Container(
      height: MediaQuery.of(context).size.height * 0.35,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0E365E), Color(0xFF00BFA5)],
          begin: Alignment.topLeft,
          end: Alignment.topRight,
        ),
      ),
    );
  }

  Widget _buildBackButton() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Align(
          alignment: Alignment.topLeft,
          child: GestureDetector(
            onTap: () async {
              final shouldPop = await _handleBackPress();
              if (shouldPop && mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.arrow_back, color: Colors.white),
                        const SizedBox(width: 8),
                        Text(
                          AppLocalizations.of(context)!.back,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
          ),
        ),
      ),
    );
  }

  Widget _buildSignupForm() {
    return Positioned(
      top: MediaQuery.of(context).size.height * 0.25,
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(40),
            topRight: Radius.circular(40),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
              spreadRadius: 5,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 25),
                _buildTitle(),
                const SizedBox(height: 26),
                _buildFullNameField(),
                const SizedBox(height: 16),
                _buildEmailField(),
                const SizedBox(height: 16),
                _buildPhoneField(),
                const SizedBox(height: 16),
                _buildPasswordField(),
                const SizedBox(height: 12),
                PasswordStrengthIndicator(password: _passwordController.text),
                const SizedBox(height: 16),
                _buildConfirmPasswordField(),
                const SizedBox(height: 16),
                _buildTermsCheckbox(),
                const SizedBox(height: 20),
                _buildRegisterButton(),
                const SizedBox(height: 10),
                _buildLoginLink(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    final code = Localizations.localeOf(context).languageCode;
    final headingSize = (code == 'si' || code == 'ta') ? 27.0 : 32.0;
    return Text(
      AppLocalizations.of(context)!.getStarted,
      style: TextStyle(
        fontSize: headingSize,
        fontWeight: FontWeight.bold,
        color: Color(0xFF0E365E),
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildFullNameField() {
    return _buildInputFieldContainer(
      child: _buildInputField(
        hint: l.fullName,
        icon: Icons.person,
        controller: _fullNameController,
        validator: (value) {
          final trimmed = value?.trim();
          if (trimmed == null || trimmed.isEmpty) {
            return l.fullName;
          }
          return Validators.validateFullName(trimmed);
        },
        maxLength: Validators.maxNameLength,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z\s\-']")),
        ],
      ),
    );
  }

  Widget _buildEmailField() {
    return _buildInputFieldContainer(
      child: _buildInputField(
        hint: l.email,
        icon: Icons.email,
        controller: _emailController,
        validator: (value) => Validators.validateEmail(value?.trim()),
        maxLength: Validators.maxEmailLength,
        keyboardType: TextInputType.emailAddress,
      ),
    );
  }

  Widget _buildPhoneField() {
    return _buildInputFieldContainer(
      child: _buildInputField(
        hint: l.phoneNumber,
        icon: Icons.phone,
        controller: _phoneController,
        validator: (value) => Validators.validatePhone(value?.trim()),
        maxLength: Validators.maxPhoneLength,
        keyboardType: TextInputType.phone,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[\d\s\-\(\)\+]')),
        ],
      ),
    );
  }

  Widget _buildPasswordField() {
    return _buildInputFieldContainer(
      child: _buildInputField(
        hint: l.password,
        icon: Icons.lock,
        isPassword: true,
        obscure: _obscurePassword,
        toggleObscure: () =>
            setState(() => _obscurePassword = !_obscurePassword),
        controller: _passwordController,
        validator: (value) => Validators.validatePasswordStrict(value?.trim()),
        maxLength: Validators.maxPasswordLength,
      ),
    );
  }

  Widget _buildConfirmPasswordField() {
    return _buildInputFieldContainer(
      child: _buildInputField(
        hint: l.confirmPassword,
        icon: Icons.lock,
        isPassword: true,
        obscure: _obscureConfirm,
        toggleObscure: () => setState(() => _obscureConfirm = !_obscureConfirm),
        controller: _confirmController,
        validator: (value) => Validators.validateConfirmPassword(
          value?.trim(),
          _passwordController.text.trim(),
        ),
        maxLength: Validators.maxPasswordLength,
      ),
    );
  }

  Widget _buildTermsCheckbox() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          value: _agreedToTerms,
          activeColor: const Color(0xFF00BFA5),
          onChanged: (value) => setState(() => _agreedToTerms = value ?? false),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black54, fontSize: 14),
                children: [
                  TextSpan(text: '${l.agreeToTerms} '),
                  TextSpan(
                    text: l.termsAndConditions,
                    style: const TextStyle(
                      color: Color(0xFF00BFA5),
                      fontWeight: FontWeight.bold,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () =>
                          Navigator.pushNamed(context, '/terms_conditions'),
                  ),
                  TextSpan(text: ' ${l.and} '),
                  TextSpan(
                    text: l.privacyPolicy,
                    style: const TextStyle(
                      color: Color(0xFF00BFA5),
                      fontWeight: FontWeight.bold,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () =>
                          Navigator.pushNamed(context, '/privacy_policy'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: (_isLoading || !_agreedToTerms) ? null : _register,
        style: ElevatedButton.styleFrom(
          backgroundColor: _agreedToTerms
              ? const Color(0xFF0E365E)
              : Colors.grey,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: 5,
          shadowColor: Colors.black.withValues(alpha: 0.2),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                l.register,
                style: TextStyle(
                  color: _agreedToTerms ? Colors.white : Colors.black54,
                  fontSize: 18,
                ),
              ),
      ),
    );
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '${l.alreadyHaveAccount} ',
          style: const TextStyle(color: Colors.black54),
        ),
        GestureDetector(
          onTap: () => Navigator.pushReplacementNamed(context, '/login'),
          child: Text(
            l.login,
            style: const TextStyle(
              color: Color(0xFF00BFA5),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInputFieldContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildInputField({
    required String hint,
    required IconData icon,
    bool isPassword = false,
    bool obscure = false,
    VoidCallback? toggleObscure,
    TextEditingController? controller,
    String? Function(String?)? validator,
    int? maxLength,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword ? obscure : false,
      style: const TextStyle(color: Colors.black87),
      validator: validator,
      maxLength: maxLength,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.black45),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black38),
        filled: true,
        fillColor: Colors.black12.withValues(alpha: 0.03),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  obscure ? Icons.visibility_off : Icons.visibility,
                  color: Colors.black45,
                ),
                onPressed: toggleObscure,
              )
            : null,
        counterText: '',
        errorStyle: const TextStyle(color: Colors.red, fontSize: 12),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Colors.red),
        ),
      ),
    );
  }
}
