import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportHelpScreen extends StatelessWidget {
  const SupportHelpScreen({super.key});

  static const _navy = Color(0xFF0E365E);
  static const _teal = Color(0xFF26A69A);
  static const _bg = Color(0xFFF8FAFF);

  static const _faqs = [
    _FaqItem(
      q: 'How does the AI chatbot work?',
      a: 'MindCare uses Google Gemini AI to provide empathetic, personalised conversations. It reads your mood logs and journal entries to give context-aware support. It is a companion tool — not a replacement for professional care.',
    ),
    _FaqItem(
      q: 'Are my journal entries private?',
      a: 'Yes. All journal entries are stored securely under your unique account and are only accessible to you. Data is encrypted in Firebase Firestore.',
    ),
    _FaqItem(
      q: 'How do I book a counselling session?',
      a: 'Go to the Booking tab from the bottom navigation bar. Search or browse available counsellors, pick a date and time, and complete payment to confirm your session.',
    ),
    _FaqItem(
      q: 'Why are push notifications not showing?',
      a: 'Make sure notification permissions are enabled in your phone\'s App Settings. Go to Settings → Apps → MindCare → Notifications → Allow.',
    ),
    _FaqItem(
      q: 'How do I change the app language?',
      a: 'Go to Profile → Languages. MindCare supports English, Sinhala, and Tamil.',
    ),
    _FaqItem(
      q: 'What is the crisis helpline?',
      a: 'If you or someone you know is in crisis, please call iCall: 9152987821 or Vandrevala Foundation: 1860-2662-345. These are available 24/7.',
    ),
    _FaqItem(
      q: 'How do I delete my account?',
      a: 'Go to Profile → scroll to the Settings card → Delete My Data. This permanently removes all your data from our servers.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: _navy,
            expandedHeight: 120,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: const Text(
                'Support & Help',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_navy, Color(0xFF4A90E2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 28, right: 20),
                    child: Icon(
                      Icons.support_agent_rounded,
                      size: 70,
                      color: Colors.white.withValues(alpha: 0.07),
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Quick contact
                _sectionLabel(
                  Icons.contact_support_outlined,
                  'Contact Us',
                  _navy,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _contactCard(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: 'support@mindcare.ai',
                        color: const Color(0xFF4A90E2),
                        onTap: () => _launchUrl('mailto:support@mindcare.ai'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _contactCard(
                        icon: Icons.language_rounded,
                        label: 'Website',
                        value: 'mindcare.ai',
                        color: _teal,
                        onTap: () => _launchUrl('https://mindcare.ai'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
                // Crisis support
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.red.shade50, Colors.orange.shade50],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.red.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.emergency_rounded,
                              color: Colors.red,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Crisis Helplines',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _helplineTile('iCall', '9152987821', 'tel:9152987821'),
                      const SizedBox(height: 8),
                      _helplineTile(
                        'Vandrevala Foundation',
                        '1860-2662-345',
                        'tel:18602662345',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Available 24/7. You are not alone.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                _sectionLabel(
                  Icons.quiz_outlined,
                  'Frequently Asked Questions',
                  _navy,
                ),
                const SizedBox(height: 10),
                ..._faqs.map((faq) => _FaqTile(faq: faq)),

                const SizedBox(height: 24),
                _sectionLabel(Icons.info_outlined, 'App Information', _navy),
                const SizedBox(height: 10),
                _card([
                  _infoRow('Version', '1.0.0'),
                  _divider(),
                  _infoRow('Platform', 'Android / iOS'),
                  _divider(),
                  _infoRow('AI Engine', 'Google Gemini 2.5 Flash'),
                  _divider(),
                  _infoRow('Backend', 'Firebase + Node.js'),
                ]),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(IconData icon, String label, Color color) {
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

  Widget _contactCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[500],
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _navy,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _helplineTile(String name, String number, String tel) {
    return GestureDetector(
      onTap: () => _launchUrl(tel),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            const Icon(Icons.phone_rounded, color: Colors.red, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
            Text(
              number,
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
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

  Widget _infoRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Text(
            key,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _navy,
            ),
          ),
          const Spacer(),
          Text(value, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _divider() => const Divider(height: 1, color: Color(0xFFEEEEEE));

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }
}

class _FaqItem {
  final String q;
  final String a;
  const _FaqItem({required this.q, required this.a});
}

class _FaqTile extends StatefulWidget {
  final _FaqItem faq;
  const _FaqTile({required this.faq});
  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0E365E).withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.faq.q,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Color(0xFF0E365E),
                        ),
                      ),
                    ),
                    Icon(
                      _expanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: Colors.grey,
                    ),
                  ],
                ),
                if (_expanded) ...[
                  const SizedBox(height: 10),
                  Text(
                    widget.faq.a,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
