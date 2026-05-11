import 'package:flutter/widgets.dart';

String localizePersonName(BuildContext context, String name) {
  final trimmed = name.trim();
  final lang = Localizations.localeOf(context).languageCode;

  if (lang == 'si') {
    switch (trimmed) {
      case 'Sanuji Walgampaya':
        return 'සනුජි වල්ගම්පාය';
      case 'Dr. Aruni Jayawardena':
      case 'Dr. Arunji Jayawardena':
        return 'වෛද්‍ය අරුණි ජයවර්ධන';
      case 'Dr. Maria Razak':
      case 'Dr. Maria Rasheed':
        return 'වෛද්‍ය මරියා රසාක්';
      case 'Dr. Nithya Ramanayake':
      case 'Dr. Nitya Ramanayake':
        return 'වෛද්‍ය නිත්‍යා රමනායක';
      case 'Kavin the Pereira':
      case 'Kavin Pereira':
        return 'කවින් පෙරේරා';
      case 'Emily Fernando':
      case 'Dr. Emily Fernando':
        return 'එමිලි ප්‍රනාන්දු';
      case 'Dr. Kavindya Perera':
      case 'Kavindya Perera':
        return 'වෛද්‍ය කවින්ද්‍යා පෙරේරා';
      case 'Dr. Kavinda Perera':
      case 'Kavinda Perera':
        return 'වෛද්‍ය කවින්ද පෙරේරා';
      case 'Dr. Arunicharan':
        return 'වෛද්‍ය අරුණිචරන්';
      case 'Dr. Anuja':
        return 'වෛද්‍ය අනූජා';
      case 'Dr. Sarah Mitchell':
        return 'වෛද්‍ය සාරා මිචෙල්';
      case 'Dr. Emily Brown':
        return 'වෛද්‍ය එමිලි බ්‍රවුන්';
      case 'Dr. Michael Lee':
        return 'වෛද්‍ය මයිකල් ලී';
    }
  }

  if (lang == 'ta') {
    switch (trimmed) {
      case 'Sanuji Walgampaya':
        return 'சனுஜி வல்கம்பாய';
      case 'Dr. Aruni Jayawardena':
      case 'Dr. Arunji Jayawardena':
        return 'டாக்டர் அருணி ஜயவர்தன';
      case 'Dr. Maria Razak':
      case 'Dr. Maria Rasheed':
        return 'டாக்டர் மரியா ரஸாக்';
      case 'Dr. Nithya Ramanayake':
      case 'Dr. Nitya Ramanayake':
        return 'டாக்டர் நித்யா ரமநாயக்கே';
      case 'Kavin the Pereira':
      case 'Kavin Pereira':
        return 'கவின் பெரேரா';
      case 'Emily Fernando':
      case 'Dr. Emily Fernando':
        return 'எமிலி பெர்னாண்டோ';
      case 'Dr. Kavindya Perera':
      case 'Kavindya Perera':
        return 'டாக்டர் கவிந்த்யா பெரேரா';
      case 'Dr. Kavinda Perera':
      case 'Kavinda Perera':
        return 'டாக்டர் கவிந்த பெரேரா';
      case 'Dr. Arunicharan':
        return 'டாக்டர் அருணிச்சரண்';
      case 'Dr. Anuja':
        return 'டாக்டர் அனுஜா';
      case 'Dr. Sarah Mitchell':
        return 'டாக்டர் சாரா மிட்செல்';
      case 'Dr. Emily Brown':
        return 'டாக்டர் எமிலி பிரவுன்';
      case 'Dr. Michael Lee':
        return 'டாக்டர் மைக்கேல் லீ';
    }
  }

  return trimmed;
}

String localizeCounselorSpecialization(BuildContext context, String spec) {
  final trimmed = spec.trim();
  final lang = Localizations.localeOf(context).languageCode;

  if (lang == 'si') {
    switch (trimmed) {
      case 'Career & Life Coaching':
        return 'වෘත්තීය සහ ජීවිත මාර්ගෝපදේශනය';
      case 'Mindfulness & Well-being':
        return 'සිහිය සහ සුවතාව';
      case 'Child & Adolescent':
        return 'ළමා සහ යෞවන';
      case 'Anxiety':
        return 'කාංසාව';
      case 'Depression':
        return 'අවපීඩනය';
      case 'Stress Management':
        return 'මානසික ආතතිය කළමනාකරණය';
      case 'Trauma':
        return 'මානසික ආබාධ';
      case 'Addiction & Recovery':
        return 'ඇබ්බැහිවීම් සහ සුවපත්වීම';
    }
  }

  if (lang == 'ta') {
    switch (trimmed) {
      case 'Career & Life Coaching':
        return 'தொழில் மற்றும் வாழ்க்கை வழிகாட்டல்';
      case 'Mindfulness & Well-being':
        return 'கவனயோகம் மற்றும் நலவாழ்வு';
      case 'Child & Adolescent':
        return 'குழந்தை மற்றும் இளம்வயது';
      case 'Anxiety':
        return 'பதட்டம்';
      case 'Depression':
        return 'மனச்சோர்வு';
      case 'Stress Management':
        return 'மனஅழுத்த மேலாண்மை';
      case 'Trauma':
        return 'மன உளைச்சல்';
      case 'Addiction & Recovery':
        return 'அடிமைத்தனம் மற்றும் மீட்பு';
    }
  }

  return trimmed;
}

String localizeKnownNamesInText(BuildContext context, String text) {
  var out = text;
  const knownNames = <String>[
    'Sanuji Walgampaya',
    'Dr. Aruni Jayawardena',
    'Dr. Arunji Jayawardena',
    'Dr. Maria Razak',
    'Dr. Maria Rasheed',
    'Dr. Nithya Ramanayake',
    'Dr. Nitya Ramanayake',
    'Kavin the Pereira',
    'Kavin Pereira',
    'Emily Fernando',
    'Dr. Emily Fernando',
    'Dr. Kavindya Perera',
    'Kavindya Perera',
    'Dr. Kavinda Perera',
    'Kavinda Perera',
    'Dr. Arunicharan',
    'Dr. Anuja',
    'Dr. Sarah Mitchell',
    'Dr. Emily Brown',
    'Dr. Michael Lee',
  ];

  for (final name in knownNames) {
    if (out.contains(name)) {
      out = out.replaceAll(name, localizePersonName(context, name));
    }
  }
  return out;
}
