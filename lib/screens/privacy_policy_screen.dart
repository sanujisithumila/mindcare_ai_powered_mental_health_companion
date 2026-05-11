import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  String _t(BuildContext context, String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }

  @override
  Widget build(BuildContext context) {
    final sections = [
      (
        _t(
          context,
          '1. Information We Collect',
          '1. අපි එකතු කරන තොරතුරු',
          '1. நாங்கள் சேகரிக்கும் தகவல்',
        ),
        _t(
          context,
          'We collect profile data, app usage, mood and session data needed to provide MindCare features.',
          'MindCare විශේෂාංග ලබාදීමට අවශ්‍ය ප්‍රොෆයිල්, යෙදුම් භාවිතය, මනෝභාව සහ සැසි දත්ත එකතු කරමු.',
          'MindCare அம்சங்களை வழங்க தேவையான சுயவிவரம், பயன்பாடு, மனநிலை மற்றும் அமர்வு தரவை சேகரிக்கிறோம்.',
        ),
      ),
      (
        _t(
          context,
          '2. How We Use Data',
          '2. දත්ත භාවිතා කරන ආකාරය',
          '2. தரவு எப்படி பயன்படுத்தப்படுகிறது',
        ),
        _t(
          context,
          'Your data is used to personalize support, improve experience, and maintain security and reliability.',
          'ඔබගේ දත්ත සහාය පුද්ගලීකරණය කිරීමට, අත්දැකීම වැඩිදියුණු කිරීමට සහ ආරක්ෂාව පවත්වා ගැනීමට භාවිතා කරයි.',
          'உங்கள் தரவு ஆதரவை தனிப்பயனாக்க, அனுபவத்தை மேம்படுத்த மற்றும் பாதுகாப்பை பேண பயன்படுத்தப்படுகிறது.',
        ),
      ),
      (
        _t(context, '3. Data Sharing', '3. දත්ත බෙදාගැනීම', '3. தரவு பகிர்வு'),
        _t(
          context,
          'We do not sell your personal data. Data is shared only with your consent or when required by law.',
          'ඔබගේ පුද්ගලික දත්ත අපි විකුණන්නේ නැත. ඔබගේ අවසරයෙන් හෝ නීතියෙන් අවශ්‍ය වුවහොත් පමණක් බෙදාගනී.',
          'உங்கள் தனிப்பட்ட தரவை நாங்கள் விற்கவில்லை. உங்கள் சம்மதம் அல்லது சட்டத் தேவைக்கே பகிரப்படும்.',
        ),
      ),
      (
        _t(
          context,
          '4. Data Security',
          '4. දත්ත ආරක්ෂාව',
          '4. தரவு பாதுகாப்பு',
        ),
        _t(
          context,
          'MindCare uses secure infrastructure, access controls, and encryption where applicable.',
          'MindCare ආරක්ෂිත යටිතල පහසුකම්, ප්‍රවේශ පාලන සහ අවශ්‍ය ස්ථානවල සංකේතනය භාවිතා කරයි.',
          'MindCare பாதுகாப்பான கட்டமைப்பு, அணுகல் கட்டுப்பாடு மற்றும் தேவையான இடங்களில் குறியாக்கத்தை பயன்படுத்துகிறது.',
        ),
      ),
      (
        _t(
          context,
          '5. Data Retention',
          '5. දත්ත රඳවා තබා ගැනීම',
          '5. தரவு சேமிப்பு காலம்',
        ),
        _t(
          context,
          'We retain data while your account is active or as required for legal obligations.',
          'ඔබගේ ගිණුම සක්‍රීයව ඇති තාක් හෝ නීතිමය අවශ්‍යතා සඳහා දත්ත රඳවා තබා ගනී.',
          'உங்கள் கணக்கு செயலில் இருக்கும் காலம் அல்லது சட்டத் தேவைக்கு ஏற்ப தரவை வைத்திருப்போம்.',
        ),
      ),
      (
        _t(context, '6. Your Rights', '6. ඔබගේ හිමිකම්', '6. உங்கள் உரிமைகள்'),
        _t(
          context,
          'You can request access, correction, export, or deletion of your data via app settings.',
          'යෙදුම් සැකසුම් හරහා ඔබට දත්ත ප්‍රවේශය, සංශෝධනය, අපනයනය, හෝ මකාදැමීම ඉල්ලා සිටිය හැක.',
          'பயன்பாட்டு அமைப்புகள் வழியாக உங்கள் தரவை அணுக, திருத்த, ஏற்றுமதி செய்ய அல்லது நீக்க கோரலாம்.',
        ),
      ),
      (
        _t(
          context,
          '7. Policy Updates',
          '7. ප්‍රතිපත්ති යාවත්කාලීන',
          '7. கொள்கை புதுப்பிப்பு',
        ),
        _t(
          context,
          'This policy may be updated periodically. Continued use means acceptance of updates.',
          'මෙම ප්‍රතිපත්තිය කාලයෙන් කාලයට යාවත්කාලීන විය හැක. දිගටම භාවිතා කිරීමෙන් වෙනස්කම් පිළිගනී.',
          'இந்த கொள்கை காலந்தோறும் புதுப்பிக்கப்படலாம். தொடர்ந்த பயன்பாடு புதுப்பிப்பை ஏற்றதாகும்.',
        ),
      ),
      (
        _t(context, '8. Contact', '8. සම්බන්ධතා', '8. தொடர்புக்கு'),
        _t(
          context,
          'For privacy concerns, contact support@mindcare.ai',
          'පෞද්ගලිකත්ව ගැටළු සඳහා support@mindcare.ai වෙත සම්බන්ධ වන්න',
          'தனியுரிமை தொடர்பான கேள்விகளுக்கு support@mindcare.ai ஐ தொடர்பு கொள்ளவும்',
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0E365E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _t(
            context,
            'Privacy Policy',
            'පෞද්ගලිකතා ප්‍රතිපත්තිය',
            'தனியுரிமைக் கொள்கை',
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF0E365E),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0E365E), Color(0xFF00BFA5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              _t(
                context,
                'Your privacy and data security are our priorities.',
                'ඔබගේ පෞද්ගලිකත්වය සහ දත්ත ආරක්ෂාව අපගේ ප්‍රමුඛතාවයයි.',
                'உங்கள் தனியுரிமை மற்றும் தரவு பாதுகாப்பு எங்களின் முன்னுரிமை.',
              ),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 22),
          ...sections.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _section(s.$1, s.$2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, String content) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0E365E),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade800,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
