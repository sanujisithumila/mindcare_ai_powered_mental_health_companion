import 'package:flutter/material.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import '../../services/auth_service.dart';
import '../../services/data_privacy_service.dart';
import '../../routes/routes.dart';

class SettingsCard extends StatelessWidget {
  final Color calmPurple;
  final Color accentGreen;

  const SettingsCard({
    super.key,
    required this.calmPurple,
    required this.accentGreen,
  });

  String _t(BuildContext context, String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }

  bool _isSinhalaOrTamil(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    return code == 'si' || code == 'ta';
  }

  Future<void> _handleLogout(BuildContext context) async {
    final l = AppLocalizations.of(context)!;
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          l.confirmLogoutTitle,
          style: TextStyle(
            fontSize: _isSinhalaOrTamil(context) ? 17 : 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          l.confirmLogoutMessage,
          style: TextStyle(fontSize: _isSinhalaOrTamil(context) ? 12 : 14),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel, style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(l.logout),
          ),
        ],
      ),
    );

    if (shouldLogout == true && context.mounted) {
      final nav = Navigator.of(context);
      try {
        await AuthService().signOut();
      } catch (_) {
        // Sign-out errors are non-fatal; Firebase auth is cleared locally
        // regardless, so we still navigate the user to the login screen.
      }
      // Navigate unconditionally — auth state is cleared, must go to login.
      nav.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
    }
  }

  Future<void> _handleDeleteAccount(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: Colors.red,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _t(
                  context,
                  'Delete Account?',
                  'ගිණුම මකා දමන්නද?',
                  'கணக்கை நீக்கவா?',
                ),
                style: TextStyle(
                  fontSize: _isSinhalaOrTamil(context) ? 19 : 21,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _t(
                context,
                'This action will permanently delete:',
                'මෙම ක්‍රියාව ස්ථිරවම මකා දමයි:',
                'இந்த செயல் நிரந்தரமாக நீக்கும்:',
              ),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: _isSinhalaOrTamil(context) ? 13 : 14,
              ),
            ),
            const SizedBox(height: 12),
            _buildDeleteItem(
              _t(
                context,
                'All your personal information',
                'ඔබගේ සියලු පුද්ගලික තොරතුරු',
                'உங்கள் அனைத்து தனிப்பட்ட தகவலும்',
              ),
            ),
            _buildDeleteItem(
              _t(
                context,
                'Mood logs and journal entries',
                'මනෝභාව සටහන් සහ දිනපොත ප්‍රවේශයන්',
                'மனநிலை பதிவுகள் மற்றும் ஜர்னல் பதிவுகள்',
              ),
            ),
            _buildDeleteItem(
              _t(
                context,
                'Session history and data',
                'සැසි ඉතිහාසය සහ දත්ත',
                'அமர்வு வரலாறு மற்றும் தரவு',
              ),
            ),
            _buildDeleteItem(
              _t(
                context,
                'Your account credentials',
                'ඔබගේ ගිණුම් පිවිසුම් තොරතුරු',
                'உங்கள் கணக்கு நுழைவு விவரங்கள்',
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.red, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _t(
                        context,
                        'This cannot be undone',
                        'මෙය ආපසු හැරවිය නොහැක',
                        'இதை மீட்டெடுக்க முடியாது',
                      ),
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(_t(context, 'Cancel', 'අවලංගු කරන්න', 'ரத்து செய்')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              _t(
                context,
                'Delete Permanently',
                'ස්ථිරව මකා දමන්න',
                'நிரந்தரமாக நீக்கு',
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: accentGreen),
                const SizedBox(height: 16),
                Text(
                  _t(
                    context,
                    'Deleting your data...',
                    'ඔබගේ දත්ත මකා දමමින්...',
                    'உங்கள் தரவை நீக்குகிறது...',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      final success = await DataPrivacyService().deleteAllUserData();

      if (context.mounted) {
        Navigator.pop(context);

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle, color: Color(0xFF00897B)),
                  SizedBox(width: 12),
                  Text(
                    'Account deleted successfully',
                    style: TextStyle(color: Color(0xFF004D40)),
                  ),
                ],
              ),
              backgroundColor: Color(0xFFE0F7FA),
            ),
          );
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.login,
            (route) => false,
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Failed to delete account. Please try again.',
                style: TextStyle(color: Colors.red),
              ),
              backgroundColor: Color(0xFFFFEBEE),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: ${e.toString()}',
              style: const TextStyle(color: Colors.red),
            ),
            backgroundColor: const Color(0xFFFFEBEE),
          ),
        );
      }
    }
  }

  Widget _buildDeleteItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.close, color: Colors.red, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingsTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? subtitle,
    required Color iconColor,
    required Color iconBg,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      children: [
        // Settings group
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [Color(0xFFF8FCFF), Color(0xFFEFF8F4)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: const Color(0xFFDDECF5)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                children: [
                  _settingsTile(
                    context: context,
                    icon: Icons.privacy_tip_rounded,
                    title: l.privacySettings,
                    iconColor: const Color(0xFF0E365E),
                    iconBg: const Color(0xFFE8EEF5),
                    onTap: () =>
                        Navigator.pushNamed(context, '/privacy_settings'),
                  ),
                  _divider(),
                  _settingsTile(
                    context: context,
                    icon: Icons.lock_rounded,
                    title: l.changePassword,
                    iconColor: const Color(0xFF00897B),
                    iconBg: const Color(0xFFE0F7F4),
                    onTap: () =>
                        Navigator.pushNamed(context, '/change_password'),
                  ),
                  _divider(),
                  _settingsTile(
                    context: context,
                    icon: Icons.language_rounded,
                    title: l.languages,
                    iconColor: const Color(0xFF1976D2),
                    iconBg: const Color(0xFFE3F0FC),
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.languageSettings,
                    ),
                  ),
                  _divider(),
                  _settingsTile(
                    context: context,
                    icon: Icons.support_agent_rounded,
                    title: l.supportAndHelp,
                    iconColor: const Color(0xFF26A69A),
                    iconBg: const Color(0xFFE0F4F2),
                    onTap: () => Navigator.pushNamed(context, '/support_help'),
                  ),
                  _divider(),
                  _settingsTile(
                    context: context,
                    icon: Icons.feedback_rounded,
                    title: l.feedback,
                    iconColor: const Color(0xFFF4A261),
                    iconBg: const Color(0xFFFFF4EC),
                    onTap: () => Navigator.pushNamed(context, '/feedback'),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 10),

        // Danger zone
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [Color(0xFFFFFAFA), Color(0xFFFFF3F3)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: const Color(0xFFFFE1E1)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                children: [
                  _settingsTile(
                    context: context,
                    icon: Icons.delete_forever_rounded,
                    title: l.deleteMyData,
                    subtitle: l.permanentlyRemovesAllData,
                    iconColor: Colors.red,
                    iconBg: const Color(0xFFFFEBEE),
                    onTap: () => _handleDeleteAccount(context),
                  ),
                  _divider(),
                  _settingsTile(
                    context: context,
                    icon: Icons.logout_rounded,
                    title: l.logout,
                    iconColor: Colors.red,
                    iconBg: const Color(0xFFFFEBEE),
                    onTap: () => _handleLogout(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _divider() => const Divider(height: 1, indent: 54, endIndent: 4);
}
