import 'dart:async';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:url_launcher/url_launcher.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/chat_service.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen>
    with TickerProviderStateMixin {
  // ── Colors ────────────────────────────────────────────────────────────────
  static const Color _navy = Color(0xFF0E365E);
  static const Color _teal = Color(0xFF00BFA5);
  static const Color _softTeal = Color(0xFF26A69A);
  static const Color _bg = Color(0xFFF8FAFF);
  static const Color _lavender = Color(0xFFF1F4FF);

  // ── Services / controllers ─────────────────────────────────────────────
  final ChatService _chatService = ChatService();
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  // ── State ─────────────────────────────────────────────────────────────────
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _sessionStarted = false;
  bool _showScopeDisclaimer = false;
  bool _showConsentReminder = false;
  List<String> _dynamicSuggestions = const [];
  List<Map<String, dynamic>> _recommendedCounselors = const [];
  List<Map<String, dynamic>> _recommendedResources = const [];
  final Set<String> _ratedMessageIds = <String>{};
  ToneMode _selectedTone = ToneMode.friendly;

  // Voice input
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _speechAvailable = false;
  bool _isListening = false;

  // Crisis helplines banner
  bool _showHelplines = false;

  // Crisis keywords — mirrors chat_service.dart
  static const List<String> _crisisKeywords = [
    'suicide',
    'kill myself',
    'end my life',
    'want to die',
    'self-harm',
    'hurt myself',
    'helpline',
    'crisis',
    'hopeless',
    'no reason to live',
  ];

  // Logo intro animation
  bool _showIntro = true;
  late AnimationController _introCtrl;
  late AnimationController _pulseCtrl; // continuous pulse for AppBar avatar
  late Animation<double> _logoScale;
  late Animation<double> _introFade;
  late Animation<Offset> _logoSlide; // friend slides up from below

  // History panel
  bool _showHistory = false;
  bool _historyLoading = false;
  List<ChatSessionSummary> _sessions = [];
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();

  // ── Lifecycle ─────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();

    _introCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _logoScale = CurvedAnimation(parent: _introCtrl, curve: Curves.elasticOut);
    _introFade = CurvedAnimation(parent: _introCtrl, curve: Curves.easeIn);
    _logoSlide = Tween<Offset>(
      begin: const Offset(0, 0.6),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _introCtrl, curve: Curves.easeOutCubic));

    // Play intro, then start session
    _introCtrl.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 1200), _beginSession);
    });

    // Initialise speech
    _initSpeech();
  }

  @override
  void dispose() {
    _introCtrl.dispose();
    _pulseCtrl.dispose();
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
    _speech.stop();
    super.dispose();
  }

  // ── Session management ────────────────────────────────────────────────────

  Future<void> _initSpeech() async {
    _speechAvailable = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (mounted) setState(() => _isListening = false);
        }
      },
      onError: (_) {
        if (mounted) setState(() => _isListening = false);
      },
    );
    if (mounted) setState(() {});
  }

  Future<void> _toggleVoice() async {
    if (!_speechAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Microphone not available on this device'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
    } else {
      setState(() => _isListening = true);
      await _speech.listen(
        onResult: (result) {
          setState(() {
            _inputCtrl.text = result.recognizedWords;
            _inputCtrl.selection = TextSelection.fromPosition(
              TextPosition(offset: _inputCtrl.text.length),
            );
          });
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 4),
        localeId: 'en_US',
      );
    }
  }

  bool _isCrisisMessage(String text) {
    final lower = text.toLowerCase();
    return _crisisKeywords.any((kw) => lower.contains(kw));
  }

  Future<void> _callHelpline(String tel) async {
    final uri = Uri.parse(tel);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _beginSession() async {
    try {
      await _chatService.startSession().timeout(
        const Duration(seconds: 6),
        onTimeout: () {},
      );

      final greeting = await _chatService.getOpeningGreeting();
      if (!mounted) return;
      _messages
        ..clear()
        ..add(
          ChatMessage(
            role: 'model',
            text: greeting,
            timestamp: DateTime.now(),
            messageId: 'm_${DateTime.now().millisecondsSinceEpoch}',
          ),
        );
    } catch (_) {
      // Session init failed — still dismiss intro so screen isn't stuck
    }
    if (!mounted) return;
    setState(() {
      _showIntro = false;
      _sessionStarted = true;
      _showConsentReminder = true;
    });
    _scrollToBottom();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _historyLoading = true;
      _showHistory = true;
    });
    final sessions = await _chatService.getChatSessions();
    if (!mounted) return;
    setState(() {
      _sessions = sessions;
      _historyLoading = false;
    });
  }

  Future<void> _openSession(ChatSessionSummary session) async {
    final msgs = await _chatService.loadSessionMessages(session.sessionId);
    if (!mounted) return;
    setState(() {
      _messages
        ..clear()
        ..addAll(msgs);
      _showHistory = false;
    });
    _scrollToBottom();
  }

  Future<void> _startNewChat() async {
    await _chatService.startSession();
    final greeting = await _chatService.getOpeningGreeting();
    if (!mounted) return;
    setState(() {
      _messages
        ..clear()
        ..add(
          ChatMessage(
            role: 'model',
            text: greeting,
            timestamp: DateTime.now(),
            messageId: 'm_${DateTime.now().millisecondsSinceEpoch}',
          ),
        );
      _showHistory = false;
      _showScopeDisclaimer = false;
      _showConsentReminder = true;
      _dynamicSuggestions = const [];
      _recommendedCounselors = const [];
      _recommendedResources = const [];
    });
    _scrollToBottom();
  }

  Future<void> _sendQuickMessage(String text) async {
    _inputCtrl.text = text;
    await _send();
  }

  Future<void> _submitFeedback({
    required String messageId,
    required int rating,
  }) async {
    final sessionId = _chatService.currentSessionId;
    if (sessionId == null) return;
    await _chatService.saveFeedback(
      sessionId: sessionId,
      messageId: messageId,
      rating: rating,
    );
    if (!mounted) return;
    setState(() {
      _ratedMessageIds.add(messageId);
    });
  }

  // ── Messaging ─────────────────────────────────────────────────────────────
  Future<void> _send() async {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty || _isLoading) return;

    _inputCtrl.clear();

    // Detect crisis keywords early to surface support cards immediately.
    if (_isCrisisMessage(text)) {
      setState(() => _showHelplines = true);
    }

    setState(() {
      _messages.add(
        ChatMessage(role: 'user', text: text, timestamp: DateTime.now()),
      );
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final result = await _chatService.sendMessage(text);
      if (!mounted) return;
      setState(() {
        _messages.add(
          ChatMessage(
            role: 'model',
            text: result.reply,
            timestamp: DateTime.now(),
            messageId: result.responseId,
          ),
        );
        _showHelplines = result.isTier1Crisis || result.isTier2Crisis;
        _showScopeDisclaimer = result.showScopeDisclaimer;
        _showConsentReminder = result.showConsentReminder;
        _dynamicSuggestions = result.suggestions;
        _recommendedCounselors = result.recommendedCounselors;
        _recommendedResources = result.recommendedResources;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add(
          ChatMessage(
            role: 'model',
            text:
                'I\'m having trouble connecting right now. '
                'Please try again in a moment.',
            timestamp: DateTime.now(),
          ),
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(child: _buildMessageList()),
              if (_showConsentReminder) _buildConsentReminder(),
              if (_showScopeDisclaimer) _buildScopeDisclaimer(),
              if (_isLoading) _buildTypingIndicator(),
              _buildInputBar(),
            ],
          ),
          if (_showIntro) _buildLogoIntro(),
          if (_showHistory) _buildHistoryPanel(),
        ],
      ),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: _navy,
      foregroundColor: Colors.white,
      titleSpacing: 8,
      centerTitle: false,
      title: Row(
        children: [
          // Pulsing animated bot avatar
          AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, __) {
              final pulse = 1.0 + _pulseCtrl.value * 0.12;
              return Stack(
                alignment: Alignment.center,
                children: [
                  // Outer pulse ring
                  Transform.scale(
                    scale: pulse,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _teal.withValues(
                            alpha: (1 - _pulseCtrl.value) * 0.6,
                          ),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  // Bot avatar
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: _teal.withValues(alpha: 0.25),
                    child: Image.asset(
                      'assets/images/App_Logo.png',
                      height: 22,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MindCare AI',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: _showIntro
          ? const [] // hide icons while welcome intro plays
          : [
              IconButton(
                icon: const Icon(Icons.history_rounded),
                tooltip: 'Past conversations',
                onPressed: _showHistory
                    ? () => setState(() => _showHistory = false)
                    : _loadHistory,
              ),
              PopupMenuButton<ToneMode>(
                tooltip: 'Select tone',
                initialValue: _selectedTone,
                onSelected: (mode) {
                  setState(() => _selectedTone = mode);
                  _chatService.setToneMode(mode);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: ToneMode.friendly,
                    child: Text('Friendly'),
                  ),
                  PopupMenuItem(
                    value: ToneMode.counselor,
                    child: Text('Counselor'),
                  ),
                  PopupMenuItem(
                    value: ToneMode.motivational,
                    child: Text('Motivational'),
                  ),
                ],
                icon: const Icon(Icons.tune_rounded),
              ),
              if (_sessionStarted)
                IconButton(
                  icon: const Icon(Icons.add_comment_rounded),
                  tooltip: 'New chat',
                  onPressed: _startNewChat,
                ),
            ],
    );
  }

  // ── Logo Intro (friend sliding in from below) ────────────────────────────
  Widget _buildLogoIntro() {
    return Container(
      color: _navy,
      child: FadeTransition(
        opacity: _introFade,
        child: Center(
          child: SlideTransition(
            position: _logoSlide,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ScaleTransition(
                  scale: _logoScale,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _teal.withValues(alpha: 0.15),
                      border: Border.all(color: _teal, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: _teal.withValues(alpha: 0.25),
                          blurRadius: 24,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Image.asset('assets/images/App_Logo.png'),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                RichText(
                  textAlign: TextAlign.center,
                  text: const TextSpan(
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                    children: [
                      TextSpan(text: "Hi! I'm "),
                      TextSpan(
                        text: 'MindCare',
                        style: TextStyle(color: Color(0xFF00BFA5)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "I'm here for you \u2014 always.",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 15,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Message list ──────────────────────────────────────────────────────────
  Widget _buildMessageList() {
    if (_messages.isEmpty && _sessionStarted) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.chat_bubble_outline_rounded,
                size: 52,
                color: _teal.withValues(alpha: 0.4),
              ),
              const SizedBox(height: 16),
              const Text(
                'How are you feeling today?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "I'm here to listen, support, and help you find clarity.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: _messages.length,
      itemBuilder: (context, i) => _buildBubble(_messages[i]),
    );
  }

  Widget _buildBubble(ChatMessage msg) {
    final isUser = msg.isUser;
    return Column(
      crossAxisAlignment: isUser
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Align(
          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.78,
            ),
            margin: const EdgeInsets.symmetric(vertical: 5),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isUser ? _navy : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(isUser ? 18 : 4),
                bottomRight: Radius.circular(isUser ? 4 : 18),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
              border: isUser
                  ? null
                  : Border.all(color: _teal.withValues(alpha: 0.15), width: 1),
            ),
            child: Text(
              msg.text,
              style: TextStyle(
                color: isUser ? Colors.white : _navy,
                fontSize: 15,
                height: 1.45,
              ),
            ),
          ),
        ),
        if (!isUser &&
            msg.messageId != null &&
            !_ratedMessageIds.contains(msg.messageId))
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 2, bottom: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Helpful?',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () =>
                      _submitFeedback(messageId: msg.messageId!, rating: 1),
                  child: const Icon(Icons.thumb_up_alt_outlined, size: 16),
                ),
                const SizedBox(width: 10),
                InkWell(
                  onTap: () =>
                      _submitFeedback(messageId: msg.messageId!, rating: -1),
                  child: const Icon(Icons.thumb_down_alt_outlined, size: 16),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildConsentReminder() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFFD54F)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, size: 16, color: _navy),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'By continuing, you agree this AI chat is for emotional support, not medical care.',
              style: TextStyle(fontSize: 12, color: _navy),
            ),
          ),
          TextButton(
            onPressed: () async {
              await _chatService.markConsentSeen();
              if (!mounted) return;
              setState(() => _showConsentReminder = false);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildScopeDisclaimer() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF90CAF9)),
      ),
      child: Row(
        children: [
          const Icon(Icons.health_and_safety_outlined, size: 16, color: _navy),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'I can support and guide you, but I cannot replace a licensed therapist or emergency services.',
              style: TextStyle(fontSize: 12, color: _navy),
            ),
          ),
          InkWell(
            onTap: () => setState(() => _showScopeDisclaimer = false),
            child: const Icon(Icons.close_rounded, size: 16, color: _navy),
          ),
        ],
      ),
    );
  }

  // ── Typing indicator ──────────────────────────────────────────────────────
  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(left: 24, bottom: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: _teal.withValues(alpha: 0.12),
            child: Image.asset('assets/images/App_Logo.png', height: 15),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _teal.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                _dot(0),
                const SizedBox(width: 4),
                _dot(150),
                const SizedBox(width: 4),
                _dot(300),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot(int delayMs) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.3, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
      builder: (_, v, __) => Opacity(
        opacity: v,
        child: Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: _softTeal, shape: BoxShape.circle),
        ),
      ),
    );
  }

  // ── Input bar ─────────────────────────────────────────────────────────────
  Widget _buildInputBar() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Crisis helpline cards (shown when crisis keywords detected) ────
        if (_showHelplines)
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.favorite_rounded,
                      color: Color(0xFFE57373),
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        'You\'re not alone. Reach out anytime:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0E365E),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _showHelplines = false),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _helplineCard(
                        'iCall',
                        '9152987821',
                        Icons.phone_rounded,
                        const Color(0xFF26A69A),
                        const Color(0xFFE8F5F3),
                        'tel:9152987821',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _helplineCard(
                        'Vandrevala',
                        '1860-2662-345',
                        Icons.support_agent_rounded,
                        const Color(0xFF4A90E2),
                        const Color(0xFFEBF3FD),
                        'tel:18602662345',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),

        if (_dynamicSuggestions.isNotEmpty)
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemBuilder: (_, i) {
                final item = _dynamicSuggestions[i];
                return ActionChip(
                  backgroundColor: _lavender,
                  side: BorderSide(color: _teal.withValues(alpha: 0.25)),
                  label: Text(item, style: const TextStyle(fontSize: 12)),
                  onPressed: () => _sendQuickMessage(item),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemCount: _dynamicSuggestions.length,
            ),
          ),

        if (_recommendedCounselors.isNotEmpty ||
            _recommendedResources.isNotEmpty)
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_recommendedCounselors.isNotEmpty)
                  _buildRecommendationStrip(
                    title: 'Counselors you can consider',
                    items: _recommendedCounselors,
                    icon: Icons.support_agent_rounded,
                  ),
                if (_recommendedResources.isNotEmpty)
                  _buildRecommendationStrip(
                    title: 'Helpful resources',
                    items: _recommendedResources,
                    icon: Icons.video_library_outlined,
                  ),
              ],
            ),
          ),

        // ── Text input row ──────────────────────────────────
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Mic button
              GestureDetector(
                onTap: _toggleVoice,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _isListening
                        ? const Color(0xFFE57373).withValues(alpha: 0.15)
                        : const Color(0xFFF1F4FF),
                    shape: BoxShape.circle,
                    border: _isListening
                        ? Border.all(color: const Color(0xFFE57373), width: 1.5)
                        : null,
                  ),
                  child: Icon(
                    _isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                    color: _isListening
                        ? const Color(0xFFE57373)
                        : const Color(0xFF0E365E),
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Text field
              Expanded(
                child: TextField(
                  controller: _inputCtrl,
                  minLines: 1,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    hintText: _isListening
                        ? 'Listening…'
                        : 'Share what\'s on your mind…',
                    hintStyle: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 14,
                    ),
                    filled: true,
                    fillColor: _lavender,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Send button
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                child: GestureDetector(
                  onTap: _send,
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: _isLoading ? Colors.grey.shade300 : _teal,
                    child: Icon(
                      Icons.send_rounded,
                      color: _isLoading ? Colors.grey : Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _helplineCard(
    String name,
    String number,
    IconData icon,
    Color iconColor,
    Color bgColor,
    String tel,
  ) {
    return GestureDetector(
      onTap: () => _callHelpline(tel),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: iconColor.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 14),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: iconColor,
                    ),
                  ),
                  Text(
                    number,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF555555),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationStrip({
    required String title,
    required List<Map<String, dynamic>> items,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _navy,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final item = items[i];
                final label = (item['name'] ?? item['title'] ?? 'Recommended')
                    .toString();
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _lavender,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _teal.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 14, color: _navy),
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: const TextStyle(fontSize: 12, color: _navy),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── History panel ─────────────────────────────────────────────────────────
  Widget _buildHistoryPanel() {
    final filtered = _sessions.where((s) {
      if (_searchQuery.isEmpty) return true;
      return s.preview.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Positioned.fill(
      child: GestureDetector(
        onTap: () => setState(() => _showHistory = false),
        child: Container(
          color: Colors.black.withValues(alpha: 0.35),
          child: GestureDetector(
            onTap: () {}, // prevent close on panel tap
            child: Align(
              alignment: Alignment.topLeft,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.85,
                height: double.infinity,
                color: Colors.white,
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Container(
                        color: _navy,
                        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.history_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Past Conversations',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: _startNewChat,
                              icon: const Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 18,
                              ),
                              label: const Text(
                                'New',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Search bar
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (v) => setState(() => _searchQuery = v),
                          decoration: InputDecoration(
                            hintText: 'Search conversations…',
                            hintStyle: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade400,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: Colors.grey,
                            ),
                            filled: true,
                            fillColor: _lavender,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      // Session list
                      Expanded(
                        child: _historyLoading
                            ? const Center(child: CircularProgressIndicator())
                            : filtered.isEmpty
                            ? Center(
                                child: Text(
                                  _sessions.isEmpty
                                      ? 'No past conversations yet'
                                      : 'No results for "$_searchQuery"',
                                  style: TextStyle(
                                    color: Colors.grey.shade400,
                                    fontSize: 14,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                itemCount: filtered.length,
                                separatorBuilder: (_, __) =>
                                    const Divider(height: 1, indent: 16),
                                itemBuilder: (_, i) {
                                  final s = filtered[i];
                                  return ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 4,
                                    ),
                                    leading: CircleAvatar(
                                      radius: 18,
                                      backgroundColor: _teal.withValues(
                                        alpha: 0.12,
                                      ),
                                      child: Text(
                                        _emotionEmoji(s.dominantEmotion),
                                        style: const TextStyle(fontSize: 18),
                                      ),
                                    ),
                                    title: Text(
                                      s.preview,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: _navy,
                                      ),
                                    ),
                                    subtitle: Text(
                                      _formatDate(s.updatedAt),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                    trailing: PopupMenuButton<String>(
                                      icon: const Icon(
                                        Icons.more_vert,
                                        size: 18,
                                        color: Colors.grey,
                                      ),
                                      onSelected: (v) async {
                                        if (v == 'delete') {
                                          await _chatService.deleteSession(
                                            s.sessionId,
                                          );
                                          await _loadHistory();
                                        }
                                      },
                                      itemBuilder: (_) => [
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.delete_outline,
                                                color: Colors.red,
                                                size: 18,
                                              ),
                                              SizedBox(width: 8),
                                              Text(
                                                'Delete',
                                                style: TextStyle(
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    onTap: () => _openSession(s),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  String _emotionEmoji(String emotion) {
    const map = {
      'happy': '😊',
      'sad': '😢',
      'anxious': '😰',
      'angry': '😠',
      'neutral': '😐',
      'hopeful': '🌟',
      'stressed': '😓',
    };
    return map[emotion.toLowerCase()] ?? '💙';
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
