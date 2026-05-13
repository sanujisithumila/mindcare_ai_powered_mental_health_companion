import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/chat_message_model.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:url_launcher/url_launcher.dart';
import 'package:mindcare_ai_powered_mental_health_companion/components/shared/mascot_video_avatar.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/therapist_model.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/video_model.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/booking/therapist_detail_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/resources/video_player_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/chat_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/chatbot_launch_service.dart';

class ChatbotScreen extends StatefulWidget {
  final String? initialPrompt;

  const ChatbotScreen({super.key, this.initialPrompt});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _RecommendationAnchor {
  final String responseId;
  final List<Map<String, dynamic>> counselors;
  final List<Map<String, dynamic>> resources;

  const _RecommendationAnchor({
    required this.responseId,
    required this.counselors,
    required this.resources,
  });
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
  final List<_RecommendationAnchor> _recommendationAnchors = [];
  final Set<String> _crisisAnchorIds = <String>{};
  Map<String, dynamic>? _lastBookedCounsellor;
  Map<String, dynamic>? _crisisCounsellor;
  final Set<String> _ratedMessageIds = <String>{};
  final Set<String> _typedMessageIds = <String>{};
  ToneMode _selectedTone = ToneMode.friendly;

  // Voice input
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _speechAvailable = false;
  bool _isListening = false;

  // Crisis helplines banner
  bool _showHelplines = false;
  bool _isOpeningGreetingTyping = false;
  String? _pendingAutoPrompt;
  bool _skipIntroForLaunch = false;
  bool _skipGreetingForLaunch = false;

  static const List<Map<String, String>> _crisisHelplines = [
    {
      'name': 'National Mental Health Helpline',
      'number': '1926',
      'tel': 'tel:1926',
    },
    {'name': 'CCC Mental Health Helpline', 'number': '1333', 'tel': 'tel:1333'},
    {'name': 'Sumithrayo', 'number': '0112682535', 'tel': 'tel:0112682535'},
  ];

  // Crisis keywords — mirrors chat_service.dart
  static const List<String> _crisisKeywords = [
    'suicide',
    'kill myself',
    'end my life',
    'ending my life',
    'want to die',
    'goodbye forever',
    'don\'t want to live',
    'do not want to live',
    'self harm',
    'self-harm',
    'hurt myself',
    'hurting myself',
    'helpline',
    'crisis',
    'hopeless',
    'everything feels pointless',
    'nothing matters anymore',
    'alone and depressed',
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

    if (widget.initialPrompt != null &&
        widget.initialPrompt!.trim().isNotEmpty) {
      _pendingAutoPrompt = widget.initialPrompt!.trim();
    } else {
      final launchRequest = ChatbotLaunchService.consumeLaunchRequest();
      _pendingAutoPrompt = launchRequest.prompt;
      _skipIntroForLaunch = launchRequest.skipIntro;
      _skipGreetingForLaunch = launchRequest.skipGreeting;
    }

    if (_skipIntroForLaunch) {
      _showIntro = false;
      Future.microtask(_beginSession);
    } else {
      // Play intro, then start session
      _introCtrl.forward().then((_) {
        Future.delayed(const Duration(milliseconds: 1200), _beginSession);
      });
    }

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
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.chatbotMicrophoneUnavailable),
          backgroundColor: const Color(0xFFF2C94C),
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

  String _normalizePhoneNumber(String raw) {
    var value = raw.trim();
    if (value.startsWith('tel:')) {
      value = value.substring(4);
    }
    return value.replaceAll(RegExp(r'[^0-9+]'), '');
  }

  Future<void> _callHelpline(String tel) async {
    final number = _normalizePhoneNumber(tel);
    final uri = Uri(scheme: 'tel', path: number);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open dialer for $number'),
            backgroundColor: const Color(0xFFF2C94C),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open dialer for $number'),
          backgroundColor: const Color(0xFFF2C94C),
        ),
      );
    }
  }

  Future<void> _beginSession() async {
    var greeting = "Hi there, I'm glad you're here. How are you feeling today?";
    try {
      await _chatService.startSession().timeout(
        const Duration(seconds: 6),
        onTimeout: () {},
      );
      greeting = await _chatService.getOpeningGreeting();
    } catch (_) {
      // Session init failed — still dismiss intro so screen isn't stuck
    }
    if (!mounted) return;
    setState(() {
      _messages.clear();
      _typedMessageIds.clear();
      _showIntro = false;
      _sessionStarted = true;
      _showConsentReminder = true;
      _isOpeningGreetingTyping = !_skipGreetingForLaunch;
    });

    if (!_skipGreetingForLaunch) {
      await Future.delayed(const Duration(milliseconds: 1400));
      if (!mounted) return;
      setState(() {
        _isOpeningGreetingTyping = false;
        _messages.add(
          ChatMessage(
            role: 'model',
            text: greeting,
            timestamp: DateTime.now(),
            messageId: 'm_${DateTime.now().millisecondsSinceEpoch}',
          ),
        );
      });
      _scrollToBottom();
    }

    final autoPrompt = _pendingAutoPrompt;
    _pendingAutoPrompt = null;
    if (autoPrompt != null && autoPrompt.trim().isNotEmpty) {
      await Future.delayed(const Duration(milliseconds: 180));
      if (!mounted) return;
      await _sendQuickMessage(autoPrompt);
    }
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
    final uiState = await _chatService.loadSessionUiState(session.sessionId);
    if (!mounted) return;
    setState(() {
      _messages
        ..clear()
        ..addAll(msgs);
      _typedMessageIds
        ..clear()
        ..addAll(
          msgs
              .where((m) => !m.isUser && m.messageId != null)
              .map((m) => m.messageId!),
        );
      _recommendationAnchors.clear();
      final persistedAnchors =
          (uiState['recommendationAnchors'] as List?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          const <Map<String, dynamic>>[];
      for (final anchor in persistedAnchors) {
        final responseId = (anchor['responseId'] ?? '').toString();
        if (responseId.isEmpty) continue;
        _recommendationAnchors.add(
          _RecommendationAnchor(
            responseId: responseId,
            counselors: List<Map<String, dynamic>>.from(
              (anchor['counselors'] as List?)
                      ?.map((e) => Map<String, dynamic>.from(e as Map))
                      .toList() ??
                  const <Map<String, dynamic>>[],
            ),
            resources: List<Map<String, dynamic>>.from(
              (anchor['resources'] as List?)
                      ?.map((e) => Map<String, dynamic>.from(e as Map))
                      .toList() ??
                  const <Map<String, dynamic>>[],
            ),
          ),
        );
      }
      _crisisAnchorIds
        ..clear()
        ..addAll(
          List<String>.from(uiState['crisisAnchorIds'] as List? ?? const []),
        );
      for (final m in msgs.where((m) => m.isCrisisResponse)) {
        if (m.messageId != null) {
          _crisisAnchorIds.add(m.messageId!);
        }
      }
      _showHelplines =
          ((uiState['showHelplines'] as bool?) ?? false) ||
          _crisisAnchorIds.isNotEmpty;
      final booked = uiState['lastBookedCounsellor'];
      _lastBookedCounsellor = booked is Map
          ? Map<String, dynamic>.from(booked)
          : null;
      _showHistory = false;
    });
    if (_showHelplines) _ensureCrisisCounsellor();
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
      _typedMessageIds.clear();
      _showHistory = false;
      _showScopeDisclaimer = false;
      _showConsentReminder = true;
      _dynamicSuggestions = const [];
      _recommendationAnchors.clear();
      _crisisAnchorIds.clear();
      _lastBookedCounsellor = null;
      _crisisCounsellor = null;
      _showHelplines = false;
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
    final l10n = AppLocalizations.of(context)!;
    final text = _inputCtrl.text.trim();
    if (text.isEmpty || _isLoading) return;

    _inputCtrl.clear();

    // Detect crisis keywords early to surface support cards immediately.
    if (_isCrisisMessage(text)) {
      setState(() => _showHelplines = true);
      _ensureCrisisCounsellor();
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
      await _chatService.persistSessionUiState(result: result);
      if (!mounted) return;
      final replyMessages = result.replyMessages.isEmpty
          ? <String>[result.reply]
          : result.replyMessages;

      for (var i = 0; i < replyMessages.length; i++) {
        if (!mounted) return;
        setState(() {
          _messages.add(
            ChatMessage(
              role: 'model',
              text: replyMessages[i],
              timestamp: DateTime.now(),
              messageId: i == 0 ? result.responseId : null,
              isCrisisResponse:
                  i == 0 && (result.isTier1Crisis || result.isTier2Crisis),
            ),
          );
          if (i == replyMessages.length - 1) {
            if (result.isTier1Crisis || result.isTier2Crisis) {
              _showHelplines = true;
              if (result.responseId != null) {
                _crisisAnchorIds.add(result.responseId!);
              }
            }
            _showScopeDisclaimer = result.showScopeDisclaimer;
            _showConsentReminder = result.showConsentReminder;
            _dynamicSuggestions = result.suggestions;
            if (result.responseId != null &&
                (result.recommendedCounselors.isNotEmpty ||
                    result.recommendedResources.isNotEmpty)) {
              _recommendationAnchors.removeWhere(
                (a) => a.responseId == result.responseId,
              );
              _recommendationAnchors.add(
                _RecommendationAnchor(
                  responseId: result.responseId!,
                  counselors: result.recommendedCounselors,
                  resources: result.recommendedResources,
                ),
              );
            }
            _lastBookedCounsellor = result.lastBookedCounsellor;
          }
        });
        _scrollToBottom();
        if (i < replyMessages.length - 1) {
          await Future.delayed(const Duration(milliseconds: 800));
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add(
          ChatMessage(
            role: 'model',
            text: l10n.chatbotConnectionError,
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

  String _formatMessageTime(DateTime timestamp) {
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.pushNamedAndRemoveUntil(context, '/main', (_) => false);
        }
      },
      child: Scaffold(
        backgroundColor: _bg,
        appBar: _buildAppBar(),
        body: Stack(
          children: [
            Column(
              children: [
                Expanded(child: _buildMessageList()),
                if (_showConsentReminder) _buildConsentReminder(),
                if (_showScopeDisclaimer) _buildScopeDisclaimer(),
                _buildInputBar(),
              ],
            ),
            if (_showIntro) _buildLogoIntro(),
            if (_showHistory) _buildHistoryPanel(),
          ],
        ),
      ),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    final l10n = AppLocalizations.of(context)!;
    return AppBar(
      elevation: 0,
      backgroundColor: _navy,
      foregroundColor: Colors.white,
      titleSpacing: 8,
      centerTitle: false,
      automaticallyImplyLeading: false,
      leading: Navigator.canPop(context)
          ? IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20,
              ),
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context,
                '/main',
                (_) => false,
              ),
            )
          : null,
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
                    child: const MascotVideoAvatar(size: 32),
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
                tooltip: l10n.chatbotHistoryTooltip,
                onPressed: _showHistory
                    ? () => setState(() => _showHistory = false)
                    : _loadHistory,
              ),
              PopupMenuButton<ToneMode>(
                tooltip: l10n.chatbotSelectToneTooltip,
                initialValue: _selectedTone,
                onSelected: (mode) {
                  setState(() => _selectedTone = mode);
                  _chatService.setToneMode(mode);
                  final toneLabel = switch (mode) {
                    ToneMode.friendly => l10n.chatbotToneFriendly,
                    ToneMode.counselor => l10n.chatbotToneCounselor,
                    ToneMode.motivational => l10n.chatbotToneMotivational,
                  };
                  final messenger = ScaffoldMessenger.of(context);
                  messenger
                    ..hideCurrentMaterialBanner()
                    ..showMaterialBanner(
                      MaterialBanner(
                        content: Text(
                          '${l10n.chatbotToneSwitchedPrefix} $toneLabel',
                        ),
                        backgroundColor: const Color(0xFFEAF4F7),
                        leading: const Icon(Icons.tune_rounded),
                        actions: [
                          TextButton(
                            onPressed: messenger.hideCurrentMaterialBanner,
                            child: const Text('OK'),
                          ),
                        ],
                      ),
                    );
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: ToneMode.friendly,
                    child: Text(l10n.chatbotToneFriendly),
                  ),
                  PopupMenuItem(
                    value: ToneMode.counselor,
                    child: Text(l10n.chatbotToneCounselor),
                  ),
                  PopupMenuItem(
                    value: ToneMode.motivational,
                    child: Text(l10n.chatbotToneMotivational),
                  ),
                ],
                icon: const Icon(Icons.tune_rounded),
              ),
              if (_sessionStarted)
                IconButton(
                  icon: const Icon(Icons.add_comment_rounded),
                  tooltip: l10n.chatbotNewChatTooltip,
                  onPressed: _startNewChat,
                ),
            ],
    );
  }

  // ── Logo Intro (friend sliding in from below) ────────────────────────────
  Widget _buildLogoIntro() {
    final l10n = AppLocalizations.of(context)!;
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
                      padding: const EdgeInsets.all(12),
                      child: const MascotVideoAvatar(size: 108),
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
                  l10n.chatbotHereForYou,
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
      return const SizedBox.shrink();
    }
    final showTyping = _isLoading || _isOpeningGreetingTyping;
    var extraCount = 0;
    if (showTyping) extraCount++;

    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: _messages.length + extraCount,
      itemBuilder: (context, i) {
        // typing indicator at the very end
        if (showTyping && i == _messages.length) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: _buildTypingIndicator(),
          );
        }

        final msg = _messages[i];
        Widget content;
        if (msg.isUser || msg.messageId == null) {
          content = _buildBubble(msg);
        } else {
          _RecommendationAnchor? anchor;
          for (final item in _recommendationAnchors) {
            if (item.responseId == msg.messageId) {
              anchor = item;
              break;
            }
          }
          final children = <Widget>[_buildBubble(msg)];
          if (anchor != null) {
            children.add(
              _buildInlineRecommendationCards(
                counselors: anchor.counselors,
                resources: anchor.resources,
              ),
            );
          }
          final showAnchoredCrisis =
              _showHelplines && _crisisAnchorIds.contains(msg.messageId);
          if (showAnchoredCrisis) {
            children.add(_buildCrisisCards());
          }
          content = children.length == 1
              ? children.first
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                );
        }

        return TweenAnimationBuilder<double>(
          key: ValueKey(
            msg.messageId ?? '${msg.timestamp.microsecondsSinceEpoch}_$i',
          ),
          tween: Tween<double>(begin: 0, end: 1),
          duration: Duration(milliseconds: msg.isUser ? 240 : 320),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 12 * (1 - value)),
                child: child,
              ),
            );
          },
          child: content,
        );
      },
    );
  }

  Widget _buildCrisisCards() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5F5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8B4B4)),
      ),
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
              Expanded(
                child: Text(
                  l10n.chatbotYouAreNotAlone,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0E365E),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.chatbotImmediateDanger,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF5F2A2A),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          ..._crisisHelplines.map((h) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _helplineCard(
                h['name'] ?? '',
                h['number'] ?? '',
                h['tel'] ?? '',
              ),
            );
          }),
          Builder(
            builder: (_) {
              final counsellor = _crisisCounsellor ?? _lastBookedCounsellor;
              if (counsellor == null) return const SizedBox(height: 10);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  const Text(
                    'Connect with a counselor',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0E365E),
                    ),
                  ),
                  const SizedBox(height: 6),
                  _buildCrisisCounsellorCard(counsellor),
                  const SizedBox(height: 10),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _openRecommendedVideo(Map<String, dynamic> item) async {
    final nested = item['resource'];
    final source = nested is Map
        ? <String, dynamic>{...item, ...Map<String, dynamic>.from(nested)}
        : item;

    final rawUrl =
        (source['youtubeUrl'] ??
                source['youtube_url'] ??
                source['youtubeURL'] ??
                source['videoUrl'] ??
                source['video_url'] ??
                source['videoLink'] ??
                source['video_link'] ??
                source['url'] ??
                source['link'] ??
                '')
            .toString()
            .trim();
    final rawVideoId =
        (source['videoId'] ?? source['video_id'] ?? source['youtubeId'] ?? '')
            .toString()
            .trim();
    final resolvedYoutubeUrl = rawUrl.isNotEmpty
        ? rawUrl
        : (rawVideoId.isNotEmpty
              ? 'https://www.youtube.com/watch?v=$rawVideoId'
              : '');

    final video = VideoModel(
      id: (source['id'] ?? source['videoId'] ?? '').toString(),
      title: (source['title'] ?? 'Recommended Video').toString(),
      description: (source['description'] ?? '').toString(),
      youtubeUrl: resolvedYoutubeUrl,
      thumbnailUrl: (source['thumbnail'] ?? source['thumbnailUrl'] ?? '')
          .toString(),
      category: (source['category'] ?? 'wellness').toString(),
      durationSeconds: (source['durationSeconds'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.now(),
      isActive: true,
      order: 1,
    );
    if (video.youtubeUrl.isEmpty || video.videoId.isEmpty) return;
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => VideoPlayerScreen(video: video)),
    );
  }

  Future<void> _openRecommendedCounsellor(Map<String, dynamic> item) async {
    final profileId = (item['profileId'] ?? item['id'] ?? '').toString().trim();
    Map<String, dynamic> merged = Map<String, dynamic>.from(item);
    if (profileId.isNotEmpty) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('counselors')
            .doc(profileId)
            .get();
        if (doc.exists) {
          merged = {'id': doc.id, ...doc.data()!, ...merged};
        }
      } catch (_) {
        // Keep local recommendation payload as fallback.
      }
    }
    final therapist = Therapist.fromMap({'id': profileId, ...merged});
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TherapistDetailScreen(therapist: therapist),
      ),
    );
  }

  /// Fetches the most-reviewed counselor from Firestore and caches it for the
  /// crisis card. Silently swallows errors so the crisis UI always appears.
  Future<void> _ensureCrisisCounsellor() async {
    if (_crisisCounsellor != null) return;
    try {
      final snap = await FirebaseFirestore.instance
          .collection('counselors')
          .orderBy('reviews', descending: true)
          .limit(1)
          .get();
      if (snap.docs.isEmpty) return;
      final doc = snap.docs.first;
      if (!mounted) return;
      setState(() {
        _crisisCounsellor = {'id': doc.id, ...doc.data()};
      });
    } catch (_) {
      // Fail silently – hotline cards still show.
    }
  }

  Widget _buildCrisisCounsellorCard(Map<String, dynamic> counsellor) {
    final name =
        ((counsellor['fullName'] as String?)?.trim().isNotEmpty == true
                ? counsellor['fullName']
                : counsellor['name'] ?? 'Counselor')
            .toString();
    final spec =
        (counsellor['specialization'] ?? counsellor['specialisation'] ?? '')
            .toString();
    final imageUrl = (counsellor['imageUrl'] ?? counsellor['photoUrl'] ?? '')
        .toString();
    final phone = (counsellor['phone'] ?? counsellor['phoneNumber'] ?? '')
        .toString();
    final reviews = (counsellor['reviews'] as num?)?.toInt() ?? 0;
    final rating = (counsellor['rating'] as num?)?.toDouble() ?? 0.0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _navy.withValues(alpha: 0.18)),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: _teal.withValues(alpha: 0.12),
                  backgroundImage: imageUrl.isNotEmpty
                      ? NetworkImage(imageUrl)
                      : null,
                  child: imageUrl.isEmpty
                      ? const Icon(
                          Icons.person_outline_rounded,
                          color: _navy,
                          size: 20,
                        )
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _navy,
                        ),
                      ),
                      if (spec.isNotEmpty)
                        Text(
                          spec,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      if (rating > 0)
                        Row(
                          children: [
                            Icon(
                              Icons.star_rounded,
                              size: 12,
                              color: Colors.amber.shade600,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              rating.toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            if (reviews > 0)
                              Text(
                                '  ($reviews reviews)',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          IntrinsicHeight(
            child: Row(
              children: [
                if (phone.isNotEmpty) ...[
                  Expanded(
                    child: TextButton.icon(
                      onPressed: () => _callHelpline('tel:$phone'),
                      icon: const Icon(Icons.phone_rounded, size: 14),
                      label: const Text('Call', style: TextStyle(fontSize: 12)),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFEF5350),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  const VerticalDivider(width: 1, thickness: 1),
                ],
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _openRecommendedCounsellor(counsellor),
                    icon: const Icon(Icons.calendar_today_rounded, size: 14),
                    label: const Text(
                      'Book Session',
                      style: TextStyle(fontSize: 12),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: _teal,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInlineRecommendationCards({
    required List<Map<String, dynamic>> counselors,
    required List<Map<String, dynamic>> resources,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final video = resources.isNotEmpty ? resources.first : null;
    final counsellor = counselors.isNotEmpty ? counselors.first : null;

    return Container(
      margin: const EdgeInsets.only(top: 6, bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _teal.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.chatbotRecommendedForYou,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _navy,
            ),
          ),
          const SizedBox(height: 8),
          if (video != null) _buildThinVideoCard(video, l10n),
          if (video != null && counsellor != null) const SizedBox(height: 8),
          if (counsellor != null) _buildThinCounsellorCard(counsellor, l10n),
        ],
      ),
    );
  }

  Widget _buildThinVideoCard(
    Map<String, dynamic> video,
    AppLocalizations l10n,
  ) {
    final thumbnail = (video['thumbnail'] ?? video['thumbnailUrl'] ?? '')
        .toString();
    final title = (video['title'] ?? 'Recommended video').toString();
    final desc = (video['description'] ?? '').toString();

    return InkWell(
      onTap: () => _openRecommendedVideo(video),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFF),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _teal.withValues(alpha: 0.22)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: thumbnail.isNotEmpty
                  ? Image.network(
                      thumbnail,
                      width: 56,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 56,
                        height: 40,
                        color: _lavender,
                        child: const Icon(
                          Icons.video_library_outlined,
                          size: 16,
                        ),
                      ),
                    )
                  : Container(
                      width: 56,
                      height: 40,
                      color: _lavender,
                      child: const Icon(Icons.video_library_outlined, size: 16),
                    ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _navy,
                    ),
                  ),
                  if (desc.isNotEmpty)
                    Text(
                      desc,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => _openRecommendedVideo(video),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(54, 30),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                backgroundColor: _teal,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                l10n.chatbotPlay,
                style: const TextStyle(fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThinCounsellorCard(
    Map<String, dynamic> counsellor,
    AppLocalizations l10n,
  ) {
    final name = (counsellor['name'] ?? 'Counsellor').toString();
    final specialization =
        (counsellor['specialization'] ?? counsellor['specialisation'] ?? '')
            .toString();
    final desc = (counsellor['description'] ?? '').toString();

    return InkWell(
      onTap: () => _openRecommendedCounsellor(counsellor),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFF),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _teal.withValues(alpha: 0.22)),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _teal.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_outline_rounded,
                size: 18,
                color: _navy,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _navy,
                    ),
                  ),
                  if (specialization.isNotEmpty)
                    Text(
                      specialization,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  if (desc.isNotEmpty)
                    Text(
                      desc,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => _openRecommendedCounsellor(counsellor),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(88, 30),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                backgroundColor: _navy,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                l10n.chatbotBookSession,
                style: const TextStyle(fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBubble(ChatMessage msg) {
    final isUser = msg.isUser;
    final shouldShowFeedback =
        !isUser &&
        msg.messageId != null &&
        !_ratedMessageIds.contains(msg.messageId) &&
        msg.text.trim().split(RegExp(r'\s+')).length >= 35;
    final bubbleChild = SelectionArea(
      child: isUser
          ? Text(
              msg.text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                height: 1.45,
              ),
            )
          : _TypewriterText(
              text: msg.text,
              animate:
                  msg.messageId != null &&
                  !_typedMessageIds.contains(msg.messageId) &&
                  msg.text.length <= 280,
              speed: const Duration(milliseconds: 16),
              style: const TextStyle(color: _navy, fontSize: 15, height: 1.45),
              onCompleted: () {
                if (msg.messageId == null || !mounted) return;
                setState(() {
                  _typedMessageIds.add(msg.messageId!);
                });
              },
            ),
    );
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
            child: bubbleChild,
          ),
        ),
        if (shouldShowFeedback)
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 2, bottom: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppLocalizations.of(context)!.chatbotHelpful,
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
        Padding(
          padding: EdgeInsets.only(
            left: isUser ? 0 : 8,
            right: isUser ? 8 : 0,
            bottom: 2,
          ),
          child: Align(
            alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
            child: Text(
              _formatMessageTime(msg.timestamp),
              style: TextStyle(fontSize: 10, color: Colors.grey.shade400),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConsentReminder() {
    final l10n = AppLocalizations.of(context)!;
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
          Expanded(
            child: Text(
              l10n.chatbotConsentText,
              style: const TextStyle(fontSize: 12, color: _navy),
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
    final l10n = AppLocalizations.of(context)!;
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
          Expanded(
            child: Text(
              l10n.chatbotScopeText,
              style: const TextStyle(fontSize: 12, color: _navy),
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
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 0, bottom: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor: _teal.withValues(alpha: 0.12),
              child: const MascotVideoAvatar(size: 22),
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
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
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
                        ? l10n.chatbotListeningHint
                        : l10n.chatbotInputHint,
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

  Widget _helplineCard(String name, String number, String tel) {
    return InkWell(
      onTap: () => _callHelpline(tel),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF5F5),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFFFCDD2)),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => _callHelpline(tel),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF5350).withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.phone_rounded,
                  color: Color(0xFFEF5350),
                  size: 14,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0E365E),
                    ),
                  ),
                  Text(
                    number,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFFEF5350),
                      fontWeight: FontWeight.w700,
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

  // ignore: unused_element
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
    final l10n = AppLocalizations.of(context)!;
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
                            Expanded(
                              child: Text(
                                l10n.chatbotPastConversations,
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
                              label: Text(
                                l10n.chatbotNewChat,
                                style: const TextStyle(color: Colors.white),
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
                            hintText: l10n.chatbotSearchHint,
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
                                      ? l10n.chatbotNoPastConversations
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
                                          final confirmed =
                                              await showDialog<bool>(
                                                context: context,
                                                builder: (ctx) => AlertDialog(
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          16,
                                                        ),
                                                  ),
                                                  title: Text(
                                                    l10n.chatbotDeleteTitle,
                                                  ),
                                                  content: Text(
                                                    l10n.chatbotDeleteContent,
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                            ctx,
                                                            false,
                                                          ),
                                                      child: Text(l10n.cancel),
                                                    ),
                                                    TextButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                            ctx,
                                                            true,
                                                          ),
                                                      child: Text(
                                                        l10n.chatbotDeleteButton,
                                                        style: const TextStyle(
                                                          color: Colors.red,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                          if (confirmed == true) {
                                            await _chatService.deleteSession(
                                              s.sessionId,
                                            );
                                            await _loadHistory();
                                          }
                                        }
                                      },
                                      itemBuilder: (_) => [
                                        PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.delete_outline,
                                                color: Colors.red,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                l10n.chatbotDeleteButton,
                                                style: const TextStyle(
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

class _TypewriterText extends StatefulWidget {
  final String text;
  final bool animate;
  final Duration speed;
  final TextStyle style;
  final VoidCallback? onCompleted;

  const _TypewriterText({
    required this.text,
    required this.animate,
    required this.speed,
    required this.style,
    this.onCompleted,
  });

  @override
  State<_TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<_TypewriterText> {
  Timer? _timer;
  String _visible = '';
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(covariant _TypewriterText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text || oldWidget.animate != widget.animate) {
      _start();
    }
  }

  void _start() {
    _timer?.cancel();
    if (!widget.animate) {
      _visible = widget.text;
      _index = widget.text.length;
      return;
    }

    _visible = '';
    _index = 0;
    _timer = Timer.periodic(widget.speed, (timer) {
      if (!mounted) return;
      if (_index >= widget.text.length) {
        timer.cancel();
        widget.onCompleted?.call();
        return;
      }
      setState(() {
        _index += 1;
        _visible = widget.text.substring(0, _index);
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RichText(text: _parseInlineBold(_visible, widget.style));
  }
}

/// Parses `**bold**` markers into a [TextSpan] tree.
TextSpan _parseInlineBold(String text, TextStyle base) {
  final parts = text.split('**');
  final children = <TextSpan>[];
  for (var i = 0; i < parts.length; i++) {
    if (parts[i].isEmpty) continue;
    final isBold = i.isOdd; // odd segments sit between ** pairs
    children.add(
      TextSpan(
        text: parts[i],
        style: isBold ? base.copyWith(fontWeight: FontWeight.bold) : null,
      ),
    );
  }
  return TextSpan(children: children, style: base);
}
