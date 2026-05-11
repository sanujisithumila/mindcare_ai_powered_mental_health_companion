import 'package:cloud_firestore/cloud_firestore.dart';

class VideoModel {
  final String id;
  final String title;
  final String description;
  final String titleSi;
  final String titleTa;
  final String descriptionSi;
  final String descriptionTa;
  final String youtubeUrl;
  final String thumbnailUrl;
  final String category;
  final int durationSeconds;
  final DateTime createdAt;
  final bool isActive;

  /// Position within the category playlist (1-based). Controls unlock ordering.
  final int order;
  final int sessionNumber;
  final String videoTime;

  VideoModel({
    required this.id,
    required this.title,
    required this.description,
    this.titleSi = '',
    this.titleTa = '',
    this.descriptionSi = '',
    this.descriptionTa = '',
    required this.youtubeUrl,
    required this.thumbnailUrl,
    required this.category,
    required this.durationSeconds,
    required this.createdAt,
    this.isActive = true,
    this.order = 1,
    this.sessionNumber = 1,
    this.videoTime = '',
  });

  String get videoId {
    try {
      return extractVideoIdFromUrl(youtubeUrl) ?? '';
    } catch (_) {
      return '';
    }
  }

  String get resolvedThumbnailUrl {
    if (thumbnailUrl.isNotEmpty) return thumbnailUrl;
    final id = videoId;
    if (id.isEmpty) return '';
    return 'https://img.youtube.com/vi/$id/hqdefault.jpg';
  }

  String get formattedDuration {
    final total = durationSeconds;
    if (total <= 0) return '0:00';
    final hours = total ~/ 3600;
    final mins = (total % 3600) ~/ 60;
    final secs = total % 60;
    if (hours > 0) {
      return '${hours.toString()}:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '${mins.toString()}:${secs.toString().padLeft(2, '0')}';
  }

  String localizedTitle(String localeCode) {
    if (localeCode == 'si' && titleSi.trim().isNotEmpty) return titleSi.trim();
    if (localeCode == 'ta' && titleTa.trim().isNotEmpty) return titleTa.trim();
    if (localeCode == 'si') return _fallbackLocalizedTitle(title, true);
    if (localeCode == 'ta') return _fallbackLocalizedTitle(title, false);
    return title;
  }

  String localizedDescription(String localeCode) {
    if (localeCode == 'si' && descriptionSi.trim().isNotEmpty) {
      return descriptionSi.trim();
    }
    if (localeCode == 'ta' && descriptionTa.trim().isNotEmpty) {
      return descriptionTa.trim();
    }
    if (localeCode == 'si')
      return _fallbackLocalizedDescription(description, true);
    if (localeCode == 'ta')
      return _fallbackLocalizedDescription(description, false);
    return description;
  }

  String _fallbackLocalizedTitle(String source, bool isSinhala) {
    switch (source.trim()) {
      case 'Quick Calm Reset | Session 01':
        return isSinhala
            ? 'ඉක්මන් සන්සුන් කිරීම | සැසිය 01'
            : 'விரைவு அமைதி மீட்டமைப்பு | அமர்வு 01';
      case 'Instant Stress Release | Session 02':
        return isSinhala
            ? 'ක්ෂණික ආතති නිදහස | සැසිය 02'
            : 'உடனடி மனஅழுத்த நிவாரணம் | அமர்வு 02';
      case 'Guided Mindfulness Practice | Session 03':
        return isSinhala
            ? 'මාර්ගෝපදේශිත සිහිය පුහුණුව | සැසිය 03'
            : 'வழிகாட்டும் மனக்குவிப்பு பயிற்சி | அமர்வு 03';
      case 'Breathing Awareness Session | Session 04':
        return isSinhala
            ? 'ශ්වසන අවබෝධ සැසිය | සැසිය 04'
            : 'மூச்சறிவு அமர்வு | அமர்வு 04';
      case 'Breaking The Loop | Session 02':
        return isSinhala
            ? 'වලය බිඳ දමන්න | සැසිය 02'
            : 'சுழற்சியை முறியடிக்கவும் | அமர்வு 02';
      case 'Gentle Meditation for Calm':
        return isSinhala
            ? 'සැහැල්ලු සන්සුන් භාවනා'
            : 'அமைதிக்கான மென்மையான தியானம்';
      case 'CBT Basics for Tough Thoughts':
        return isSinhala
            ? 'අභියෝගාත්මක සිතුවිලි සඳහා CBT මූලික කරුණු'
            : 'கடினமான எண்ணங்களுக்கான CBT அடிப்படைகள்';
      case 'Box Breathing for Anxiety':
        return isSinhala
            ? 'ආතතිය සඳහා බොක්ස් හුස්ම ගැනීම'
            : 'பதட்டத்திற்கான பாக்ஸ் மூச்சுப்பயிற்சி';
      case 'Night Wind-Down Routine':
        return isSinhala ? 'රාත්‍රී නිශ්ශබ්ද වීමේ රටාව' : 'இரவு தளர்வு நடைமுறை';
      case 'Focus Reset in 5 Minutes':
        return isSinhala
            ? 'මිනිත්තු 5කින් අවධානය නැවත සකසන්න'
            : '5 நிமிடங்களில் கவனத்தை மீட்டமைக்கவும்';
      case 'Tiny Steps to Build Momentum':
        return isSinhala
            ? 'ඉදිරියට යාම සඳහා කුඩා පියවර'
            : 'வேகத்தை உருவாக்க சிறிய படிகள்';
      case 'Stress Reset During Busy Days':
        return isSinhala
            ? 'කාර්යබහුල දවස්වල ආතතිය නැවත සකසන්න'
            : 'பரபரப்பான நாட்களில் மனஅழுத்தத்தை குறைக்கவும்';
      case 'Daily Emotional Wellness Habits':
        return isSinhala
            ? 'දෛනික චිත්ත සෞඛ්‍ය පුරුදු'
            : 'தினசரி உணர்ச்சி நல பழக்கங்கள்';
      case 'Soothing Music for Breathing':
        return isSinhala
            ? 'හුස්ම ගැනීමට සනසුනු සංගීතය'
            : 'மூச்சுப்பயிற்சிக்கான அமைதியான இசை';
      default:
        return source;
    }
  }

  String _fallbackLocalizedDescription(String source, bool isSinhala) {
    switch (source.trim()) {
      case 'Stop the overwhelm before it spirals. This Quick Calm Reset is your emergency pause button to regain focus and feel grounded in just a few minutes.':
        return isSinhala
            ? 'අධික පීඩනය වර්ධනය වීමට පෙර නවත්වන්න. මෙම ඉක්මන් සන්සුන් කිරීම මිනිත්තු කිහිපයකින් අවධානය සහ ස්ථාවරභාවය නැවත ලබාදෙන හදිසි විරාමයකි.'
            : 'அளவுக்கு மீறிய அழுத்தம் அதிகரிக்கும் முன் அதை நிறுத்துங்கள். இந்த விரைவு அமைதி மீட்டமைப்பு சில நிமிடங்களில் கவனத்தையும் நிலைத்தன்மையையும் மீட்டெடுக்க உதவும் அவசர இடைவேளை.';
      case 'Now that you have reset, it is time to shed the weight. This session is about releasing tension from your body and mind so you can move forward lighter and stronger.':
        return isSinhala
            ? 'ඔබ නැවත සකසාගෙන ඇති බැවින්, දැන් බර ඉවත් කිරීමට වේලාවයි. මෙම සැසිය ශරීරයේ සහ මනසෙහි තදබදය අඩු කර සැහැල්ලුවෙන් ඉදිරියට යාමට උපකාරී වේ.'
            : 'இப்போது நீங்கள் மீட்டமைத்துள்ளீர்கள், மனச்சுமையை விடும் நேரம் இது. இந்த அமர்வு உடலும் மனமும் உள்ள பதற்றத்தை குறைத்து இலகுவாக முன்னேற உதவும்.';
      case 'Shift from just feeling calm to staying sharp. Present-Moment Awareness is about cutting through distractions and stopping overwhelm before it starts. As a student, your focus is your greatest tool. Practice staying locked into the here and now so you can move with intention instead of just reacting to the chaos around you.':
        return isSinhala
            ? 'සන්සුන් බවක් දැනීමෙන් ඔබ්බට ගොස් තියුණු අවධානය රැඳවන්න. වර්තමාන මොහොතේ අවබෝධය යනු අවධානය බිඳින දේ කපා ඉවත් කර අධික පීඩනය ආරම්භ වීමට පෙර නවත්වීමයි. ශිෂ්‍යයෙකු ලෙස, ඔබගේ අවධානය ඔබේ ශක්තිමත්ම මෙවලමයි.'
            : 'அமைதியாக உணர்வதைத் தாண்டி கூர்மையான கவனத்தை நிலைநிறுத்துங்கள். நிகழ்கால விழிப்புணர்வு என்பது கவனச்சிதறல்களை நீக்கி மனஅழுத்தம் ஆரம்பிக்கும் முன் கட்டுப்படுத்துவதாகும். மாணவராக, உங்கள் கவனமே உங்கள் மிகப்பெரிய கருவி.';
      case 'Bring it all together with Breath and Mastery. Use your breath as a reset signal and build the confidence to stay in control, even when life gets loud.':
        return isSinhala
            ? 'හුස්ම සහ පාලන හැකියාව සමඟ සියල්ල එකට ගන්න. ජීවිතය කාර්යබහුල වූවත්, ඔබ හුස්ම නැවත සකස් කිරීමේ සංඥාවක් ලෙස භාවිතා කර පාලනය රඳවා ගැනීමේ විශ්වාසය ගොඩනගන්න.'
            : 'மூச்சும் கட்டுப்பாடும் ஒன்றாக சேர்த்து பயிற்சி செய்யுங்கள். வாழ்க்கை சத்தமாக இருந்தாலும், மூச்சை மீட்டமைப்பு சைகையாக பயன்படுத்தி கட்டுப்பாட்டில் இருக்கத் தேவையான நம்பிக்கையை உருவாக்குங்கள்.';
      case 'Break the cycle of anxious thoughts and take back your nervous system. By using conscious connected breathing, we are unwinding physical tension and stopping the mental loop that keeps you feeling trapped. This is about shifting your perspective and regaining total control of your body. You are much stronger than your anxiety and your breath is the proof. Stand your ground and breathe through the pressure.':
        return isSinhala
            ? 'කනස්සල්ලේ සිතුවිලි වල චක්‍රය බිඳ දමා ඔබේ ස්නායු පද්ධතිය නැවත පාලනය කරගන්න. සජාග සම්බන්ධිත හුස්ම ගැනීමෙන් ශාරීරික තදබදය ලිහී යන අතර, ඔබව සිරකර තබන මානසික වටය නතර කරයි.'
            : 'பதட்டமான சிந்தனைகளின் சுழற்சியை முறித்து உங்கள் நரம்பு அமைப்பை மீண்டும் கட்டுப்பாட்டில் கொள்ளுங்கள். விழிப்புணர்வான இணைந்த மூச்சுப்பயிற்சியால் உடல் பதற்றத்தை தளர்த்தி, சிக்கித் தவிப்பை உருவாக்கும் மனச்சுழற்சியை நிறுத்தலாம்.';
      case 'A short calming meditation for emotional reset.':
        return isSinhala
            ? 'මානසික නැවුම්කම සඳහා කෙටි සන්සුන් භාවනා සැසියක්.'
            : 'உணர்ச்சி மீட்டமைப்புக்கான குறுகிய அமைதியான தியானம்.';
      case 'Learn a simple CBT reframing structure.':
        return isSinhala
            ? 'සරල CBT නැවත රාමු කිරීමේ ආකෘතියක් ඉගෙන ගන්න.'
            : 'எளிய CBT மறுசெயலாக்க அமைப்பை கற்றுக்கொள்ளுங்கள்.';
      case 'Guided box breathing to reduce panic intensity.':
        return isSinhala
            ? 'භීතිය සහ පැනික් හැඟීම අඩු කිරීමට මඟ පෙන්වූ බොක්ස් හුස්ම ගැනීම.'
            : 'பயம் மற்றும் பதட்டத்தை குறைக்க வழிகாட்டும் பாக்ஸ் மூச்சுப்பயிற்சி.';
      case 'Simple sleep hygiene and night reset steps.':
        return isSinhala
            ? 'සරල නින්ද පුරුදු සහ රාත්‍රී නැවත සකස් කිරීමේ පියවර.'
            : 'எளிய தூக்க பழக்கங்கள் மற்றும் இரவு மீட்டமைப்பு படிகள்.';
      case 'Short routine to reduce distraction and regain focus.':
        return isSinhala
            ? 'අවධානය බිඳවැටීම අඩු කර නැවත අවධානය ලබා ගැනීමට කෙටි රටාවක්.'
            : 'கவனச்சிதறலை குறைத்து மீண்டும் கவனம் பெறும் சிறிய நடைமுறை.';
      case 'Motivation grows after action. Start with tiny steps.':
        return isSinhala
            ? 'ක්‍රියාවෙන් පසු උනන්දුව වැඩේ. කුඩා පියවරකින් ආරම්භ කරන්න.'
            : 'செயலுக்குப் பிறகு ஊக்கம் வளர்கிறது. சிறிய படிகளுடன் தொடங்குங்கள்.';
      case 'Quick stress reset for work and study pressure.':
        return isSinhala
            ? 'වැඩ සහ අධ්‍යයන පීඩනය සඳහා ඉක්මන් ආතති නැවත සකසීමක්.'
            : 'வேலை மற்றும் படிப்பு அழுத்தத்திற்கான விரைவு மனஅழுத்த மீட்டமைப்பு.';
      case 'Build a gentle wellness routine you can sustain.':
        return isSinhala
            ? 'දිගටම කරගෙන යා හැකි සුවතාව රටාවක් ගොඩනගන්න.'
            : 'நீடித்து பின்பற்றக்கூடிய மென்மையான நலவாழ்வு பழக்கத்தை உருவாக்குங்கள்.';
      case 'Use calming sound with paced breathing.':
        return isSinhala
            ? 'රිද්මවත් හුස්ම ගැනීම සමඟ සනසුනු ශබ්ද භාවිත කරන්න.'
            : 'தாளமிட்ட மூச்சுடன் அமைதியான ஒலியைப் பயன்படுத்துங்கள்.';
      default:
        return source;
    }
  }

  static String? extractVideoIdFromUrl(String url) {
    if (url.isEmpty) return null;

    if (RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(url)) {
      return url;
    }

    final regExps = [
      RegExp(r'youtube\.com/watch\?v=([a-zA-Z0-9_-]{11})'),
      RegExp(r'youtu\.be/([a-zA-Z0-9_-]{11})'),
      RegExp(r'youtube\.com/shorts/([a-zA-Z0-9_-]{11})'),
      RegExp(r'youtube\.com/embed/([a-zA-Z0-9_-]{11})'),
      RegExp(r'youtube\.com/v/([a-zA-Z0-9_-]{11})'),
      RegExp(r'[?&]v=([a-zA-Z0-9_-]{11})'), // Generic query parameter
    ];

    for (final regExp in regExps) {
      final match = regExp.firstMatch(url);
      if (match != null && match.groupCount >= 1) {
        final videoId = match.group(1);
        if (videoId != null && videoId.length == 11) {
          return videoId;
        }
      }
    }

    return null;
  }

  VideoModel copyWith({
    String? thumbnailUrl,
    int? durationSeconds,
    DateTime? createdAt,
    int? sessionNumber,
    String? videoTime,
  }) {
    return VideoModel(
      id: id,
      title: title,
      description: description,
      titleSi: titleSi,
      titleTa: titleTa,
      descriptionSi: descriptionSi,
      descriptionTa: descriptionTa,
      youtubeUrl: youtubeUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      category: category,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive,
      order: order,
      sessionNumber: sessionNumber ?? this.sessionNumber,
      videoTime: videoTime ?? this.videoTime,
    );
  }

  factory VideoModel.fromMap(Map<String, dynamic> map) {
    final rawOrder = map['order'];
    final rawSession = map['sessionNumber'];
    final order = rawOrder is num
        ? rawOrder.toInt()
        : int.tryParse(rawOrder?.toString() ?? '') ?? 0;
    final sessionNumber = rawSession is num
        ? rawSession.toInt()
        : int.tryParse(rawSession?.toString() ?? '') ?? 0;

    final rawId =
        (map['id'] as String?)?.trim() ??
        (map['docId'] as String?)?.trim() ??
        (map['_docId'] as String?)?.trim() ??
        '';

    final url = ((map['youtubeUrl'] as String?) ??
        (map['youtube_url'] as String?) ??
        (map['youtubeURL'] as String?) ??
        (map['videoUrl'] as String?) ??
        (map['video_url'] as String?) ??
        (map['videoLink'] as String?) ??
        (map['video_link'] as String?) ??
        (map['url'] as String?) ??
        (map['link'] as String?) ??
        '')
      .trim();
    final explicitVideoId = ((map['videoId'] as String?) ??
        (map['video_id'] as String?) ??
        (map['youtubeId'] as String?) ??
        '')
      .trim();
    final inferredId = explicitVideoId.isNotEmpty
      ? explicitVideoId
      : (extractVideoIdFromUrl(url) ?? '');

    return VideoModel(
      id: rawId.isNotEmpty ? rawId : inferredId,
      title: map['title'] ?? 'Untitled',
      description: map['description'] ?? '',
      titleSi:
          (map['titleSi'] as String?) ??
          (map['title_si'] as String?) ??
          (map['titleSI'] as String?) ??
          '',
      titleTa:
          (map['titleTa'] as String?) ??
          (map['title_ta'] as String?) ??
          (map['titleTA'] as String?) ??
          '',
      descriptionSi:
          (map['descriptionSi'] as String?) ??
          (map['description_si'] as String?) ??
          (map['descriptionSI'] as String?) ??
          '',
      descriptionTa:
          (map['descriptionTa'] as String?) ??
          (map['description_ta'] as String?) ??
          (map['descriptionTA'] as String?) ??
          '',
      youtubeUrl: url,
        thumbnailUrl:
          (map['thumbnailUrl'] as String?) ??
          (map['thumbnail_url'] as String?) ??
          (map['thumbnail'] as String?) ??
          '',
      category: map['category'] ?? 'General',
      durationSeconds: map['durationSeconds'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: map['isActive'] ?? true,
      order: order > 0 ? order : (sessionNumber > 0 ? sessionNumber : 1),
      sessionNumber: sessionNumber > 0
          ? sessionNumber
          : (order > 0 ? order : 1),
      videoTime: (map['videoTime'] as String?)?.trim() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'titleSi': titleSi,
      'titleTa': titleTa,
      'descriptionSi': descriptionSi,
      'descriptionTa': descriptionTa,
      'youtubeUrl': youtubeUrl,
      'thumbnailUrl': thumbnailUrl,
      'category': category,
      'durationSeconds': durationSeconds,
      'createdAt': Timestamp.fromDate(createdAt),
      'isActive': isActive,
      'order': order,
      'sessionNumber': sessionNumber,
      'videoTime': videoTime,
    };
  }
}
