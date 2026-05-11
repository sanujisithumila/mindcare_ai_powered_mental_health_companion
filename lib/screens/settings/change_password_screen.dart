import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  static const _navy = Color(0xFF0E365E);
  static const _teal = Color(0xFF26A69A);
  static const _amber = Color(0xFFF4A261);
  static const _bg = Color(0xFFF8FAFF);

  final _formKey = GlobalKey<FormState>();
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;
  bool _loading = false;
  String? _error;

  String _t(String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }

  // Password strength
  int _strength = 0; // 0–4:  weak → strong

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _evaluateStrength(String pw) {
    int s = 0;
    if (pw.length >= 8) s++;
    if (RegExp(r'[A-Z]').hasMatch(pw)) s++;
    if (RegExp(r'[0-9]').hasMatch(pw)) s++;
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(pw)) s++;
    setState(() => _strength = s);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final user = FirebaseAuth.instance.currentUser!;
      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: _currentCtrl.text.trim(),
      );

      // Re-authenticate
      await user.reauthenticateWithCredential(cred);
      // Update password
      await user.updatePassword(_newCtrl.text.trim());

      if (!mounted) return;
      setState(() => _loading = false);
      _currentCtrl.clear();
      _newCtrl.clear();
      _confirmCtrl.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white),
              const SizedBox(width: 10),
              Text(
                _t(
                  'Password updated successfully',
                  'මුරපදය සාර්ථකව යාවත්කාලීන කළා',
                  'கடவுச்சொல் வெற்றிகரமாக புதுப்பிக்கப்பட்டது',
                ),
              ),
            ],
          ),
          backgroundColor: _teal,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      String msg = _t(
        'Failed to update password.',
        'මුරපදය යාවත්කාලීන කිරීම අසාර්ථකයි.',
        'கடவுச்சொல்லை புதுப்பிக்க முடியவில்லை.',
      );
      if (e.code == 'wrong-password') {
        msg = _t(
          'Current password is incorrect.',
          'වත්මන් මුරපදය වැරදියි.',
          'தற்போதைய கடவுச்சொல் தவறானது.',
        );
      }
      if (e.code == 'requires-recent-login') {
        msg = _t(
          'Please log out and log back in.',
          'කරුණාකර ඉවත්ව නැවත පිවිසෙන්න.',
          'வெளியேறி மீண்டும் உள்நுழையவும்.',
        );
      }
      if (e.code == 'weak-password') {
        msg = _t(
          'New password is too weak.',
          'නව මුරපදය අතිශය දුර්වලයි.',
          'புதிய கடவுச்சொல் மிகவும் பலவீனமாக உள்ளது.',
        );
      }
      setState(() {
        _loading = false;
        _error = msg;
      });
    }
  }

  Color get _strengthColor {
    switch (_strength) {
      case 1:
        return Colors.red;
      case 2:
        return _amber;
      case 3:
        return Colors.orange;
      case 4:
        return _teal;
      default:
        return Colors.grey.shade300;
    }
  }

  String get _strengthLabel {
    switch (_strength) {
      case 1:
        return _t('Weak', 'දුර්වල', 'பலவீனம்');
      case 2:
        return _t('Fair', 'සාමාන්‍ය', 'சராசரி');
      case 3:
        return _t('Good', 'හොඳ', 'நன்று');
      case 4:
        return _t('Strong', 'ශක්තිමත්', 'வலிமையானது');
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            clipBehavior: Clip.antiAlias,
            backgroundColor: _navy,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(44)),
            ),
            expandedHeight: 76,
            leadingWidth: 42,
            titleSpacing: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              _t(
                'Change Password',
                'මුරපදය වෙනස් කරන්න',
                'கடவுச்சொல்லை மாற்றவும்',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [_navy, Color(0xFF26A69A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Info banner
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _teal.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _teal.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            color: _teal,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _t(
                                'Use a strong password with at least 8 characters, uppercase, numbers and symbols.',
                                'අවම වශයෙන් අක්ෂර 8ක්, ලොකු අකුරු, අංක සහ සංකේත සමඟ ශක්තිමත් මුරපදයක් භාවිත කරන්න.',
                                'குறைந்தது 8 எழுத்துகள், பெரிய எழுத்து, எண்கள் மற்றும் குறியீடுகளுடன் வலுவான கடவுச்சொல்லைப் பயன்படுத்தவும்.',
                              ),
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Colors.grey[700],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),
                    _fieldLabel(
                      _t(
                        'Current Password',
                        'වත්මන් මුරපදය',
                        'தற்போதைய கடவுச்சொல்',
                      ),
                    ),
                    const SizedBox(height: 8),
                    _passwordField(
                      controller: _currentCtrl,
                      hint: _t(
                        'Enter your current password',
                        'වත්මන් මුරපදය ඇතුළු කරන්න',
                        'தற்போதைய கடவுச்சொல்லை உள்ளிடவும்',
                      ),
                      visible: _showCurrent,
                      onToggle: () =>
                          setState(() => _showCurrent = !_showCurrent),
                      validator: (v) => (v == null || v.isEmpty)
                          ? _t('Required', 'අවශ්‍යයි', 'தேவை')
                          : null,
                    ),

                    const SizedBox(height: 20),
                    _fieldLabel(
                      _t('New Password', 'නව මුරපදය', 'புதிய கடவுச்சொல்'),
                    ),
                    const SizedBox(height: 8),
                    _passwordField(
                      controller: _newCtrl,
                      hint: _t(
                        'Enter new password',
                        'නව මුරපදය ඇතුළු කරන්න',
                        'புதிய கடவுச்சொல்லை உள்ளிடவும்',
                      ),
                      visible: _showNew,
                      onToggle: () => setState(() => _showNew = !_showNew),
                      onChanged: _evaluateStrength,
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return _t('Required', 'අවශ්‍යයි', 'தேவை');
                        }
                        if (v.length < 8) {
                          return _t(
                            'At least 8 characters',
                            'අවම වශයෙන් අක්ෂර 8ක්',
                            'குறைந்தது 8 எழுத்துகள்',
                          );
                        }
                        if (v == _currentCtrl.text) {
                          return _t(
                            'Must differ from current password',
                            'වත්මන් මුරපදයට වඩා වෙනස් විය යුතුයි',
                            'தற்போதைய கடவுச்சொல்லில் இருந்து வேறுபட வேண்டும்',
                          );
                        }
                        return null;
                      },
                    ),

                    // Strength bar
                    if (_newCtrl.text.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: _strength / 4,
                                backgroundColor: Colors.grey.shade200,
                                valueColor: AlwaysStoppedAnimation(
                                  _strengthColor,
                                ),
                                minHeight: 6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            _strengthLabel,
                            style: TextStyle(
                              fontSize: 12,
                              color: _strengthColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 20),
                    _fieldLabel(
                      _t(
                        'Confirm New Password',
                        'නව මුරපදය තහවුරු කරන්න',
                        'புதிய கடவுச்சொல்லை உறுதிப்படுத்தவும்',
                      ),
                    ),
                    const SizedBox(height: 8),
                    _passwordField(
                      controller: _confirmCtrl,
                      hint: _t(
                        'Confirm new password',
                        'නව මුරපදය තහවුරු කරන්න',
                        'புதிய கடவுச்சொல்லை உறுதிப்படுத்தவும்',
                      ),
                      visible: _showConfirm,
                      onToggle: () =>
                          setState(() => _showConfirm = !_showConfirm),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return _t('Required', 'අවශ්‍යයි', 'தேவை');
                        }
                        if (v != _newCtrl.text) {
                          return _t(
                            'Passwords do not match',
                            'මුරපද ගැලපෙන්නේ නැහැ',
                            'கடவுச்சொற்கள் பொருந்தவில்லை',
                          );
                        }
                        return null;
                      },
                    ),

                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.red.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _error!,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 32),
                    _submitButton(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: _navy,
      ),
    );
  }

  Widget _passwordField({
    required TextEditingController controller,
    required String hint,
    required bool visible,
    required VoidCallback onToggle,
    ValueChanged<String>? onChanged,
    FormFieldValidator<String>? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: !visible,
      onChanged: onChanged,
      validator: validator,
      style: const TextStyle(fontSize: 14, color: _navy),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _teal, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.red),
        ),
        suffixIcon: IconButton(
          icon: Icon(
            visible ? Icons.visibility_off_rounded : Icons.visibility_rounded,
            color: Colors.grey[400],
            size: 20,
          ),
          onPressed: onToggle,
        ),
      ),
    );
  }

  Widget _submitButton() {
    return GestureDetector(
      onTap: _loading ? null : _submit,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 52,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _loading ? [Colors.grey, Colors.grey] : [_navy, _teal],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: _loading
              ? []
              : [
                  BoxShadow(
                    color: _navy.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        alignment: Alignment.center,
        child: _loading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_reset_rounded, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    _t(
                      'Update Password',
                      'මුරපදය යාවත්කාලීන කරන්න',
                      'கடவுச்சொல்லை புதுப்பிக்கவும்',
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
