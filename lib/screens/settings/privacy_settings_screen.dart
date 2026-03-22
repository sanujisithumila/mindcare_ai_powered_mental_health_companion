import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({super.key});

  @override
  State<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  static const _navy = Color(0xFF0E365E);
  static const _teal = Color(0xFF26A69A);

  static const _amber = Color(0xFFF4A261);
  static const _bg = Color(0xFFF8FAFF);

  bool _profileVisible = false;
  bool _analyticsEnabled = true;
  bool _crashReports = true;
  bool _personalisedAi = true;
  bool _dataSharing = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      setState(() => _loading = false);
      return;
    }
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      final p = doc.data()?['privacySettings'] as Map<String, dynamic>? ?? {};
      if (mounted) {
        setState(() {
          _profileVisible = p['profileVisible'] as bool? ?? false;
          _analyticsEnabled = p['analyticsEnabled'] as bool? ?? true;
          _crashReports = p['crashReports'] as bool? ?? true;
          _personalisedAi = p['personalisedAi'] as bool? ?? true;
          _dataSharing = p['dataSharing'] as bool? ?? false;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveSettings() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'privacySettings': {
          'profileVisible': _profileVisible,
          'analyticsEnabled': _analyticsEnabled,
          'crashReports': _crashReports,
          'personalisedAi': _personalisedAi,
          'dataSharing': _dataSharing,
        },
      }, SetOptions(merge: true));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Privacy settings saved'),
          backgroundColor: _teal,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          if (_loading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator(color: _teal)),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _sectionHeader(
                    Icons.person_outline_rounded,
                    'Profile Visibility',
                    _navy,
                  ),
                  const SizedBox(height: 8),
                  _card([
                    _toggle(
                      'Public Profile',
                      'Others can see your wellness streaks and mood badges',
                      _profileVisible,
                      (v) => setState(() => _profileVisible = v),
                      Icons.public_rounded,
                      _teal,
                    ),
                  ]),

                  const SizedBox(height: 20),
                  _sectionHeader(
                    Icons.analytics_outlined,
                    'Data & Analytics',
                    _navy,
                  ),
                  const SizedBox(height: 8),
                  _card([
                    _toggle(
                      'Analytics',
                      'Help us improve MindCare with anonymous usage data',
                      _analyticsEnabled,
                      (v) => setState(() => _analyticsEnabled = v),
                      Icons.bar_chart_rounded,
                      _teal,
                    ),
                    _divider(),
                    _toggle(
                      'Crash Reports',
                      'Automatically send crash reports to fix bugs faster',
                      _crashReports,
                      (v) => setState(() => _crashReports = v),
                      Icons.bug_report_outlined,
                      _amber,
                    ),
                    _divider(),
                    _toggle(
                      'Personalised AI',
                      'Use your journal & mood history to tailor AI responses',
                      _personalisedAi,
                      (v) => setState(() => _personalisedAi = v),
                      Icons.psychology_outlined,
                      const Color(0xFF4A90E2),
                    ),
                    _divider(),
                    _toggle(
                      'Data Sharing with Counsellors',
                      'Share mood trends with your booked counsellors',
                      _dataSharing,
                      (v) => setState(() => _dataSharing = v),
                      Icons.share_outlined,
                      Colors.orange,
                    ),
                  ]),

                  const SizedBox(height: 20),
                  _sectionHeader(
                    Icons.shield_outlined,
                    'Your Data Rights',
                    _navy,
                  ),
                  const SizedBox(height: 8),
                  _card([
                    _infoTile(
                      'Download My Data',
                      'Get a copy of all your MindCare data',
                      Icons.download_outlined,
                      const Color(0xFF4A90E2),
                      () => _showComingSoon('Data download'),
                    ),
                    _divider(),
                    _infoTile(
                      'Privacy Policy',
                      'Read how we handle your personal information',
                      Icons.policy_outlined,
                      _teal,
                      () => Navigator.pushNamed(context, '/privacy_policy'),
                    ),
                    _divider(),
                    _infoTile(
                      'Terms of Service',
                      'View terms and conditions',
                      Icons.description_outlined,
                      _navy,
                      () => Navigator.pushNamed(context, '/terms_conditions'),
                    ),
                  ]),

                  const SizedBox(height: 28),
                  _saveButton(),
                ]),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      pinned: true,
      backgroundColor: _navy,
      expandedHeight: 120,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
        title: const Text(
          'Privacy Settings',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_navy, Color(0xFF1A5276)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 30, right: 20),
              child: Icon(
                Icons.lock_rounded,
                size: 70,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(IconData icon, String label, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color.withValues(alpha: 0.8),
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(children: children),
      ),
    );
  }

  Widget _toggle(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
    IconData icon,
    Color iconColor,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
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
                    color: _navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeThumbColor: _teal,
          ),
        ],
      ),
    );
  }

  Widget _infoTile(
    String title,
    String subtitle,
    IconData icon,
    Color iconColor,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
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
                      color: _navy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _divider() => const Divider(
    height: 1,
    indent: 52,
    endIndent: 0,
    color: Color(0xFFEEEEEE),
  );

  Widget _saveButton() {
    return GestureDetector(
      onTap: _saveSettings,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [_navy, Color(0xFF26A69A)]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _navy.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_rounded, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'Save Changes',
              style: TextStyle(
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

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature coming soon'),
        backgroundColor: _amber,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
