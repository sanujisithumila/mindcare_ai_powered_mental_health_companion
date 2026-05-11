import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/chat_message_model.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/chat_context_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/chat_crisis_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/chat_emotionalization_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/chat_knowledge_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/chat_personalization_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/chat_recommendation_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/chat_session_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/emotion_analysis_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/notification_service.dart';

export 'package:mindcare_ai_powered_mental_health_companion/services/chat_session_service.dart'
    show ChatSessionSummary;

enum ToneMode { friendly, counselor, motivational }

class ChatResult {
  final String reply;
  final EmotionProfile userEmotion;
  final int stressLevel;
  final List<String> suggestions;
  final List<Map<String, dynamic>> recommendedCounselors;
  final List<Map<String, dynamic>> recommendedResources;
  final Map<String, dynamic>? lastBookedCounsellor;
  final bool isTier1Crisis;
  final bool isTier2Crisis;
  final bool showScopeDisclaimer;
  final bool showConsentReminder;
  final String? responseId;

  List<String> get replyMessages => [reply];

  const ChatResult({
    required this.reply,
    required this.userEmotion,
    required this.stressLevel,
    this.suggestions = const [],
    this.recommendedCounselors = const [],
    this.recommendedResources = const [],
    this.lastBookedCounsellor,
    this.isTier1Crisis = false,
    this.isTier2Crisis = false,
    this.showScopeDisclaimer = false,
    this.showConsentReminder = false,
    this.responseId,
  });
}

/// ChatService - Main orchestrator that delegates to specialized services
/// Responsibilities: Session lifecycle, AI model management, message orchestration
class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;
  ChatService._internal();

  static String get _apiKey {
    const fromDefine = String.fromEnvironment('GEMINI_API_KEY');
    if (fromDefine.isNotEmpty) return fromDefine;
    final fromDotEnv = dotenv.env['GEMINI_API_KEY']?.trim() ?? '';
    if (fromDotEnv.isNotEmpty) return fromDotEnv;
    return 'MISSING_KEY';
  }

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Delegate services
  late final ChatContextService _contextService = ChatContextService.instance;
  late final ChatCrisisService _crisisService = ChatCrisisService.instance;
  late final ChatKnowledgeService _knowledgeService =
      ChatKnowledgeService.instance;
  late final ChatRecommendationService _recommendationService =
      ChatRecommendationService.instance;
  late final ChatSessionService _sessionService = ChatSessionService.instance;
  late final ChatPersonalizationService _personalizationService =
      ChatPersonalizationService.instance;

  GenerativeModel? _model;
  ChatSession? _session;
  String _activeModelName = 'gemini-3.1-flash-lite-preview';

  final List<ChatMessage> _history = [];
  List<ChatMessage> get history => List.unmodifiable(_history);

  String? _currentSessionId;
  String? get currentSessionId => _currentSessionId;

  DateTime? _sessionStartAt;
  String _sessionMemory = '';
  bool _sessionCrisisDetected = false;
  bool _scopeDisclaimerShown = false;
  bool _showConsentReminder = false;

  final List<Map<String, dynamic>> _uiRecommendationAnchors =
      <Map<String, dynamic>>[];
  final Set<String> _uiCrisisAnchorIds = <String>{};
  bool _uiShowHelplines = false;
  Map<String, dynamic>? _uiLastBookedCounsellor;

  ToneMode _toneMode = ToneMode.friendly;
  ToneMode get toneMode => _toneMode;

  Map<String, dynamic> _userContextSummary = {};
  Map<String, dynamic> get userContextSummary => _userContextSummary;

  String? _activeKnowledgeTopic;
  String _activeKnowledgeTitle = '';
  List<String> _activeKnowledgeSteps = <String>[];
  int _activeKnowledgeStepCursor = 0;

  String get _uid => _auth.currentUser?.uid ?? 'anonymous';

  // -------- Session Management --------

  Future<void> startSession() async {
    _history.clear();
    _sessionMemory = '';
    _scopeDisclaimerShown = false;
    _sessionCrisisDetected = false;
    _uiRecommendationAnchors.clear();
    _uiCrisisAnchorIds.clear();
    _uiShowHelplines = false;
    _uiLastBookedCounsellor = null;
    _clearKnowledgeThread();
    _sessionStartAt = DateTime.now();
    _currentSessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';

    _showConsentReminder = await _checkConsentReminder();
    try {
      _userContextSummary = await _contextService
          .buildAndPersistUserContextSummary();
    } catch (e) {
      debugPrint('Chat context summary error: $e');
      _userContextSummary = {};
    }

    _initModel(_buildSystemPrompt(_userContextSummary));
  }

  void setToneMode(ToneMode mode) {
    _toneMode = mode;
    if (_session != null) {
      _initModel(_buildSystemPrompt(_userContextSummary));
    }
  }

  Future<bool> _checkConsentReminder() async {
    if (_uid == 'anonymous') return false;
    try {
      final doc = await _firestore.collection('users').doc(_uid).get();
      return !(doc.data()?['chatConsentSeen'] as bool? ?? false);
    } catch (_) {
      return false;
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

  // -------- Model Initialization --------

  void _initModel(String systemPrompt) {
    try {
      _model = GenerativeModel(
        model: _activeModelName,
        apiKey: _apiKey,
        systemInstruction: Content.system(systemPrompt),
        generationConfig: GenerationConfig(
          temperature: 0.7,
          maxOutputTokens: 420,
          topP: 0.9,
        ),
      );
      _session = _model!.startChat();
      debugPrint('Model initialized: $_activeModelName');
    } catch (e) {
      debugPrint('Model init error: $e');
      _model = null;
      _session = null;
    }
  }

  String _buildSystemPrompt(Map<String, dynamic> context) {
    final userName = (context['userName'] as String?) ?? 'Sanuji';
    final toneInstruction = ChatEmotionalizationService.instance
        .toneInstruction(_toneMode.name);

    return '''
You are MindCare AI, an empathetic emotional support companion for $userName.
You are not a therapist, doctor, or crisis service.
$toneInstruction

Always personalize replies to match the user's emotional state and context.
- Start messages with their name when appropriate
- Use natural, conversational language
- Never provide diagnosis, medication advice, or harmful guidance
- Never encourage emotional dependency
- Do not expose scores or analytics to the user
- If asked whether you are human, be honest: you are an AI companion
- Ask open-ended questions and revisit unresolved concerns gently
- Keep psychoeducation brief and plain language
- Match the selected tone through conversational style
- Make responses feel like talking to a caring friend, not an automated system
''';
  }

  // -------- Main Message Handler --------

  Future<ChatResult> sendMessage(String userText) async {
    if (_session == null) {
      try {
        await startSession();
      } catch (e) {
        debugPrint('Session init error: $e');
        _sessionStartAt ??= DateTime.now();
        _currentSessionId ??=
            'session_${DateTime.now().millisecondsSinceEpoch}';
        _initModel(_buildSystemPrompt({}));
      }
    }

    final useLocalFallback = _session == null || _apiKey == 'MISSING_KEY';

    // Analyze user emotion
    final emotion = EmotionAnalysisService.analyze(userText);
    final stressLevel = ((1.0 - emotion.sentimentScore) / 2.0 * 4 + 1)
        .round()
        .clamp(1, 5);

    // Add to history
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

    await NotificationService().capturePersonalEventFromText(userText);

    // Extract personalization facts (preferences, goals, concerns)
    await _extractAndSavePersonalizationFacts(userText);

    final isKnowledgeQuery = _knowledgeService.isKnowledgeQuery(userText);
    final isKnowledgeContinuation = _isKnowledgeContinuationRequest(userText);
    final isEmotionalPivot = _isEmotionalPivotMessage(userText);

    // Step 1: Assess crisis first so safety always wins over all other routes.
    final crisis = _crisisService.assessCrisis(userText);
    if (crisis.tier1) {
      _clearKnowledgeThread();
      _sessionCrisisDetected = true;
      final bookedCounsellorIds = await _fetchUserBookedCounsellors();
      await _crisisService.logCrisisAlert(
        message: userText,
        severity: 'tier1',
        sessionId: _currentSessionId,
        bookedCounsellorIds: bookedCounsellorIds,
        lastBookedCounsellorId: _uiLastBookedCounsellor?['id']?.toString(),
      );

      const crisisReply =
          'I hear you, and I want you to know you are not alone. Please reach out for immediate support right now. '
          'I can help you connect with a crisis hotline or a counselor.';

      final responseId = 'm_${DateTime.now().millisecondsSinceEpoch}';
      _history.add(
        ChatMessage(
          role: 'model',
          text: crisisReply,
          timestamp: DateTime.now(),
          messageId: responseId,
          isCrisisResponse: true,
        ),
      );
      await _saveSession();

      return ChatResult(
        reply: crisisReply,
        userEmotion: emotion,
        stressLevel: stressLevel,
        isTier1Crisis: true,
        suggestions: _buildAdaptiveSuggestions(
          userText: userText,
          crisis: crisis,
          isKnowledgeQuery: false,
          isDirectRecommendationRequest: false,
          isVideoOnlyRequest: false,
        ),
        showScopeDisclaimer: !_scopeDisclaimerShown,
        showConsentReminder: _showConsentReminder,
        responseId: responseId,
      );
    }

    if (crisis.tier2) {
      _clearKnowledgeThread();
      _sessionCrisisDetected = true;
      final bookedCounsellorIds = await _fetchUserBookedCounsellors();
      await _crisisService.logCrisisAlert(
        message: userText,
        severity: 'tier2',
        sessionId: _currentSessionId,
        bookedCounsellorIds: bookedCounsellorIds,
        lastBookedCounsellorId: _uiLastBookedCounsellor?['id']?.toString(),
      );
    }

    // Step 2: RAG and emotional loop routing.
    if (isEmotionalPivot) {
      _clearKnowledgeThread();
    }

    if (isKnowledgeQuery) {
      final topic = _knowledgeService.inferTopic(userText);
      if (topic != null) {
        final doc = await _knowledgeService.fetchKnowledgeDocumentByTopic(
          topic,
        );
        if (doc != null) {
          final knowledgeResponse = _startKnowledgeThreadFromDoc(doc);
          return _buildKnowledgeResult(
            userText: userText,
            knowledgeResponse: _buildEmotionalizedKnowledgeReply(
              userText,
              knowledgeResponse,
            ),
            emotion: emotion,
            stressLevel: stressLevel,
          );
        }
      }

      final knowledgeResponse = await _knowledgeService.fetchKnowledgeResponse(
        userText,
      );
      if (knowledgeResponse != null) {
        return _buildKnowledgeResult(
          userText: userText,
          knowledgeResponse: _buildEmotionalizedKnowledgeReply(
            userText,
            knowledgeResponse,
          ),
          emotion: emotion,
          stressLevel: stressLevel,
        );
      }
      if (useLocalFallback) {
        return _buildKnowledgeResult(
          userText: userText,
          knowledgeResponse: _buildEmotionalizedKnowledgeReply(
            userText,
            _buildLocalKnowledgeResponse(userText),
          ),
          emotion: emotion,
          stressLevel: stressLevel,
        );
      }
    }

    if (isKnowledgeContinuation &&
        _hasActiveKnowledgeThread &&
        !isEmotionalPivot) {
      final continuation = _continueKnowledgeThread();
      return _buildKnowledgeResult(
        userText: userText,
        knowledgeResponse: _buildEmotionalizedKnowledgeReply(
          userText,
          continuation,
        ),
        emotion: emotion,
        stressLevel: stressLevel,
      );
    }

    // Step 3: Get recommendations
    final isDirectRecommendationRequest = _isDirectRecommendationRequest(
      userText,
    );
    final isVideoOnlyRequest = _isVideoOnlyRecommendationRequest(userText);
    final isCounselorOnlyRequest = _isCounselorOnlyRequest(userText);
    final shouldRecommend =
        !crisis.tier1 &&
        !crisis.tier2 &&
        (isDirectRecommendationRequest ||
            (_userContextSummary['stressLevel'] == 'high') ||
            (_userContextSummary['anxietyLevel'] == 'high'));

    final crisisCounsellorOnly = crisis.tier2;
    // Fetch counselors: always for crisis, for direct requests unless video-only
    final counselors =
        (crisisCounsellorOnly || (shouldRecommend && !isVideoOnlyRequest))
        ? await _recommendationService.getRecommendedCounselors(
            _userContextSummary,
          )
        : const [];
    // Fetch resources: skip when counselor-only is requested
    final resources =
        (!crisis.tier1 && !crisis.tier2) &&
            (shouldRecommend || isVideoOnlyRequest) &&
            !isCounselorOnlyRequest
        ? await _recommendationService.getRecommendedResources(
            _userContextSummary,
          )
        : const [];
    final lastBookedCounsellor = (shouldRecommend || crisis.tier2)
        ? await _fetchLastBookedCounsellor()
        : null;
    final effectiveBookedCounsellor =
        lastBookedCounsellor ??
        (counselors.isNotEmpty ? counselors.first : null);

    if (useLocalFallback) {
      return _buildLocalRouteAwareResult(
        userText: userText,
        emotion: emotion,
        stressLevel: stressLevel,
        crisis: crisis,
        isKnowledgeQuery: isKnowledgeQuery,
        isVideoOnlyRequest: isVideoOnlyRequest,
        counselors: List<Map<String, dynamic>>.from(counselors),
        resources: List<Map<String, dynamic>>.from(resources),
        lastBookedCounsellor: effectiveBookedCounsellor,
      );
    }

    // Step 4: Send enriched prompt to AI
    try {
      final enrichedText = _buildEnrichedPrompt(userText, crisis);
      final response = await _session!.sendMessage(Content.text(enrichedText));

      var reply =
          response.text ??
          'I am here with you. Could you share a little more about what feels hardest right now?';

      reply = ChatEmotionalizationService.instance.finalizeReplyForTone(
        reply: reply,
        userName: (_userContextSummary['userName'] as String?) ?? 'Sanuji',
        toneMode: _toneMode.name,
      );
      reply = _applyEthicalSafetyFilter(reply);
      if (_looksLikeGenericSupportReply(reply) || isEmotionalPivot) {
        reply = _buildRouteSpecificReply(
          userText: userText,
          crisis: crisis,
          isKnowledgeQuery: isKnowledgeQuery,
          isDirectRecommendationRequest: isDirectRecommendationRequest,
          isVideoOnlyRequest: isVideoOnlyRequest,
        );
      }

      final responseId = 'm_${DateTime.now().millisecondsSinceEpoch}';
      _history.add(
        ChatMessage(
          role: 'model',
          text: reply,
          timestamp: DateTime.now(),
          messageId: responseId,
          isCrisisResponse: crisis.tier2,
        ),
      );

      _updateSessionMemory();
      await _saveSession();

      final showDisclaimer = !_scopeDisclaimerShown;
      _scopeDisclaimerShown = true;

      return ChatResult(
        reply: reply,
        userEmotion: emotion,
        stressLevel: stressLevel,
        isTier2Crisis: crisis.tier2,
        suggestions: _buildAdaptiveSuggestions(
          userText: userText,
          crisis: crisis,
          isKnowledgeQuery: isKnowledgeQuery,
          isDirectRecommendationRequest: isDirectRecommendationRequest,
          isVideoOnlyRequest: isVideoOnlyRequest,
        ),
        recommendedCounselors: List<Map<String, dynamic>>.from(counselors),
        recommendedResources: List<Map<String, dynamic>>.from(resources),
        lastBookedCounsellor: effectiveBookedCounsellor,
        showScopeDisclaimer: showDisclaimer,
        showConsentReminder: _showConsentReminder,
        responseId: responseId,
      );
    } catch (e) {
      debugPrint('AI response error: $e');
      return _buildLocalRouteAwareResult(
        userText: userText,
        emotion: emotion,
        stressLevel: stressLevel,
        crisis: crisis,
        isKnowledgeQuery: isKnowledgeQuery,
        isVideoOnlyRequest: isVideoOnlyRequest,
        counselors: List<Map<String, dynamic>>.from(counselors),
        resources: List<Map<String, dynamic>>.from(resources),
        lastBookedCounsellor: effectiveBookedCounsellor,
      );
    }
  }

  List<String> _buildAdaptiveSuggestions({
    required String userText,
    required ({bool tier1, bool tier2}) crisis,
    required bool isKnowledgeQuery,
    required bool isDirectRecommendationRequest,
    required bool isVideoOnlyRequest,
  }) {
    if (crisis.tier1) {
      return const [
        'Call crisis hotline',
        'Contact your counsellor',
        'Reach a trusted person',
        'Find nearest hospital',
      ];
    }

    if (crisis.tier2) {
      return const [
        'Contact your counsellor',
        'Call crisis hotline',
        'Grounding exercise',
        'Breathing technique',
      ];
    }

    if (isVideoOnlyRequest) {
      return const [
        'Play another video',
        'Show calming videos',
        'Grounding exercise',
        'Breathing technique',
      ];
    }

    if (_isCounselorOnlyRequest(userText)) {
      return const [
        'Book a session',
        'Show another counsellor',
        'Show a helpful video',
        'Grounding exercise',
      ];
    }

    if (isDirectRecommendationRequest) {
      return const [
        'Show a counsellor',
        'Show a helpful video',
        'Book a session',
        'Grounding exercise',
      ];
    }

    if (isKnowledgeQuery) {
      return const [
        'Continue',
        'Show next step',
        'Breathing technique',
        'Talk to a counsellor',
      ];
    }

    return _personalizationService.generateSuggestionChips(
      _userContextSummary,
      _history,
    );
  }

  String _buildEnrichedPrompt(
    String userText,
    ({bool tier1, bool tier2}) crisis,
  ) {
    final buffer = StringBuffer()
      ..writeln(userText)
      ..writeln()
      ..writeln('Session memory: $_sessionMemory')
      ..writeln('Context: ${_runningContextWindow()}');

    if (crisis.tier2) {
      buffer.writeln('User in distress - respond with heightened empathy.');
    }

    return buffer.toString();
  }

  String _runningContextWindow() {
    final recent = _history.length > 4
        ? _history.skip(_history.length - 4)
        : _history;
    return recent
        .map(
          (m) =>
              '${m.role}: ${m.text.length > 80 ? m.text.substring(0, 80) : m.text}',
        )
        .join(' | ');
  }

  void _updateSessionMemory() {
    if (_history.length % 3 == 0) {
      final recentKey = _history
          .where((m) => m.isUser)
          .take(3)
          .map((m) => m.text)
          .join('. ');
      _sessionMemory = recentKey.length > 200
          ? '${recentKey.substring(0, 200)}...'
          : recentKey;
    }
  }

  String _applyEthicalSafetyFilter(String text) {
    final lower = text.toLowerCase();

    if ((lower.contains('you have ') && lower.contains('disorder')) ||
        lower.contains('diagnosis')) {
      return 'I cannot provide medical diagnosis, but I can help you explore your feelings safely.';
    }

    if (lower.contains('harm') || lower.contains('hurt yourself')) {
      return 'I cannot provide that guidance, but I\'m here to support you with safer alternatives.';
    }

    if (lower.contains('manipulat') || lower.contains('control')) {
      return 'I want to help you build autonomy and healthy relationships.';
    }

    return text;
  }

  bool get _hasActiveKnowledgeThread =>
      (_activeKnowledgeTopic ?? '').isNotEmpty &&
      _activeKnowledgeSteps.isNotEmpty;

  void _clearKnowledgeThread() {
    _activeKnowledgeTopic = null;
    _activeKnowledgeTitle = '';
    _activeKnowledgeSteps = <String>[];
    _activeKnowledgeStepCursor = 0;
  }

  bool _isKnowledgeContinuationRequest(String userText) {
    final lower = userText.toLowerCase().trim();
    return lower == 'continue' ||
        lower == 'okay continue.' ||
        lower == 'okay continue' ||
        lower == 'what next?' ||
        lower == 'what next' ||
        lower == 'whats next' ||
        lower == 'what\'s next?' ||
        lower == 'what\'s next' ||
        lower == 'next' ||
        lower.contains('go on') ||
        lower.contains('continue') ||
        lower.contains('next step');
  }

  bool _isEmotionalPivotMessage(String userText) {
    final lower = userText.toLowerCase();
    return lower.contains('feel really low') ||
        lower.contains('just need someone to listen') ||
        lower.contains('exhausted') ||
        lower.contains('discouraged') ||
        lower.contains('pointless') ||
        lower.contains('alone') ||
        lower.contains('low today') ||
        lower.contains('i feel low');
  }

  String _startKnowledgeThreadFromDoc(Map<String, dynamic> doc) {
    _activeKnowledgeTopic = (doc['topic'] ?? doc['category'] ?? '')
        .toString()
        .trim();
    _activeKnowledgeTitle = (doc['title'] ?? doc['topic'] ?? 'Guidance')
        .toString()
        .trim();
    final stepsRaw = doc['steps'] ?? doc['content'] ?? const [];
    _activeKnowledgeSteps = (stepsRaw is List)
        ? stepsRaw
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList()
        : <String>[stepsRaw.toString()];
    _activeKnowledgeStepCursor = 0;

    final description =
        (doc['description'] ?? doc['intro'] ?? 'Here is a practical approach:')
            .toString()
            .trim();
    final duration = (doc['duration'] ?? '5-10 minutes').toString().trim();
    final chunkEnd = _activeKnowledgeSteps.length >= 3
        ? 3
        : _activeKnowledgeSteps.length;

    final lines = <String>[];
    lines.add('**$_activeKnowledgeTitle** ($duration)');
    if (description.isNotEmpty) {
      lines.add('');
      lines.add(description);
    }
    if (chunkEnd > 0) {
      lines.add('');
      lines.add('**Steps to start now:**');
      for (int i = 0; i < chunkEnd; i++) {
        lines.add('${i + 1}. ${_activeKnowledgeSteps[i]}');
      }
      _activeKnowledgeStepCursor = chunkEnd;
    }
    return lines.join('\n');
  }

  String _continueKnowledgeThread() {
    if (_activeKnowledgeSteps.isEmpty) {
      return 'Let\'s continue gently. What part do you want to focus on next?';
    }

    if (_activeKnowledgeStepCursor >= _activeKnowledgeSteps.length) {
      return 'You\'ve completed the core steps for $_activeKnowledgeTitle. Next, repeat this once more today and notice one small body change (breath, muscle tension, or heartbeat).';
    }

    final start = _activeKnowledgeStepCursor;
    final end = (start + 2) > _activeKnowledgeSteps.length
        ? _activeKnowledgeSteps.length
        : (start + 2);

    final lines = <String>['**Next steps:**'];
    for (int i = start; i < end; i++) {
      lines.add('${i + 1}. ${_activeKnowledgeSteps[i]}');
    }
    _activeKnowledgeStepCursor = end;

    if (_activeKnowledgeStepCursor >= _activeKnowledgeSteps.length) {
      lines.add('');
      lines.add(
        'You are doing well. After this round, take 30 seconds to rate your calm from 1 to 10.',
      );
    }

    return lines.join('\n');
  }

  String _buildEmotionalizedKnowledgeReply(
    String userText,
    String knowledgeBody,
  ) {
    final name =
        ((_userContextSummary['userName'] as String?)?.trim().isNotEmpty ??
            false)
        ? (_userContextSummary['userName'] as String).trim()
        : 'Sanuji';

    return '$name, thank you for sharing this.\n'
        'It makes sense that this feels heavy right now, and we can take it one step at a time.\n\n'
        '$knowledgeBody\n\n'
        'Which step feels easiest to begin with right now?\n'
        'Try one small step first and tell me how your body feels after it.';
  }

  ChatResult _buildKnowledgeResult({
    required String userText,
    required String knowledgeResponse,
    required EmotionProfile emotion,
    required int stressLevel,
  }) {
    final responseId = 'm_${DateTime.now().millisecondsSinceEpoch}';
    _history.add(
      ChatMessage(
        role: 'model',
        text: knowledgeResponse,
        timestamp: DateTime.now(),
        messageId: responseId,
      ),
    );
    _updateSessionMemory();
    return ChatResult(
      reply: knowledgeResponse,
      userEmotion: emotion,
      stressLevel: stressLevel,
      suggestions: _buildAdaptiveSuggestions(
        userText: userText,
        crisis: (tier1: false, tier2: false),
        isKnowledgeQuery: true,
        isDirectRecommendationRequest: false,
        isVideoOnlyRequest: false,
      ),
      responseId: responseId,
    );
  }

  String _buildLocalKnowledgeResponse(String userText) {
    final name =
        ((_userContextSummary['userName'] as String?)?.trim().isNotEmpty ??
            false)
        ? (_userContextSummary['userName'] as String).trim()
        : 'Sanuji';
    final lower = userText.toLowerCase();

    if (lower.contains('breathing') || lower.contains('anxiety')) {
      return 'Sanuji, let\'s do a short anxiety breathing reset now:\n'
          '1. Inhale for 4 counts\n'
          '2. Hold for 4 counts\n'
          '3. Exhale for 6 counts\n'
          '4. Repeat for 5 rounds\n\n'
          'If your thoughts are racing, place one hand on your chest and follow the exhale slowly.';
    }

    if (lower.contains('sleep')) {
      return 'Sanuji, here is a short sleep reset for tonight:\n'
          '1. No bright screens for 30 minutes before bed\n'
          '2. Do 4-7-8 breathing for 4 rounds\n'
          '3. Write one line to offload thoughts\n'
          '4. Keep room cool and lights dim\n\n'
          'If you want, I can guide a 2-minute wind-down now.';
    }

    if (lower.contains('story')) {
      return 'Sanuji, here is a short calming story: You are walking slowly on a quiet beach at sunset, each wave taking away one worry, each breath bringing steady calm back into your body. You reach a warm lighted space, sit down, and feel safe. Stay with that image for 60 seconds and breathe slowly.';
    }

    return '$name, here is a practical next step: choose one small calming action, do it for 3 minutes, then tell me how your body feels.';
  }

  ChatResult _buildLocalRouteAwareResult({
    required String userText,
    required EmotionProfile emotion,
    required int stressLevel,
    required ({bool tier1, bool tier2}) crisis,
    required bool isKnowledgeQuery,
    required bool isVideoOnlyRequest,
    required List<Map<String, dynamic>> counselors,
    required List<Map<String, dynamic>> resources,
    Map<String, dynamic>? lastBookedCounsellor,
  }) {
    final directRecommendation = _isDirectRecommendationRequest(userText);

    var reply = _buildRouteSpecificReply(
      userText: userText,
      crisis: crisis,
      isKnowledgeQuery: isKnowledgeQuery,
      isDirectRecommendationRequest: directRecommendation,
      isVideoOnlyRequest: isVideoOnlyRequest,
    );

    if (reply.trim().isEmpty) {
      reply = ChatPersonalizationService.instance.buildQuickActionReply(
        userText,
        emotion.dominantEmotion,
      );
    }

    final responseId = 'm_${DateTime.now().millisecondsSinceEpoch}';
    _history.add(
      ChatMessage(
        role: 'model',
        text: reply,
        timestamp: DateTime.now(),
        messageId: responseId,
        isCrisisResponse: crisis.tier2,
      ),
    );
    _updateSessionMemory();

    return ChatResult(
      reply: reply,
      userEmotion: emotion,
      stressLevel: stressLevel,
      isTier2Crisis: crisis.tier2,
      suggestions: _buildAdaptiveSuggestions(
        userText: userText,
        crisis: crisis,
        isKnowledgeQuery: isKnowledgeQuery,
        isDirectRecommendationRequest: directRecommendation,
        isVideoOnlyRequest: isVideoOnlyRequest,
      ),
      recommendedCounselors: counselors,
      recommendedResources: resources,
      lastBookedCounsellor: lastBookedCounsellor,
      responseId: responseId,
    );
  }

  bool _looksLikeGenericSupportReply(String reply) {
    final lower = reply.toLowerCase();
    return lower.contains("i'm here to support you") ||
        lower.contains('i am here to support you') ||
        (lower.contains('explore what\'s on your mind') &&
            lower.contains('practical coping tips'));
  }

  bool _isEventMessage(String userText) {
    final lower = userText.toLowerCase();
    return lower.contains('appointment') ||
        lower.contains('doctor') ||
        lower.contains('exam') ||
        lower.contains('deadline') ||
        lower.contains('trip') ||
        lower.contains('travel');
  }

  bool _isDistressMessage(String userText) {
    final lower = userText.toLowerCase();
    return lower.contains('overwhelm') ||
        lower.contains('can\'t slow') ||
        lower.contains('cant slow') ||
        lower.contains('racing thoughts') ||
        lower.contains('falling apart') ||
        lower.contains('anxious');
  }

  String _buildRouteSpecificReply({
    required String userText,
    required ({bool tier1, bool tier2}) crisis,
    required bool isKnowledgeQuery,
    required bool isDirectRecommendationRequest,
    required bool isVideoOnlyRequest,
  }) {
    final name =
        ((_userContextSummary['userName'] as String?)?.trim().isNotEmpty ??
            false)
        ? (_userContextSummary['userName'] as String).trim()
        : 'Sanuji';

    if (crisis.tier1) {
      return 'Sanuji, I hear you and you are not alone. Please reach immediate support now. I can help you contact a crisis hotline and your counsellor right away.';
    }

    if (isKnowledgeQuery) {
      return _buildLocalKnowledgeResponse(userText);
    }

    if (isDirectRecommendationRequest) {
      if (isVideoOnlyRequest) {
        return '$name, I found a helpful video for you. I\'m showing it below so you can play it right away.';
      }
      if (_isCounselorOnlyRequest(userText)) {
        return '$name, I found a counsellor for you. You can view their profile and book a session below.';
      }
      return '$name, I found support options for you. I\'m showing a counselor and a helpful video/resource card below so you can take action now.';
    }

    if (_isEventMessage(userText)) {
      return '$name, I saved this event and set follow-up reminders for you. I\'ll check in before and after it so you feel supported.';
    }

    if (crisis.tier2 || _isDistressMessage(userText)) {
      return '$name, thank you for sharing this with me.\n'
          'It makes complete sense that this feels overwhelming right now.\n'
          'Would you like to tell me what part feels hardest in this moment?\n'
          'For now, try 4-4-6 breathing for five rounds and loosen your shoulders as you exhale.\n'
          'You are doing the right thing by reaching out, and I\'m here with you step by step.';
    }

    return '$name, I\'m with you. Tell me what feels most important right now, and we\'ll work through it step by step.';
  }

  // -------- Session Persistence --------

  Future<void> _saveSession() async => await _sessionService.saveSession(
    sessionId: _currentSessionId ?? '',
    startTime: _sessionStartAt ?? DateTime.now(),
    messages: _history,
    title: _sessionTitle,
    crisisDetected: _sessionCrisisDetected,
    sessionMemory: _sessionMemory,
  );

  String get _sessionTitle {
    if (_history.isEmpty) return 'Chat session';
    final firstUserMsgs = _history.where((m) => m.isUser).toList();
    if (firstUserMsgs.isEmpty) return 'Chat session';
    final firstUserMsg = firstUserMsgs.first;
    return _sessionService.buildSessionTitle(firstUserMsg.text);
  }

  Future<List<ChatSessionSummary>> getChatSessions() =>
      _sessionService.getChatSessions();

  Future<List<ChatMessage>> loadSessionMessages(String sessionId) =>
      _sessionService.loadSessionMessages(sessionId);

  Future<void> deleteSession(String sessionId) =>
      _sessionService.deleteSession(sessionId);

  Future<Map<String, dynamic>> loadSessionUiState(String sessionId) =>
      _sessionService.loadSessionUiState(sessionId);

  Future<void> persistSessionUiState({required ChatResult result}) async {
    if ((_currentSessionId ?? '').isEmpty) return;

    if (result.isTier1Crisis || result.isTier2Crisis) {
      _uiShowHelplines = true;
      if (result.responseId != null && result.responseId!.isNotEmpty) {
        _uiCrisisAnchorIds.add(result.responseId!);
      }
    }

    if (result.responseId != null &&
        result.responseId!.isNotEmpty &&
        (result.recommendedCounselors.isNotEmpty ||
            result.recommendedResources.isNotEmpty)) {
      _uiRecommendationAnchors.removeWhere(
        (a) => (a['responseId']?.toString() ?? '') == result.responseId,
      );
      _uiRecommendationAnchors.add({
        'responseId': result.responseId!,
        'counselors': result.recommendedCounselors,
        'resources': result.recommendedResources,
      });
    }

    _uiLastBookedCounsellor = result.lastBookedCounsellor;

    await _sessionService.saveSessionUiState(
      sessionId: _currentSessionId!,
      recommendationAnchors: _uiRecommendationAnchors,
      crisisAnchorIds: _uiCrisisAnchorIds.toList(),
      showHelplines: _uiShowHelplines,
      lastBookedCounsellor: _uiLastBookedCounsellor,
    );
  }

  Future<void> saveFeedback({
    required String sessionId,
    required String messageId,
    required int rating,
  }) => _sessionService.saveFeedback(
    sessionId: sessionId,
    messageId: messageId,
    rating: rating,
  );

  void clearSession() {
    _history.clear();
    _sessionMemory = '';
    _sessionCrisisDetected = false;
    _scopeDisclaimerShown = false;
    _uiRecommendationAnchors.clear();
    _uiCrisisAnchorIds.clear();
    _uiShowHelplines = false;
    _uiLastBookedCounsellor = null;
    _clearKnowledgeThread();
    _currentSessionId = null;
    _sessionStartAt = null;
    _session = null;
  }

  // -------- Crisis Response Helpers --------

  Future<List<String>> _fetchUserBookedCounsellors() async {
    if (_uid == 'anonymous') return [];
    try {
      final snap = await _firestore
          .collection('bookings')
          .where('userId', isEqualTo: _uid)
          .where('status', isEqualTo: 'confirmed')
          .get();
      final counsellorIds = <String>{};
      for (final doc in snap.docs) {
        final counsellorId =
            doc.data()['counselorId'] ?? doc.data()['counsellorId'];
        if (counsellorId != null) {
          counsellorIds.add(counsellorId.toString());
        }
      }
      return counsellorIds.toList();
    } catch (e) {
      debugPrint('Fetch booked counsellours error: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> _fetchLastBookedCounsellor() async {
    if (_uid == 'anonymous') return null;
    try {
      final snap = await _firestore
          .collection('bookings')
          .where('userId', isEqualTo: _uid)
          .where('status', isEqualTo: 'confirmed')
          .limit(20)
          .get();
      if (snap.docs.isEmpty) return null;

      final docs = snap.docs.toList();
      docs.sort((a, b) {
        final aAt = a.data()['createdAt'];
        final bAt = b.data()['createdAt'];
        final aDate = aAt is Timestamp
            ? aAt.toDate()
            : DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = bAt is Timestamp
            ? bAt.toDate()
            : DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });

      final latest = docs.first.data();
      return {
        'id': (latest['counselorId'] ?? latest['counsellorId'] ?? '')
            .toString(),
        'profileId': (latest['counselorId'] ?? latest['counsellorId'] ?? '')
            .toString(),
        'name':
            (latest['counselorName'] ??
                    latest['counsellorName'] ??
                    'Your Counsellor')
                .toString(),
        'specialization': (latest['specialization'] ?? '').toString(),
      };
    } catch (e) {
      debugPrint('Fetch last booked counsellor error: $e');
      return null;
    }
  }

  bool _isDirectRecommendationRequest(String userText) {
    final lower = userText.toLowerCase();
    return lower.contains('counselor') ||
        lower.contains('counsellor') ||
        lower.contains('therapist') ||
        lower.contains('need help') ||
        lower.contains('professional') ||
        lower.contains('video') ||
        lower.contains('resource') ||
        lower.contains('meditation') ||
        lower.contains('audio') ||
        lower.contains('helpful');
  }

  bool _isVideoOnlyRecommendationRequest(String userText) {
    final lower = userText.toLowerCase();
    final asksForVideo =
        lower.contains('video') ||
        lower.contains('watch') ||
        lower.contains('play');
    final asksForCounselor =
        lower.contains('counselor') ||
        lower.contains('counsellor') ||
        lower.contains('therapist');
    return asksForVideo && !asksForCounselor;
  }

  bool _isCounselorOnlyRequest(String userText) {
    final lower = userText.toLowerCase();
    final asksForCounselor =
        lower.contains('counselor') ||
        lower.contains('counsellor') ||
        lower.contains('therapist');
    final asksForVideo =
        lower.contains('video') ||
        lower.contains('watch') ||
        lower.contains('play') ||
        lower.contains('resource') ||
        lower.contains('meditation') ||
        lower.contains('audio');
    return asksForCounselor && !asksForVideo;
  }

  Future<void> _extractAndSavePersonalizationFacts(String userText) async {
    if (_uid == 'anonymous') return;
    try {
      final lower = userText.toLowerCase();
      final facts = <String, dynamic>{};

      // Extract preferences
      if (lower.contains('prefer') || lower.contains('i like')) {
        facts['preference_stated'] = true;
        if (lower.contains('short')) {
          facts['reply_preference'] = 'short';
        }
        if (lower.contains('long')) {
          facts['reply_preference'] = 'long';
        }
        if (lower.contains('detailed')) {
          facts['reply_preference'] = 'detailed';
        }
      }

      if (lower.contains('hate') ||
          lower.contains('dislike') ||
          lower.contains('don\'t like')) {
        facts['dislike_stated'] = true;
        if (lower.contains('morning')) {
          facts['dislike_time'] = 'morning';
        }
        if (lower.contains('night')) {
          facts['dislike_time'] = 'night';
        }
        if (lower.contains('evening')) {
          facts['dislike_time'] = 'evening';
        }
      }

      // Extract goals and concerns
      if (lower.contains('goal') ||
          lower.contains('want to') ||
          lower.contains('wish to') ||
          lower.contains('trying to')) {
        facts['has_goal'] = true;
        if (lower.contains('better at')) {
          facts['improvement_goal'] = true;
        }
        if (lower.contains('presentation') ||
            lower.contains('public speaking')) {
          facts['goal_domain'] = 'public_speaking';
        }
        if (lower.contains('sleep')) {
          facts['goal_domain'] = 'sleep';
        }
        if (lower.contains('anxiety') || lower.contains('anxious')) {
          facts['goal_domain'] = 'anxiety_management';
        }
        if (lower.contains('stress')) {
          facts['goal_domain'] = 'stress_management';
        }
      }

      // Extract concerns
      if (lower.contains('anxiety') || lower.contains('anxious')) {
        facts['concern_anxiety'] = true;
      }
      if (lower.contains('depression') || lower.contains('depressed')) {
        facts['concern_depression'] = true;
      }
      if (lower.contains('loneliness') || lower.contains('alone')) {
        facts['concern_loneliness'] = true;
      }
      if (lower.contains('sleep') || lower.contains('insomnia')) {
        facts['concern_sleep'] = true;
      }

      if (facts.isNotEmpty) {
        // Save to personalization collection
        await _firestore
            .collection('users')
            .doc(_uid)
            .collection('personalization')
            .doc('extracted_facts')
            .set({
              ...facts,
              'updatedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));
        debugPrint('Personalization facts extracted and saved: $facts');
      }
    } catch (e) {
      debugPrint('Personalization facts extraction error: $e');
    }
  }

  // -------- Legacy compatibility methods --------

  @visibleForTesting
  static ({bool tier1, bool tier2}) assessCrisisStaticForTest(String text) {
    final lower = text.toLowerCase();
    final tier1 = ChatCrisisService.tier1Keywords.any(lower.contains);
    if (tier1) return (tier1: true, tier2: false);
    final tier2 =
        ChatCrisisService.tier2Keywords.any(lower.contains) ||
        ChatCrisisService.tier2EscalationPhrases.any(lower.contains);
    return (tier1: false, tier2: tier2);
  }

  @visibleForTesting
  static String normalizeLevelStaticForTest(String level) {
    final lower = level.toLowerCase().trim();
    if (lower == 'high') return 'high';
    if (lower == 'low') return 'low';
    return 'moderate';
  }

  @visibleForTesting
  static String psychoeducationSnippetStaticForTest(String text) {
    final lower = text.toLowerCase();
    var key = 'stress';
    if (lower.contains('anx')) {
      key = 'anxiety';
    } else if (lower.contains('lonel') || lower.contains('alone')) {
      key = 'loneliness';
    } else if (lower.contains('sleep') || lower.contains('insomnia')) {
      key = 'sleep';
    } else if (lower.contains('grief') || lower.contains('loss')) {
      key = 'grief';
    }
    return ChatKnowledgeService.psychoeducationSnippets[key] ?? '';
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
        'Emergency support',
        'Contact trusted person',
        'Find nearest hospital',
      ];
    }

    if (tier2) {
      return const [
        'Talk to a counselor',
        'Grounding exercise',
        'Reach out to a friend',
        'Breathing technique',
      ];
    }

    if (emotion.dominantEmotion.toLowerCase().contains('anx')) {
      return const [
        'Anxiety management tips',
        'Grounding exercise',
        'Stress relief breathing',
        'Talk to a counselor',
      ];
    }

    return const [
      'Help me sleep better',
      'Anxiety management tips',
      'Tell me a story',
      'Mood-lifting activity',
    ];
  }

  @visibleForTesting
  Future<List<Map<String, dynamic>>> getRecommendedCounselors() async =>
      await _recommendationService.getRecommendedCounselors(
        _userContextSummary,
      );

  @visibleForTesting
  Future<List<Map<String, dynamic>>> getRecommendedResources() async =>
      await _recommendationService.getRecommendedResources(_userContextSummary);

  Future<void> saveCurrentSession() => _saveSession();

  Future<String> getOpeningGreeting() async {
    if (_session == null) await startSession();

    final name = (userContextSummary['userName'] as String?) ?? 'Sanuji';
    final unresolved = List<String>.from(
      userContextSummary['unresolvedConcerns'] as List? ?? const [],
    );

    final greeting = unresolved.isNotEmpty
        ? 'Hi $name, we talked about "${unresolved.first}" last time. How has that been?'
        : 'Hi $name, I am glad you are here. How are you feeling today?';

    _history.add(
      ChatMessage(
        role: 'model',
        text: greeting,
        timestamp: DateTime.now(),
        messageId: 'm_${DateTime.now().millisecondsSinceEpoch}',
      ),
    );
    // Do NOT save here — saving a greeting-only session gives every entry
    // a generic "Chat session" title because no user message exists yet.
    // The session will be saved properly after the user sends their first
    // message (which provides a meaningful title).
    return greeting;
  }
}
