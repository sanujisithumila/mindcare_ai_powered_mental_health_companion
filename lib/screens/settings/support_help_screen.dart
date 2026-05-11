import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportHelpScreen extends StatelessWidget {
  const SupportHelpScreen({super.key});

  static const _navy = Color(0xFF0E365E);
  static const _teal = Color(0xFF26A69A);
  static const _bg = Color(0xFFF8FAFF);

  String _t(BuildContext context, String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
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
                context,
                'Support & Help',
                'සහාය සහ උදව්',
                'ஆதரவு மற்றும் உதவி',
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
                  colors: [Color(0xFF0E365E), Color(0xFF26A69A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _sectionLabel(
                  context,
                  Icons.contact_support_outlined,
                  _t(
                    context,
                    'Contact Us',
                    'අප අමතන්න',
                    'எங்களை தொடர்புகொள்ளுங்கள்',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _contactCard(
                        context,
                        icon: Icons.email_outlined,
                        label: _t(context, 'Email', 'ඊමේල්', 'மின்னஞ்சல்'),
                        value: 'support@mindcare.ai',
                        color: const Color(0xFF4A90E2),
                        onTap: () => _launchUrl('mailto:support@mindcare.ai'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _contactCard(
                        context,
                        icon: Icons.language_rounded,
                        label: _t(context, 'Website', 'වෙබ් අඩවිය', 'இணையதளம்'),
                        value: 'mindcare.ai',
                        color: _teal,
                        onTap: () => _launchUrl('https://mindcare.ai'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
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
                      Text(
                        _t(
                          context,
                          'Crisis Helplines',
                          'හදිසි උපකාර අංක',
                          'அவசர உதவி எண்கள்',
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: Colors.red,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _helplineTile(
                        '1926',
                        _t(
                          context,
                          'National Mental Health Helpline',
                          'ජාතික මානසික සෞඛ්‍ය හෙල්ප්ලයින්',
                          'தேசிய மனநலம் உதவி எண்',
                        ),
                        'tel:1926',
                      ),
                      const SizedBox(height: 8),
                      _helplineTile(
                        '1333',
                        _t(
                          context,
                          'CCCline Emotional Support',
                          'CCCline මානසික සහාය',
                          'CCCline உணர்ச்சி ஆதரவு',
                        ),
                        'tel:1333',
                      ),
                      const SizedBox(height: 8),
                      _helplineTile(
                        '+94 11 268 2535',
                        _t(context, 'Sumithrayo', 'සුමිත්‍රයෝ', 'சுமித்ரயோ'),
                        'tel:+94112682535',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _t(
                          context,
                          'Available 24/7. You are not alone.',
                          '24/7 ලබාගත හැක. ඔබ තනිවම නොවේ.',
                          '24/7 கிடைக்கும். நீங்கள் தனியாக இல்லை.',
                        ),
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
                  context,
                  Icons.quiz_outlined,
                  _t(
                    context,
                    'Frequently Asked Questions',
                    'නිතර අසන ප්‍රශ්න',
                    'அடிக்கடி கேட்கப்படும் கேள்விகள்',
                  ),
                ),
                const SizedBox(height: 10),
                ..._faqs(context).map((faq) => _FaqTile(faq: faq)),
                const SizedBox(height: 16),
                _sectionLabel(
                  context,
                  Icons.info_outline_rounded,
                  _t(
                    context,
                    'More Support Options',
                    'අමතර සහාය විකල්ප',
                    'மேலும் ஆதரவு விருப்பங்கள்',
                  ),
                ),
                const SizedBox(height: 8),
                _helperInfoTile(
                  context,
                  title: _t(
                    context,
                    'Response Time',
                    'ප්‍රතිචාර කාලය',
                    'பதில் நேரம்',
                  ),
                  subtitle: _t(
                    context,
                    'Support emails are usually answered within 24 hours.',
                    'සහාය ඊමේල් සාමාන්‍යයෙන් පැය 24 ඇතුළත පිළිතුරු ලැබේ.',
                    'ஆதரவு மின்னஞ்சல்கள் பொதுவாக 24 மணி நேரத்திற்குள் பதிலளிக்கப்படும்.',
                  ),
                  icon: Icons.schedule_rounded,
                ),
                const SizedBox(height: 8),
                _helperInfoTile(
                  context,
                  title: _t(
                    context,
                    'What to Include',
                    'ඇතුළත් කළ යුතු දේ',
                    'சேர்க்க வேண்டியது',
                  ),
                  subtitle: _t(
                    context,
                    'Add screenshots, your device model, and app language for faster support.',
                    'ඉක්මන් සහාය සඳහා තිර රූප, උපාංග ආකෘතිය සහ යෙදුම් භාෂාව එක් කරන්න.',
                    'வேகமான ஆதரவிற்கு திரைப்பிடிப்பு, சாதன மாடல் மற்றும் பயன்பாட்டு மொழியை சேர்க்கவும்.',
                  ),
                  icon: Icons.assignment_turned_in_outlined,
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  List<_FaqItem> _faqs(BuildContext context) => [
    _FaqItem(
      q: _t(
        context,
        'How does the AI chatbot work?',
        'AI චැට්බොට් එක වැඩ කරන්නේ කොහොමද?',
        'AI உரையாடல் எப்படி வேலை செய்கிறது?',
      ),
      a: _t(
        context,
        'MindCare AI provides supportive conversations based on your app activity and mood history. It is a companion tool, not a replacement for professional care.',
        'MindCare AI ඔබගේ යෙදුම් භාවිතය සහ මනෝභාව ඉතිහාසය මත සහායක සංවාද ලබාදෙයි. මෙය වෘත්තීය ප්‍රතිකාරයට විකල්පයක් නොවේ.',
        'MindCare AI உங்கள் பயன்பாடு மற்றும் மனநிலை வரலாற்றின் அடிப்படையில் ஆதரவான உரையாடலை வழங்குகிறது. இது தொழில்முறை சிகிச்சைக்கு மாற்றாக இல்லை.',
      ),
    ),
    _FaqItem(
      q: _t(
        context,
        'Are my journal entries private?',
        'මගේ දිනපොත සටහන් පෞද්ගලිකද?',
        'என் ஜர்னல் பதிவுகள் தனிப்பட்டவையா?',
      ),
      a: _t(
        context,
        'Yes. Journal data is stored under your account and protected by app security controls.',
        'ඔව්. දිනපොත දත්ත ඔබගේ ගිණුම යටතේ සුරක්ෂිතව තබා ඇත.',
        'ஆம். ஜர்னல் தரவு உங்கள் கணக்கின் கீழ் பாதுகாப்பாக சேமிக்கப்படுகிறது.',
      ),
    ),
    _FaqItem(
      q: _t(
        context,
        'How do I book a counselling session?',
        'උපදේශන සැසියක් වෙන්කරගන්නේ කොහොමද?',
        'ஆலோசனை அமர்வை எப்படி முன்பதிவு செய்வது?',
      ),
      a: _t(
        context,
        'Open the Booking tab, choose a counsellor, pick date and time, then confirm payment.',
        'Booking ටැබ් එක විවෘත කර උපදේශකයෙකු තෝරලා දිනය හා වේලාව තෝරා ගෙවීම් තහවුරු කරන්න.',
        'Booking தாவலை திறந்து ஆலோசகரை தேர்ந்து தேதி மற்றும் நேரத்தை தேர்வு செய்து கட்டணத்தை உறுதிசெய்யவும்.',
      ),
    ),
    _FaqItem(
      q: _t(
        context,
        'How can I change app language?',
        'යෙදුම් භාෂාව වෙනස් කරන්නේ කෙසේද?',
        'பயன்பாட்டு மொழியை எப்படி மாற்றுவது?',
      ),
      a: _t(
        context,
        'Go to Profile > Settings > Languages and choose English, Sinhala, or Tamil.',
        'Profile > Settings > Languages වෙත ගොස් English, Sinhala හෝ Tamil තෝරන්න.',
        'Profile > Settings > Languages சென்று English, Sinhala, அல்லது Tamil ஐ தேர்ந்தெடுக்கவும்.',
      ),
    ),
    _FaqItem(
      q: _t(
        context,
        'Can I download my counselling report?',
        'මට උපදේශන වාර්තාව බාගත කළ හැකිද?',
        'என் ஆலோசனை அறிக்கையை பதிவிறக்க முடியுமா?',
      ),
      a: _t(
        context,
        'Yes. Open Counselling Progress and tap the download icon to save a PDF report.',
        'ඔව්. Counselling Progress විවෘත කර PDF වාර්තාවක් සුරැකීමට බාගැනීම් අයිකනය තට්ටු කරන්න.',
        'ஆம். Counselling Progress திறந்து பதிவிறக்க சின்னத்தைத் தட்டி PDF அறிக்கையை சேமிக்கலாம்.',
      ),
    ),
    _FaqItem(
      q: _t(
        context,
        'How are streaks and badges calculated?',
        'අඛණ්ඩතා සහ බැජ් ගණනය කරන්නේ කෙසේද?',
        'தொடர்ச்சியும் பதக்கங்களும் எப்படி கணக்கிடப்படுகின்றன?',
      ),
      a: _t(
        context,
        'Badges unlock from video watch milestones and journal activity. Journal streak grows with consecutive-day entries.',
        'වීඩියෝ නරඹන ඉලක්ක සහ දිනපොත ක්‍රියාකාරකම් මඟින් බැජ් අගුලු ඇරේ. අඛණ්ඩ දින සටහන් සමඟ දිනපොත අඛණ්ඩතාව වැඩේ.',
        'காணொளி பார்வை இலக்குகள் மற்றும் ஜர்னல் செயல்பாடுகளால் பதக்கங்கள் திறக்கும். தொடர்ந்து நாட்களில் எழுதினால் ஜர்னல் தொடர்ச்சி அதிகரிக்கும்.',
      ),
    ),
  ];

  Widget _helperInfoTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0E365E).withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: _teal),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: _navy),
          const SizedBox(width: 8),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: _navy.withValues(alpha: 0.8),
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactCard(
    BuildContext context, {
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
            Icon(icon, color: color, size: 20),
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

  Widget _helplineTile(String number, String name, String tel) {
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
    );
  }
}
