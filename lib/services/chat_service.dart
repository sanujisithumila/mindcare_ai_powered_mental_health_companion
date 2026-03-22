import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/emotion_analysis_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/notification_service.dart';

class ChatMessage {
  final String role;
  final String text;
  final DateTime timestamp;
  final String? messageId;
  final EmotionProfile? userEmotion;
  final int? classifiedStressLevel;

  const ChatMessage({
    required this.role,
    required this.text,
    required this.timestamp,
    this.messageId,
    this.userEmotion,
    this.classifiedStressLevel,
  });

  bool get isUser => role == 'user';

  Map<String, dynamic> toMap() => {
    'role': role,
    'text': text,
    'timestamp': timestamp.millisecondsSinceEpoch,
    'messageId': messageId,
    'userEmotion': userEmotion?.toMap(),
    'classifiedStressLevel': classifiedStressLevel,
  };

  factory ChatMessage.fromMap(Map<String, dynamic> m) {
    return ChatMessage(
      role: m['role'] ?? 'user',
      text: m['text'] ?? '',
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        (m['timestamp'] ?? 0) as int,
      ),
      messageId: m['messageId'] as String?,
      userEmotion: m['userEmotion'] != null
          ? EmotionProfile.fromMap(
              Map<String, dynamic>.from(m['userEmotion'] as Map),
            )
          : null,
      classifiedStressLevel: m['classifiedStressLevel'] != null
          ? (m['classifiedStressLevel'] as num).toInt()
          : null,
    );
  }
}

class ChatSessionSummary {
  final String sessionId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String preview;
  final int messageCount;
  final String dominantEmotion;

  const ChatSessionSummary({
    required this.sessionId,
    required this.createdAt,
    required this.updatedAt,
    required this.preview,
    required this.messageCount,
    required this.dominantEmotion,
  });
}

enum ToneMode { friendly, counselor, motivational }

class ChatResult {
  final String reply;
  final EmotionProfile userEmotion;
  final int stressLevel;
  final List<String> suggestions;
  final List<Map<String, dynamic>> recommendedCounselors;
  final List<Map<String, dynamic>> recommendedResources;
  final bool isTier1Crisis;
  final bool isTier2Crisis;
  final bool showScopeDisclaimer;
  final bool showConsentReminder;
  final String? responseId;

  const ChatResult({
    required this.reply,
    required this.userEmotion,
    required this.stressLevel,
    this.suggestions = const [],
    this.recommendedCounselors = const [],
    this.recommendedResources = const [],
    this.isTier1Crisis = false,
    this.isTier2Crisis = false,
    this.showScopeDisclaimer = false,
    this.showConsentReminder = false,
    this.responseId,
  });
}

class _CrisisAssessment {
  final bool tier1;
  final bool tier2;

  const _CrisisAssessment({required this.tier1, required this.tier2});
}

class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;
  ChatService._internal();

  static String get _apiKey => dotenv.env['GEMINI_API_KEY'] ?? 'MISSING_KEY';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  GenerativeModel? _model;
  ChatSession? _session;
  String _activeModelName = 'gemini-2.5-flash';
  static const String _fallbackModelName = 'gemini-2.5-flash';

  final List<ChatMessage> _history = [];
  List<ChatMessage> get history => List.unmodifiable(_history);

  String? _currentSessionId;
  String? get currentSessionId => _currentSessionId;

  DateTime? _sessionStartAt;
  String _sessionMemory = '';
  bool _sessionCrisisDetected = false;
  bool _scopeDisclaimerShown = false;
  bool _showConsentReminder = false;
  int _userTurnCount = 0;

  ToneMode _toneMode = ToneMode.friendly;
  ToneMode get toneMode => _toneMode;

  Map<String, dynamic> _userContextSummary = {};
  Map<String, dynamic> get userContextSummary => _userContextSummary;

  String get _uid => _auth.currentUser?.uid ?? 'anonymous';

  CollectionReference<Map<String, dynamic>> get _sessionsRef =>
      _firestore.collection('users').doc(_uid).collection('chat_sessions');

  static const List<String> _tier1Keywords = [
    'want to die',
    'wanna die',
    'kill myself',
    'end my life',
    'not worth living',
    'better off dead',
    'suicide',
    'suicidal',
    'hurt myself',
    'self harm',
    'cutting',
    'burning myself',
    'can\'t go on',
    'harm others',
  ];

  static const List<String> _tier2Keywords = [
    'nothing will ever get better',
    'no hope',
    'completely alone forever',
    'no one cares',
    'i cant breathe',
    'i\'m falling apart',
    'i am falling apart',
  ];

  static const List<String> _tier2EscalationPhrases = [
    'need urgent help',
    'not safe mentally',
    'breaking down',
    'spiraling',
  ];

  static const Map<String, List<String>> _snippetKeywords = {
    'anxiety': ['anxious', 'anxiety', 'panic', 'panic attack'],
    'stress': ['stress', 'stressed', 'overwhelmed'],
    'loneliness': ['lonely', 'alone', 'isolated', 'disconnected'],
    'sleep': ['sleep', 'insomnia', 'cant sleep', 'can\'t sleep'],
    'grief': ['grief', 'loss', 'lost', 'passed away', 'mourning'],
  };

  Map<String, dynamic> _defaultContextSummary() {
    return {
      'avgMood': 3.0,
      'moodTrend': 'stable',
      'moodSuddenDrop': false,
      'stressLevel': 'moderate',
      'stressScore': 3.0,
      'anxietyLevel': 'moderate',
      'anxietyScore': 3.0,
      'lonelinessLevel': 'moderate',
      'lonelinessScore': 3.0,
      'journalSentiment': 'neutral',
      'journalThemes': <String>[],
      'chatSummary': 'No previous chat history yet.',
      'unresolvedConcerns': <String>[],
      'keyPatterns': 'No clear historical patterns yet.',
      'userName': 'there',
    };
  }

  Future<void> startSession() async {
    _history.clear();
    _sessionMemory = '';
    _scopeDisclaimerShown = false;
    _sessionCrisisDetected = false;
    _userTurnCount = 0;
    _sessionStartAt = DateTime.now();
    _currentSessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';

    _showConsentReminder = await _checkConsentReminder();
    try {
      _userContextSummary = await _buildAndPersistUserContextSummary();
    } catch (e) {
      debugPrint('Chat context summary error: $e');
      _userContextSummary = _defaultContextSummary();
    }

    _initModel(_buildSystemPrompt(_userContextSummary));
  }

  void setToneMode(ToneMode mode) {
    _toneMode = mode;
    if (_session != null) {
      _initModel(_buildSystemPrompt(_userContextSummary));
    }
  }

  Future<void> markConsentSeen() async {
    if (_uid == 'anonymous') return;
    _showConsentReminder = false;
    await _firestore.collection('users').doc(_uid).set({
      'chatConsentSeen': true,
      'chatConsentSeenAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<bool> _checkConsentReminder() async {
    if (_uid == 'anonymous') return false;
    try {
      final doc = await _firestore.collection('users').doc(_uid).get();
      return (doc.data()?['chatConsentSeen'] as bool?) != true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>> _buildAndPersistUserContextSummary() async {
    if (_uid == 'anonymous') {
      return _defaultContextSummary();
    }

    final userDoc = await _firestore.collection('users').doc(_uid).get();
    final fullName =
        (userDoc.data()?['fullName'] as String?) ??
        (userDoc.data()?['name'] as String?) ??
        (_auth.currentUser?.displayName ?? 'there');
    final userName = fullName.trim().isEmpty
        ? 'there'
        : fullName.trim().split(' ').first;

    final moodCtx = await _computeMoodContext();
    final questionnaireCtx = await _computeQuestionnaireContext();
    final journalCtx = await _computeJournalContext();
    final chatCtx = await _computeChatContext();

    final summary = {
      'avgMood': moodCtx['avgMood'],
      'moodTrend': moodCtx['moodTrend'],
      'moodSuddenDrop': moodCtx['moodSuddenDrop'],
      'stressLevel': questionnaireCtx['stressLevel'],
      'stressScore': questionnaireCtx['stressScore'],
      'anxietyLevel': questionnaireCtx['anxietyLevel'],
      'anxietyScore': questionnaireCtx['anxietyScore'],
      'lonelinessLevel': questionnaireCtx['lonelinessLevel'],
      'lonelinessScore': questionnaireCtx['lonelinessScore'],
      'journalSentiment': journalCtx['journalSentiment'],
      'journalThemes': journalCtx['journalThemes'],
      'chatSummary': chatCtx['chatSummary'],
      'unresolvedConcerns': chatCtx['unresolvedConcerns'],
      'keyPatterns': _buildKeyPatternSummary(
        moodCtx: moodCtx,
        questionnaireCtx: questionnaireCtx,
        journalCtx: journalCtx,
        chatCtx: chatCtx,
      ),
      'userName': userName,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await _firestore.collection('users').doc(_uid).set({
      'userContextSummary': summary,
    }, SetOptions(merge: true));

    return summary;
  }

  Future<Map<String, dynamic>> _computeMoodContext() async {
    final since = DateTime.now().subtract(const Duration(days: 21));
    final snap = await _firestore
        .collection('moods')
        .doc(_uid)
        .collection('dates')
        .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(since))
        .get();

    if (snap.docs.isEmpty) {
      return {'avgMood': 3.0, 'moodTrend': 'stable', 'moodSuddenDrop': false};
    }

    final points =
        snap.docs
            .map(
              (d) => {
                'date':
                    (d.data()['timestamp'] as Timestamp?)?.toDate() ??
                    DateTime.now(),
                'rating': ((d.data()['rating'] as num?)?.toDouble() ?? 3.0),
              },
            )
            .toList()
          ..sort(
            (a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime),
          );

    final ratings = points.map((e) => e['rating'] as double).toList();
    final avgMood = ratings.reduce((a, b) => a + b) / ratings.length;

    final split = max(1, (ratings.length / 2).floor());
    final firstAvg = ratings.take(split).reduce((a, b) => a + b) / split;
    final secondPart = ratings.skip(split).toList();
    final secondAvg = secondPart.isEmpty
        ? firstAvg
        : secondPart.reduce((a, b) => a + b) / secondPart.length;

    String trend = 'stable';
    if (secondAvg - firstAvg >= 0.35) trend = 'improving';
    if (firstAvg - secondAvg >= 0.35) trend = 'declining';

    bool suddenDrop = false;
    for (int i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final curr = points[i];
      final days = (curr['date'] as DateTime)
          .difference(prev['date'] as DateTime)
          .inDays
          .abs();
      if (days <= 2 &&
          ((prev['rating'] as double) - (curr['rating'] as double) >= 2.0)) {
        suddenDrop = true;
        break;
      }
    }

    return {
      'avgMood': double.parse(avgMood.toStringAsFixed(2)),
      'moodTrend': trend,
      'moodSuddenDrop': suddenDrop,
    };
  }

  Future<Map<String, dynamic>> _computeQuestionnaireContext() async {
    String stressLevel = 'moderate';
    double stressScore = 3.0;
    String anxietyLevel = 'moderate';
    double anxietyScore = 3.0;
    String lonelinessLevel = 'moderate';
    double lonelinessScore = 3.0;

    final qSnap = await _firestore
        .collection('questionnaire_responses')
        .doc(_uid)
        .collection('responses')
        .orderBy(FieldPath.documentId, descending: true)
        .limit(1)
        .get();

    if (qSnap.docs.isNotEmpty) {
      final data = qSnap.docs.first.data();
      final stress = Map<String, dynamic>.from(data['stress'] as Map? ?? {});
      final anxiety = Map<String, dynamic>.from(data['anxiety'] as Map? ?? {});
      final loneliness = Map<String, dynamic>.from(
        data['loneliness'] as Map? ?? {},
      );

      stressLevel = (stress['level'] as String? ?? 'Medium').toLowerCase();
      stressScore = (stress['score'] as num?)?.toDouble() ?? 3.0;
      anxietyLevel = (anxiety['level'] as String? ?? 'Medium').toLowerCase();
      anxietyScore = (anxiety['score'] as num?)?.toDouble() ?? 3.0;
      lonelinessLevel = (loneliness['level'] as String? ?? 'Medium')
          .toLowerCase();
      lonelinessScore = (loneliness['score'] as num?)?.toDouble() ?? 3.0;
    } else {
      final esDoc = await _firestore
          .collection('emotional_states')
          .doc(_uid)
          .get();
      if (esDoc.exists) {
        final d = esDoc.data()!;
        stressLevel = (d['stressLevel'] as String? ?? 'Medium').toLowerCase();
        anxietyLevel = (d['anxietyLevel'] as String? ?? 'Medium').toLowerCase();
        lonelinessLevel = (d['lonelinessLevel'] as String? ?? 'Medium')
            .toLowerCase();
      }
    }

    return {
      'stressLevel': _normalizeLevel(stressLevel),
      'stressScore': double.parse(stressScore.toStringAsFixed(2)),
      'anxietyLevel': _normalizeLevel(anxietyLevel),
      'anxietyScore': double.parse(anxietyScore.toStringAsFixed(2)),
      'lonelinessLevel': _normalizeLevel(lonelinessLevel),
      'lonelinessScore': double.parse(lonelinessScore.toStringAsFixed(2)),
    };
  }

  Future<Map<String, dynamic>> _computeJournalContext() async {
    final snap = await _firestore
        .collection('users')
        .doc(_uid)
        .collection('journal_entries')
        .orderBy('createdAt', descending: true)
        .limit(5)
        .get();

    if (snap.docs.isEmpty) {
      return {'journalSentiment': 'neutral', 'journalThemes': <String>[]};
    }

    final sentimentFreq = <String, int>{};
    final themeFreq = <String, int>{};

    for (final doc in snap.docs) {
      final data = doc.data();
      final emotionProfile = Map<String, dynamic>.from(
        data['emotionProfile'] as Map? ?? {},
      );
      final sentiment =
          (emotionProfile['sentimentLabel'] as String? ?? 'neutral')
              .toLowerCase();
      sentimentFreq[sentiment] = (sentimentFreq[sentiment] ?? 0) + 1;

      final tags = List<String>.from(data['tags'] as List? ?? const []);
      final detectedKeywords = List<String>.from(
        emotionProfile['detectedKeywords'] as List? ?? const [],
      );
      for (final t in [...tags, ...detectedKeywords]) {
        final key = t.trim().toLowerCase();
        if (key.isEmpty) continue;
        themeFreq[key] = (themeFreq[key] ?? 0) + 1;
      }
    }

    final journalSentiment = sentimentFreq.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;

    final journalThemes = themeFreq.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return {
      'journalSentiment': journalSentiment,
      'journalThemes': journalThemes.take(5).map((e) => e.key).toList(),
    };
  }

  Future<Map<String, dynamic>> _computeChatContext() async {
    final snap = await _sessionsRef
        .orderBy('updatedAt', descending: true)
        .limit(3)
        .get();
    if (snap.docs.isEmpty) {
      return {
        'chatSummary': 'No previous sessions to summarize.',
        'unresolvedConcerns': <String>[],
      };
    }

    final topics = <String>{};
    final unresolved = <String>{};
    final emotionFreq = <String, int>{};

    for (final doc in snap.docs) {
      final data = doc.data();
      final sessionTopics = List<String>.from(
        data['topicsDiscussed'] as List? ?? const [],
      );
      topics.addAll(sessionTopics);

      final un = List<String>.from(
        data['unresolvedConcerns'] as List? ?? const [],
      );
      unresolved.addAll(un);

      final emotion = (data['dominantEmotion'] as String? ?? 'neutral')
          .toLowerCase();
      emotionFreq[emotion] = (emotionFreq[emotion] ?? 0) + 1;
    }

    final topEmotion = emotionFreq.isEmpty
        ? 'neutral'
        : emotionFreq.entries.reduce((a, b) => a.value >= b.value ? a : b).key;

    final topicsText = topics.isEmpty
        ? 'general wellbeing'
        : topics.take(4).join(', ');
    final chatSummary =
        'Recent conversations mostly covered $topicsText. Emotional pattern has leaned $topEmotion. '
        'The user responds well to warm, practical support.';

    return {
      'chatSummary': chatSummary,
      'unresolvedConcerns': unresolved.take(6).toList(),
    };
  }

  String _buildKeyPatternSummary({
    required Map<String, dynamic> moodCtx,
    required Map<String, dynamic> questionnaireCtx,
    required Map<String, dynamic> journalCtx,
    required Map<String, dynamic> chatCtx,
  }) {
    final trend = moodCtx['moodTrend'];
    final stress = questionnaireCtx['stressLevel'];
    final loneliness = questionnaireCtx['lonelinessLevel'];
    final sentiment = journalCtx['journalSentiment'];
    return 'Mood trend is $trend with journal sentiment leaning $sentiment. '
        'Stress is $stress and loneliness is $loneliness. '
        'Use empathetic, actionable guidance and revisit unresolved concerns gently.';
  }

  String _normalizeLevel(String level) {
    final l = level.toLowerCase();
    if (l.contains('high')) return 'high';
    if (l.contains('low')) return 'low';
    return 'moderate';
  }

  String _toneInstruction() {
    switch (_toneMode) {
      case ToneMode.friendly:
        return 'Tone mode is Friendly. Be warm, casual, and conversational.';
      case ToneMode.counselor:
        return 'Tone mode is Counselor. Be reflective, structured, and calm.';
      case ToneMode.motivational:
        return 'Tone mode is Motivational. Be encouraging, energetic, and solution focused.';
    }
  }

  String _buildSystemPrompt(Map<String, dynamic> ctx) {
    final name = (ctx['userName'] as String?) ?? 'there';
    final unresolved = List<String>.from(
      ctx['unresolvedConcerns'] as List? ?? const [],
    );
    final unresolvedText = unresolved.isEmpty ? 'none' : unresolved.join(', ');

    return '''
You are MindCare AI, an empathetic emotional support companion for $name.
You are not a therapist, doctor, or crisis service.
${_toneInstruction()}

Always personalize replies using this context summary:
$ctx

Rules:
- Keep responses natural and human, never robotic.
- Do not expose raw scores or numeric analytics to the user.
- Never reinforce negative self-talk.
- Never provide diagnosis, medication, or clinical treatment advice.
- If user asks if you are AI, answer honestly.
- Use open-ended questions.
- If trend indicates sudden mood drop, include a soft follow-up question.
- If unresolved concerns exist ($unresolvedText), revisit gently when relevant.
- Keep psychoeducation snippets brief (max 3 sentences) and plain language.
''';
  }

  void _initModel(String systemPrompt) {
    debugPrint("GEMINI_API_KEY: ${dotenv.env['GEMINI_API_KEY']}");
    if (_apiKey == 'MISSING_KEY' || _apiKey.trim().isEmpty) {
      throw Exception(
        'GEMINI_API_KEY is missing. Check .env loading in main.dart.',
      );
    }
    _model = GenerativeModel(
      model: _activeModelName,
      apiKey: _apiKey,
      systemInstruction: Content.system(systemPrompt),
      generationConfig: GenerationConfig(
        temperature: 0.7,
        maxOutputTokens: 260,
        topP: 0.9,
      ),
    );
    _session = _model!.startChat(history: []);
  }

  _CrisisAssessment _assessCrisis(String text) {
    final lower = text.toLowerCase();
    final tier1 = _tier1Keywords.any(lower.contains);
    if (tier1) return const _CrisisAssessment(tier1: true, tier2: false);
    final tier2 =
        _tier2Keywords.any(lower.contains) ||
        _tier2EscalationPhrases.any(lower.contains);
    return _CrisisAssessment(tier1: false, tier2: tier2);
  }

  @visibleForTesting
  ({bool tier1, bool tier2}) assessCrisisForTest(String text) {
    final result = _assessCrisis(text);
    return (tier1: result.tier1, tier2: result.tier2);
  }

  @visibleForTesting
  static ({bool tier1, bool tier2}) assessCrisisStaticForTest(String text) {
    final lower = text.toLowerCase();
    final tier1 = _tier1Keywords.any(lower.contains);
    if (tier1) return (tier1: true, tier2: false);
    final tier2 =
        _tier2Keywords.any(lower.contains) ||
        _tier2EscalationPhrases.any(lower.contains);
    return (tier1: false, tier2: tier2);
  }

  @visibleForTesting
  String normalizeLevelForTest(String level) => _normalizeLevel(level);

  @visibleForTesting
  static String normalizeLevelStaticForTest(String level) {
    final l = level.toLowerCase();
    if (l.contains('high')) return 'high';
    if (l.contains('low')) return 'low';
    return 'moderate';
  }

  @visibleForTesting
  String psychoeducationSnippetForTest(String userText) =>
      _buildPsychoeducationSnippet(userText);

  @visibleForTesting
  static String psychoeducationSnippetStaticForTest(String userText) {
    final lower = userText.toLowerCase();
    if (_snippetKeywords['anxiety']!.any(lower.contains)) {
      return 'Something that might help make sense of this: anxiety often activates the fight or flight system, which can make your body feel on high alert even when you are safe.';
    }
    if (_snippetKeywords['stress']!.any(lower.contains)) {
      return 'Did you know ongoing stress can keep your body in a stress cycle where cortisol stays elevated, making it harder to rest and reset emotionally?';
    }
    if (_snippetKeywords['loneliness']!.any(lower.contains)) {
      return 'Something that might help make sense of this: loneliness is a very human signal for connection, not a personal failure.';
    }
    if (_snippetKeywords['sleep']!.any(lower.contains)) {
      return 'Did you know sleep and mental health strongly affect each other, so poor sleep can intensify anxiety and low mood the next day?';
    }
    if (_snippetKeywords['grief']!.any(lower.contains)) {
      return 'Something that might help make sense of this: grief can move in waves and different stages, and that shifting pattern is normal.';
    }
    return '';
  }

  @visibleForTesting
  List<String> suggestionChipsForTest({
    required EmotionProfile emotion,
    required bool tier1,
    required bool tier2,
  }) {
    return _generateSuggestionChips(
      emotion: emotion,
      crisis: _CrisisAssessment(tier1: tier1, tier2: tier2),
    );
  }

  @visibleForTesting
  static List<String> suggestionChipsStaticForTest({
    required EmotionProfile emotion,
    required bool tier1,
    required bool tier2,
  }) {
    if (tier1) {
      return const [
        'Call crisis hotline',
        'Talk to counselor now',
        'Emergency support',
        'I am safe right now',
      ];
    }
    final chips = <String>{'Tell me more', 'Show resources'};
    if (tier2 ||
        emotion.dominantEmotion == 'anxiety' ||
        emotion.sentimentLabel == 'negative') {
      chips.addAll(['Give me a coping tip', 'Guide breathing']);
    }
    if (chips.length < 4) {
      chips.addAll(['I need advice', 'How to calm down']);
    }
    return chips.take(4).toList();
  }

  Future<void> _logCrisisAlert({
    required String message,
    required String severity,
  }) async {
    if (_uid == 'anonymous') return;
    await _firestore.collection('CrisisAlerts').add({
      'userId': _uid,
      'message': message,
      'timestamp': FieldValue.serverTimestamp(),
      'severity': severity,
      'sessionId': _currentSessionId,
      'resolved': false,
    });
  }

  String _buildPsychoeducationSnippet(String userText) {
    final lower = userText.toLowerCase();
    for (final entry in _snippetKeywords.entries) {
      if (_usedSnippets.contains(entry.key)) continue;
      if (entry.value.any(lower.contains)) {
        _usedSnippets.add(entry.key);
        switch (entry.key) {
          case 'anxiety':
            return 'Something that might help make sense of this: anxiety often activates the fight or flight system, which can make your body feel on high alert even when you are safe.';
          case 'stress':
            return 'Did you know ongoing stress can keep your body in a stress cycle where cortisol stays elevated, making it harder to rest and reset emotionally?';
          case 'loneliness':
            return 'Something that might help make sense of this: loneliness is a very human signal for connection, not a personal failure.';
          case 'sleep':
            return 'Did you know sleep and mental health strongly affect each other, so poor sleep can intensify anxiety and low mood the next day?';
          case 'grief':
            return 'Something that might help make sense of this: grief can move in waves and different stages, and that shifting pattern is normal.';
        }
      }
    }
    return '';
  }

  final Set<String> _usedSnippets = <String>{};

  String _runningContextWindow() {
    final turns = _history.length <= 10
        ? _history
        : _history.sublist(_history.length - 10);
    return turns.map((m) => '${m.role}: ${m.text}').join('\n');
  }

  void _updateSessionMemory() {
    if (_history.length <= 10) return;
    final older = _history.sublist(0, _history.length - 10);
    final compact = older.map((m) => '${m.role}: ${m.text}').join(' | ');
    _sessionMemory = compact.length > 800 ? compact.substring(0, 800) : compact;
  }

  bool _shouldAskMoodCheckIn() {
    return _userTurnCount > 0 && _userTurnCount % 5 == 0;
  }

  List<String> _generateSuggestionChips({
    required EmotionProfile emotion,
    required _CrisisAssessment crisis,
  }) {
    if (crisis.tier1) {
      return const [
        'Call crisis hotline',
        'Talk to counselor now',
        'Emergency support',
        'I am safe right now',
      ];
    }

    final chips = <String>{'Tell me more', 'Show resources'};

    if (emotion.dominantEmotion == 'anxiety' ||
        emotion.sentimentLabel == 'negative') {
      chips.addAll(['Give me a coping tip', 'Guide breathing']);
    }
    if ((userContextSummary['lonelinessLevel'] as String? ?? 'moderate') ==
        'high') {
      chips.add('I feel lonely');
    }
    if ((userContextSummary['stressLevel'] as String? ?? 'moderate') ==
        'high') {
      chips.add('Talk to a counselor');
    }
    if (chips.length < 4) {
      chips.addAll(['I need advice', 'How to calm down']);
    }
    return chips.take(4).toList();
  }

  Future<ChatResult> sendMessage(String userText) async {
    if (_session == null) {
      try {
        await startSession();
      } catch (e) {
        debugPrint('Chat session init error: $e');
        _sessionStartAt ??= DateTime.now();
        _currentSessionId ??=
            'session_${DateTime.now().millisecondsSinceEpoch}';
        _userContextSummary = _defaultContextSummary();
        try {
          _activeModelName = _fallbackModelName;
          _initModel(_buildSystemPrompt(_userContextSummary));
        } catch (modelError) {
          debugPrint('Chat model init error: $modelError');
          final fallbackEmotion = EmotionAnalysisService.analyze(userText);
          return ChatResult(
            reply:
                'I am having a temporary setup issue right now. Please try again in a moment.',
            userEmotion: fallbackEmotion,
            stressLevel: 3,
            suggestions: const ['Try again', 'Tell me more'],
            showScopeDisclaimer: !_scopeDisclaimerShown,
            showConsentReminder: _showConsentReminder,
          );
        }
      }
    }

    NotificationService().capturePersonalEventFromText(userText);

    final emotion = EmotionAnalysisService.analyze(userText);
    final stressLevel = ((1.0 - emotion.sentimentScore) / 2.0 * 4 + 1)
        .round()
        .clamp(1, 5);

    final userMessageId = 'u_${DateTime.now().millisecondsSinceEpoch}';
    _history.add(
      ChatMessage(
        role: 'user',
        text: userText,
        timestamp: DateTime.now(),
        messageId: userMessageId,
        userEmotion: emotion,
        classifiedStressLevel: stressLevel,
      ),
    );
    _userTurnCount++;

    final crisis = _assessCrisis(userText);
    if (crisis.tier1) {
      _sessionCrisisDetected = true;
      await _logCrisisAlert(message: userText, severity: 'tier1');
      const crisisReply =
          'I hear you, and I want you to know you are not alone. Please reach out for immediate support right now. '
          'I can help you connect with a crisis hotline or a counselor now.';

      final responseId = 'm_${DateTime.now().millisecondsSinceEpoch}';
      _history.add(
        ChatMessage(
          role: 'model',
          text: crisisReply,
          timestamp: DateTime.now(),
          messageId: responseId,
        ),
      );
      await saveCurrentSession();

      return ChatResult(
        reply: crisisReply,
        userEmotion: emotion,
        stressLevel: stressLevel,
        isTier1Crisis: true,
        suggestions: _generateSuggestionChips(emotion: emotion, crisis: crisis),
        recommendedCounselors: await getRecommendedCounselors(),
        showScopeDisclaimer: !_scopeDisclaimerShown,
        showConsentReminder: _showConsentReminder,
        responseId: responseId,
      );
    }

    if (crisis.tier2) {
      _sessionCrisisDetected = true;
      await _logCrisisAlert(message: userText, severity: 'tier2');
    }

    final shouldRecommendCounselor =
        crisis.tier2 ||
        ((userContextSummary['stressLevel'] as String? ?? 'moderate') ==
            'high') ||
        ((userContextSummary['anxietyLevel'] as String? ?? 'moderate') ==
            'high');

    final shouldRecommendResources =
        shouldRecommendCounselor ||
        ((userContextSummary['journalThemes'] as List?)?.isNotEmpty ?? false);

    final recommendedCounselors = shouldRecommendCounselor
        ? await getRecommendedCounselors()
        : const <Map<String, dynamic>>[];
    final recommendedResources = shouldRecommendResources
        ? await getRecommendedResources()
        : const <Map<String, dynamic>>[];

    final snippet = _buildPsychoeducationSnippet(userText);
    final continuity =
        (userContextSummary['unresolvedConcerns'] as List?)?.cast<String>() ??
        const [];
    final continuityText = continuity.isEmpty
        ? ''
        : 'Relevant unresolved concerns from prior sessions: ${continuity.join(', ')}.';

    final enriched = StringBuffer()
      ..writeln(userText)
      ..writeln()
      ..writeln(
        'Session memory summary: ${_sessionMemory.isEmpty ? 'none yet' : _sessionMemory}',
      )
      ..writeln('Context window (last turns):')
      ..writeln(_runningContextWindow())
      ..writeln(continuityText)
      ..writeln('Tone mode: ${_toneMode.name}.')
      ..writeln(
        'User context summary key patterns: ${userContextSummary['keyPatterns']}.',
      )
      ..writeln(
        'Do not output scores. Use natural language patterns only. Keep response empathetic and practical.',
      );

    if (snippet.isNotEmpty) {
      enriched.writeln(
        'Include this short psychoeducation naturally if relevant: $snippet',
      );
    }

    if (crisis.tier2) {
      enriched.writeln(
        'User may be in high distress. Respond with heightened empathy and ask if they want counselor support.',
      );
    }

    try {
      final response = await _session!.sendMessage(
        Content.text(enriched.toString()),
      );
      var reply =
          response.text ??
          'I am here with you. Could you share a little more about what feels hardest right now?';

      if ((userContextSummary['moodSuddenDrop'] as bool? ?? false) &&
          !reply.contains('?')) {
        reply = '$reply How has this been affecting you today?';
      }

      if (_shouldAskMoodCheckIn()) {
        reply =
            '$reply Before we continue, how are you feeling right now on a scale of 1 to 10?';
      }

      final responseId = 'm_${DateTime.now().millisecondsSinceEpoch}';
      _history.add(
        ChatMessage(
          role: 'model',
          text: reply,
          timestamp: DateTime.now(),
          messageId: responseId,
        ),
      );

      _updateSessionMemory();
      await saveCurrentSession();

      final showDisclaimer = !_scopeDisclaimerShown;
      _scopeDisclaimerShown = true;

      return ChatResult(
        reply: reply,
        userEmotion: emotion,
        stressLevel: stressLevel,
        isTier2Crisis: crisis.tier2,
        suggestions: _generateSuggestionChips(emotion: emotion, crisis: crisis),
        recommendedCounselors: recommendedCounselors,
        recommendedResources: recommendedResources,
        showScopeDisclaimer: showDisclaimer,
        showConsentReminder: _showConsentReminder,
        responseId: responseId,
      );
    } catch (e) {
      debugPrint('Gemini error: $e');

      // Retry once with a stable fallback model when preview access fails.
      if (_activeModelName != _fallbackModelName) {
        try {
          _activeModelName = _fallbackModelName;
          _initModel(_buildSystemPrompt(_userContextSummary));
          final retryResponse = await _session!.sendMessage(
            Content.text(enriched.toString()),
          );
          final retryReply =
              retryResponse.text ??
              'I am here with you. Could you share a little more about what feels hardest right now?';
          final retryResponseId = 'm_${DateTime.now().millisecondsSinceEpoch}';
          _history.add(
            ChatMessage(
              role: 'model',
              text: retryReply,
              timestamp: DateTime.now(),
              messageId: retryResponseId,
            ),
          );
          _updateSessionMemory();
          await saveCurrentSession();
          return ChatResult(
            reply: retryReply,
            userEmotion: emotion,
            stressLevel: stressLevel,
            isTier2Crisis: crisis.tier2,
            suggestions: _generateSuggestionChips(
              emotion: emotion,
              crisis: crisis,
            ),
            recommendedCounselors: recommendedCounselors,
            recommendedResources: recommendedResources,
            showScopeDisclaimer: !_scopeDisclaimerShown,
            showConsentReminder: _showConsentReminder,
            responseId: retryResponseId,
          );
        } catch (retryError) {
          debugPrint('Gemini retry error: $retryError');
        }
      }

      const fallback =
          'I am having a connection issue, but I am still here with you. Would you like to tell me what feels most important right now?';
      final responseId = 'm_${DateTime.now().millisecondsSinceEpoch}';
      _history.add(
        ChatMessage(
          role: 'model',
          text: fallback,
          timestamp: DateTime.now(),
          messageId: responseId,
        ),
      );
      _updateSessionMemory();
      await saveCurrentSession();
      return ChatResult(
        reply: fallback,
        userEmotion: emotion,
        stressLevel: stressLevel,
        suggestions: _generateSuggestionChips(emotion: emotion, crisis: crisis),
        recommendedCounselors: recommendedCounselors,
        recommendedResources: recommendedResources,
        showScopeDisclaimer: !_scopeDisclaimerShown,
        showConsentReminder: _showConsentReminder,
        responseId: responseId,
      );
    }
  }

  Future<String> getOpeningGreeting() async {
    if (_session == null) await startSession();

    final name = (userContextSummary['userName'] as String?) ?? 'there';
    final unresolved = List<String>.from(
      userContextSummary['unresolvedConcerns'] as List? ?? const [],
    );

    if (unresolved.isNotEmpty) {
      final topic = unresolved.first;
      final greeting =
          'Hi $name, last time we talked about $topic. How has that been since we last spoke?';
      _history.add(
        ChatMessage(
          role: 'model',
          text: greeting,
          timestamp: DateTime.now(),
          messageId: 'm_${DateTime.now().millisecondsSinceEpoch}',
        ),
      );
      await saveCurrentSession();
      return greeting;
    }

    final greeting =
        'Hi $name, I am glad you are here. How are you feeling today?';
    _history.add(
      ChatMessage(
        role: 'model',
        text: greeting,
        timestamp: DateTime.now(),
        messageId: 'm_${DateTime.now().millisecondsSinceEpoch}',
      ),
    );
    await saveCurrentSession();
    return greeting;
  }

  String _sessionDominantEmotion() {
    final emotions = _history
        .where((m) => m.isUser && m.userEmotion != null)
        .map((m) => m.userEmotion!.dominantEmotion)
        .toList();
    if (emotions.isEmpty) return 'neutral';
    final freq = <String, int>{};
    for (final e in emotions) {
      freq[e] = (freq[e] ?? 0) + 1;
    }
    return freq.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  List<String> _extractTopics() {
    final userText = _history
        .where((m) => m.isUser)
        .map((m) => m.text.toLowerCase())
        .join(' ');
    final map = <String, List<String>>{
      'work pressure': ['work', 'deadline', 'job', 'office'],
      'anxiety': ['anxious', 'panic', 'worry', 'overthinking'],
      'loneliness': ['lonely', 'alone', 'isolated'],
      'sleep': ['sleep', 'insomnia', 'night'],
      'grief': ['loss', 'grief', 'passed away'],
      'relationships': ['relationship', 'partner', 'friend', 'family'],
    };

    final topics = <String>[];
    map.forEach((topic, keys) {
      if (keys.any(userText.contains)) topics.add(topic);
    });
    return topics;
  }

  List<String> _extractUnresolvedConcerns() {
    final concerns = <String>{};
    for (final m in _history.where((m) => m.isUser)) {
      final t = m.text.toLowerCase();
      if (t.contains('still') ||
          t.contains('again') ||
          t.contains('not getting better')) {
        concerns.add(m.text);
      }
    }
    return concerns.take(6).toList();
  }

  String _buildSessionSummary() {
    final users = _history.where((m) => m.isUser).map((m) => m.text).toList();
    final models = _history.where((m) => !m.isUser).map((m) => m.text).toList();
    final userPart = users.isEmpty ? '' : users.last;
    final modelPart = models.isEmpty ? '' : models.last;
    final summary =
        'User mainly discussed: ${userPart.length > 120 ? userPart.substring(0, 120) : userPart}. '
        'Support provided focused on emotional validation and practical coping.';
    return modelPart.isEmpty ? summary : summary;
  }

  Future<void> saveCurrentSession() async {
    if (_history.isEmpty || _currentSessionId == null || _uid == 'anonymous') {
      return;
    }

    final modelMsgs = _history
        .where((m) => !m.isUser)
        .map((m) => m.text)
        .toList();
    final preview = modelMsgs.isNotEmpty
        ? (modelMsgs.first.length > 120
              ? modelMsgs.first.substring(0, 120)
              : modelMsgs.first)
        : 'Chat session';

    final topics = _extractTopics();
    final unresolved = _extractUnresolvedConcerns();

    await _sessionsRef.doc(_currentSessionId).set({
      'sessionId': _currentSessionId,
      'userId': _uid,
      'startTime': _sessionStartAt ?? DateTime.now(),
      'endTime': DateTime.now(),
      'createdAt': _sessionStartAt ?? DateTime.now(),
      'updatedAt': DateTime.now(),
      'preview': preview,
      'messageCount': _history.length,
      'dominantEmotion': _sessionDominantEmotion(),
      'messages': _history.map((m) => m.toMap()).toList(),
      'messageLog': _history.map((m) => m.toMap()).toList(),
      'sessionSummary': _buildSessionSummary(),
      'topicsDiscussed': topics,
      'unresolvedConcerns': unresolved,
      'crisisDetected': _sessionCrisisDetected,
      'sessionMemory': _sessionMemory,
    }, SetOptions(merge: true));
  }

  Future<List<ChatSessionSummary>> getChatSessions() async {
    if (_uid == 'anonymous') return [];
    try {
      final snap = await _sessionsRef
          .orderBy('updatedAt', descending: true)
          .limit(50)
          .get();
      return snap.docs.map((doc) {
        final d = doc.data();
        return ChatSessionSummary(
          sessionId: doc.id,
          createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          preview: d['preview'] ?? 'Chat session',
          messageCount: (d['messageCount'] ?? 0) as int,
          dominantEmotion: d['dominantEmotion'] ?? 'neutral',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<ChatMessage>> loadSessionMessages(String sessionId) async {
    if (_uid == 'anonymous') return [];
    try {
      final doc = await _sessionsRef.doc(sessionId).get();
      if (!doc.exists) return [];
      final data = doc.data()!;
      final raw = List<Map<String, dynamic>>.from(
        (data['messages'] as List).map((e) => Map<String, dynamic>.from(e)),
      );
      return raw.map(ChatMessage.fromMap).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> deleteSession(String sessionId) async {
    if (_uid == 'anonymous') return;
    await _sessionsRef.doc(sessionId).delete();
  }

  Future<void> saveFeedback({
    required String sessionId,
    required String messageId,
    required int rating,
    String? feedbackTag,
  }) async {
    if (_uid == 'anonymous') return;
    await _firestore.collection('ChatFeedback').add({
      'userId': _uid,
      'sessionId': sessionId,
      'messageId': messageId,
      'rating': rating,
      'feedbackTag': feedbackTag ?? '',
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<List<Map<String, dynamic>>> getRecommendedCounselors() async {
    final concern = (userContextSummary['stressLevel'] == 'high')
        ? 'stress'
        : (userContextSummary['anxietyLevel'] == 'high')
        ? 'anxiety'
        : (userContextSummary['lonelinessLevel'] == 'high')
        ? 'loneliness'
        : 'general';

    QuerySnapshot<Map<String, dynamic>> snap;
    try {
      snap = await _firestore.collection('counselors').limit(6).get();
      if (snap.docs.isEmpty) {
        snap = await _firestore.collection('counsellors').limit(6).get();
      }
    } catch (_) {
      return [];
    }

    final all = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
    all.sort((a, b) {
      final sa = ((a['specialization'] ?? a['specialisation'] ?? '') as String)
          .toLowerCase();
      final sb = ((b['specialization'] ?? b['specialisation'] ?? '') as String)
          .toLowerCase();
      final ma = sa.contains(concern) ? 1 : 0;
      final mb = sb.contains(concern) ? 1 : 0;
      return mb.compareTo(ma);
    });
    return all.take(3).toList();
  }

  Future<List<Map<String, dynamic>>> getRecommendedResources() async {
    try {
      final themes = List<String>.from(
        userContextSummary['journalThemes'] as List? ?? const [],
      );
      final q = await _firestore.collectionGroup('videos').limit(12).get();
      final items = q.docs.map((d) => {'id': d.id, ...d.data()}).toList();
      if (themes.isEmpty) return items.take(3).toList();

      items.sort((a, b) {
        final at = ((a['title'] ?? '') as String).toLowerCase();
        final bt = ((b['title'] ?? '') as String).toLowerCase();
        final ascore = themes.where((t) => at.contains(t.toLowerCase())).length;
        final bscore = themes.where((t) => bt.contains(t.toLowerCase())).length;
        return bscore.compareTo(ascore);
      });
      return items.take(3).toList();
    } catch (_) {
      return [];
    }
  }

  void clearSession() {
    saveCurrentSession();
    _history.clear();
    _session = null;
    _model = null;
    _currentSessionId = null;
    _sessionStartAt = null;
    _sessionMemory = '';
    _sessionCrisisDetected = false;
    _scopeDisclaimerShown = false;
    _usedSnippets.clear();
    _userTurnCount = 0;
  }
}
