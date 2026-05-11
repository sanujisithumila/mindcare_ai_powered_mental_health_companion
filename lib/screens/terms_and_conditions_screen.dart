import 'package:flutter/material.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({super.key});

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
          '1. Acceptance of Terms',
          '1. නියම පිළිගැනීම',
          '1. விதிமுறைகள் ஏற்றுக்கொள்வது',
        ),
        _t(
          context,
          'By using MindCare, you agree to these terms. If you do not agree, please stop using the app.',
          'MindCare භාවිතයෙන් ඔබ මෙම නියමවලට එකඟ වේ. එකඟ නොවන්නේ නම් යෙදුම භාවිතා කිරීම නවත්වන්න.',
          'MindCare-ஐ பயன்படுத்துவதன் மூலம் இந்த விதிமுறைகளை ஏற்கிறீர்கள். ஏற்கவில்லை என்றால் பயன்பாட்டை நிறுத்தவும்.',
        ),
      ),
      (
        _t(context, '2. Service Scope', '2. සේවා පරාසය', '2. சேவை வரம்பு'),
        _t(
          context,
          'MindCare offers AI support, mood tracking, counselling booking, and wellness tools. It supports care and does not replace licensed professionals.',
          'MindCare මඟින් AI සහාය, මනෝභාව අනුවර්තනය, උපදේශන වෙන්කිරීම් සහ සුවතා මෙවලම් සපයයි. එය වෘත්තීය ප්‍රතිකාරයට විකල්පයක් නොවේ.',
          'MindCare AI ஆதரவு, மனநிலை கண்காணிப்பு, ஆலோசனை முன்பதிவு மற்றும் நலன் கருவிகளை வழங்குகிறது. இது தொழில்முறை சிகிச்சைக்கு மாற்றாகாது.',
        ),
      ),
      (
        _t(
          context,
          '3. Medical Disclaimer',
          '3. වෛද්‍ය වගකීම් විය හැකි සීමාව',
          '3. மருத்துவ மறுப்பு',
        ),
        _t(
          context,
          'MindCare is not emergency medical care. In crisis, contact local emergency services or a trusted crisis helpline immediately.',
          'MindCare හදිසි වෛද්‍ය සේවාවක් නොවේ. හදිසි අවස්ථාවකදී ඔබගේ ප්‍රදේශීය හදිසි සේවා හෝ උපකාර අංකයක් වහාම අමතන්න.',
          'MindCare அவசர மருத்துவ சேவை அல்ல. அவசரநிலையில் உள்ளூர் அவசர சேவை அல்லது நம்பகமான உதவி எண்ணை உடனே தொடர்பு கொள்ளவும்.',
        ),
      ),
      (
        _t(
          context,
          '4. Accounts and Security',
          '4. ගිණුම් සහ ආරක්ෂාව',
          '4. கணக்கு மற்றும் பாதுகாப்பு',
        ),
        _t(
          context,
          'You are responsible for account credentials and activity in your account. Keep your login details private.',
          'ඔබගේ ගිණුම් තොරතුරු සහ ගිණුමේ ක්‍රියාකාරකම් සඳහා ඔබ වගකිව යුතුය. පිවිසුම් තොරතුරු රහසිගතව තබා ගන්න.',
          'உங்கள் கணக்கு நுழைவு விவரங்கள் மற்றும் கணக்கில் நடக்கும் செயல்களுக்கு நீங்கள் பொறுப்பானவர். உங்கள் உள்நுழைவு தகவலை பாதுகாக்கவும்.',
        ),
      ),
      (
        _t(
          context,
          '5. Acceptable Use',
          '5. භාවිතා කිරීමේ නීති',
          '5. ஏற்றுக்கொள்ளத்தக்க பயன்பாடு',
        ),
        _t(
          context,
          'Do not misuse the app, attempt unauthorized access, or use the service for harmful or illegal activity.',
          'යෙදුම අපයෝජනය නොකරන්න, අවසර නොමැති පිවිසුම් උත්සාහ නොකරන්න, හානිකර හෝ නීතිවිරෝධී කටයුතු සඳහා භාවිතා නොකරන්න.',
          'பயன்பாட்டை தவறாக பயன்படுத்தாதீர்கள், அனுமதியற்ற அணுகலை முயற்சிக்காதீர்கள், தீங்கு விளைவிக்கும் அல்லது சட்டவிரோத செயல்களுக்கு பயன்படுத்தாதீர்கள்.',
        ),
      ),
      (
        _t(
          context,
          '6. Termination',
          '6. සේවය නවතා දැමීම',
          '6. சேவை நிறுத்தம்',
        ),
        _t(
          context,
          'We may suspend accounts that violate these terms. You can also stop using the service at any time.',
          'මෙම නියම උල්ලංඝනය කරන ගිණුම් අපි අත්හිටුවිය හැක. ඔබට ඕනෑම වේලාවක සේවාව නතර කළ හැක.',
          'இந்த விதிமுறைகளை மீறும் கணக்குகளை நாங்கள் நிறுத்தலாம். நீங்கள் எப்போது வேண்டுமானாலும் சேவையை நிறுத்தலாம்.',
        ),
      ),
      (
        _t(
          context,
          '7. Changes to Terms',
          '7. නියම වෙනස්කම්',
          '7. விதிமுறை மாற்றங்கள்',
        ),
        _t(
          context,
          'We may update these terms from time to time. Continued use means you accept updated terms.',
          'අපි කාලයෙන් කාලයට මෙම නියම යාවත්කාලීන කළ හැක. දිගටම භාවිතා කිරීමෙන් යාවත්කාලීන නියම පිළිගනී.',
          'இந்த விதிமுறைகள் காலந்தோறும் புதுப்பிக்கப்படலாம். தொடர்ந்த பயன்பாடு புதுப்பிக்கப்பட்ட விதிகளை ஏற்றதாகும்.',
        ),
      ),
      (
        _t(context, '8. Contact', '8. සම්බන්ධ වන්න', '8. தொடர்புக்கு'),
        _t(
          context,
          'For terms-related questions, contact support@mindcare.ai',
          'නියම පිළිබඳ ප්‍රශ්න සඳහා support@mindcare.ai වෙත සම්බන්ධ වන්න',
          'விதிமுறைகள் தொடர்பான கேள்விகளுக்கு support@mindcare.ai ஐ தொடர்பு கொள்ளவும்',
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
            'Terms & Conditions',
            'නියම සහ කොන්දේසි',
            'விதிமுறைகள் மற்றும் நிபந்தனைகள்',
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
                'Please read these terms carefully before using MindCare.',
                'MindCare භාවිතයට පෙර මෙම නියම සැලකිල්ලෙන් කියවන්න.',
                'MindCare பயன்படுத்தும் முன் இந்த விதிமுறைகளை கவனமாக படிக்கவும்.',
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
