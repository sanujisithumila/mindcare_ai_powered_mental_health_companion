import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/chat_message_model.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/chat_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/chatbot/chat_history_screen.dart';

// ============================================================================
// ChatbotScreen  MindCare AI Companion conversation interface
// Connects to ChatService (Gemini 3.1 Flash Lite Preview + emotion context pipeline)
// ============================================================================
class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen>
    with TickerProviderStateMixin {
  final ChatService _chatService = ChatService();
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  // Local copy of messages for display
  final List<ChatMessage> _displayMessages = [];

  bool _isLoading = true; // initial greeting load
  bool _isSending = false; // per-message send state
  bool _showSuggestions = true;

  // Typing dots animation controller
  late AnimationController _dotsController;
  late Animation<double> _dotsAnimation;

  // Avatar pulse animation
  late AnimationController _avatarPulseController;
  late Animation<double> _avatarPulseAnim;

  // Suggestion chips (hidden after first use)
  static const List<_Suggestion> _suggestions = [
    _Suggestion('?? I feel anxious', 'I\'m feeling anxious right now.'),
    _Suggestion(
      '?? Help me breathe',
      'Can you guide me through a breathing exercise?',
    ),
    _Suggestion(
      '?? CBT technique',
      'Can you teach me a CBT technique for stress?',
    ),
    _Suggestion(
      '?? Walk therapy',
      'Tell me about walking therapy for mental health.',
    ),
    _Suggestion('?? Journal prompt', 'Give me a journaling prompt for today.'),
    _Suggestion(
      '?? Feeling good',
      'I\'m feeling really good today! Let\'s talk.',
    ),
  ];

  @override
  void initState() {
    super.initState();

    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
    _dotsAnimation = CurvedAnimation(
      parent: _dotsController,
      curve: Curves.easeInOut,
    );

    _avatarPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _avatarPulseAnim = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _avatarPulseController, curve: Curves.easeInOut),
    );

    _initSession();
  }

  Future<void> _initSession() async {
    try {
      await _chatService.startSession();
      await _chatService.getOpeningGreeting();
    } catch (e) {
      debugPrint('Chatbot init error: $e');
    }

    if (!mounted) return;
    setState(() {
      _displayMessages.clear();
      _displayMessages.addAll(_chatService.history);
      _isLoading = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 100,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _isSending) return;

    _inputController.clear();
    setState(() {
      _isSending = true;
      _displayMessages.add(
        ChatMessage(role: 'user', text: text, timestamp: DateTime.now()),
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

    try {
      await _chatService.sendMessage(text);
    } catch (e) {
      debugPrint('Send message error: $e');
    }

    if (!mounted) return;
    setState(() {
      // Replace last user message with the enriched one from history
      _displayMessages.clear();
      _displayMessages.addAll(_chatService.history);
      _isSending = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  @override
  void dispose() {
    // Save the current session on screen exit
    _chatService.saveCurrentSession();
    _dotsController.dispose();
    _avatarPulseController.dispose();
    _inputController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  //  Colours
  static const Color _teal = Color(0xFF26A69A);
  static const Color _tealDark = Color(0xFF00796B);
  static const Color _bgColor = Color(0xFFF5F9F9);

  //  Top context banner
  Widget _buildContextBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_tealDark, _teal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, color: Colors.white70, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Your journal emotions and mood logs are shaping this conversation.',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  //  Typing indicator
  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildAvatar(),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: AnimatedBuilder(
                animation: _dotsAnimation,
                builder: (context, _) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (i) {
                      final delay = i * 0.33;
                      final value =
                          ((_dotsController.value - delay).clamp(0.0, 1.0) *
                          2 *
                          3.14159);
                      final opacity = (0.5 + 0.5 * _dotSin(value)).clamp(
                        0.3,
                        1.0,
                      );
                      return Padding(
                        padding: EdgeInsets.only(right: i < 2 ? 4 : 0),
                        child: Opacity(
                          opacity: opacity,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: _teal,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _dotSin(double rad) {
    // approximation: sin via Taylor is overkill; use dart:math
    return rad > 0
        ? (rad - rad * rad * rad / 6.0 + rad * rad * rad * rad * rad / 120.0)
              .clamp(-1.0, 1.0)
        : 0.0;
  }

  Widget _buildAvatar({double size = 34}) {
    return AnimatedBuilder(
      animation: _avatarPulseAnim,
      builder: (context, child) => Transform.scale(
        scale: _isSending ? 1.0 : _avatarPulseAnim.value,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [_tealDark, _teal],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: _teal.withValues(alpha: 0.4),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
          child: const Center(
            child: Text('??', style: TextStyle(fontSize: 16)),
          ),
        ),
      ),
    );
  }

  /// Horizontal quick-reply suggestion chips
  Widget _buildSuggestionChips() {
    if (!_showSuggestions || _displayMessages.length > 2) {
      return const SizedBox.shrink();
    }
    return Container(
      height: 44,
      margin: const EdgeInsets.only(bottom: 6),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: _suggestions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (ctx, i) {
          final s = _suggestions[i];
          return GestureDetector(
            onTap: () {
              setState(() => _showSuggestions = false);
              _inputController.text = s.message;
              _sendMessage();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: _teal.withValues(alpha: 0.5)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Text(
                s.label,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: _tealDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  //  Single message bubble
  Widget _buildMessageBubble(ChatMessage msg) {
    final isUser = msg.isUser;

    Widget bubble = SelectionArea(
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.72,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isUser ? _teal : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(isUser ? 16 : 4),
            topRight: Radius.circular(isUser ? 4 : 16),
            bottomLeft: const Radius.circular(16),
            bottomRight: const Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          msg.text,
          style: TextStyle(
            color: isUser ? Colors.white : const Color(0xFF212121),
            fontSize: 14.5,
            height: 1.45,
          ),
        ),
      ),
    );

    // Emotion chip shown below user message (FR-19 visual feedback)
    Widget? emotionChip;
    if (isUser && msg.userEmotion != null) {
      final e = msg.userEmotion!;
      final color = _emotionColor(e.dominantEmotion);
      emotionChip = Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(e.dominantEmoji, style: const TextStyle(fontSize: 12)),
            const SizedBox(width: 4),
            Text(
              e.dominantEmotion,

              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[_buildAvatar(), const SizedBox(width: 8)],
          Column(
            crossAxisAlignment: isUser
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [bubble, if (emotionChip != null) emotionChip],
          ),
          if (isUser) const SizedBox(width: 8),
        ],
      ),
    );
  }

  Color _emotionColor(String emotion) {
    switch (emotion.toLowerCase()) {
      case 'joy':
        return const Color(0xFFF9A825);
      case 'sadness':
        return const Color(0xFF1565C0);
      case 'anxiety':
        return const Color(0xFF7B1FA2);
      case 'anger':
        return const Color(0xFFB71C1C);
      case 'fear':
        return const Color(0xFF4E342E);
      case 'calm':
        return const Color(0xFF2E7D32);
      default:
        return const Color(0xFF546E7A);
    }
  }

  //  Input row
  Widget _buildInputRow() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: _bgColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: _teal.withValues(alpha: 0.3),
                    width: 1.2,
                  ),
                ),
                child: TextField(
                  controller: _inputController,
                  focusNode: _focusNode,
                  maxLines: 4,
                  minLines: 1,
                  textCapitalization: TextCapitalization.sentences,
                  style: const TextStyle(fontSize: 14.5),
                  decoration: const InputDecoration(
                    hintText: 'Share what\'s on your mind',
                    hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    border: InputBorder.none,
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _isSending ? null : _sendMessage,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _isSending
                        ? [Colors.grey.shade400, Colors.grey.shade300]
                        : [_tealDark, _teal],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: _isSending
                      ? []
                      : [
                          BoxShadow(
                            color: _teal.withValues(alpha: 0.4),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                ),
                child: const Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  //  Main build
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _tealDark,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            _buildAvatar(size: 38),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MindCare AI',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                Text(
                  'Your mental wellness companion',
                  style: TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: 'Chat history',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ChatHistoryScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_rounded),
            tooltip: 'Notifications',
            onPressed: () =>
                Navigator.pushNamed(context, '/notification_center'),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'New conversation',
            onPressed: () {
              _chatService.clearSession();
              setState(() {
                _displayMessages.clear();
                _isLoading = true;
                _showSuggestions = true;
              });
              _initSession();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildContextBanner(),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: _teal),
                        SizedBox(height: 16),
                        Text(
                          'Personalising your experience�',
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    itemCount: _displayMessages.length + (_isSending ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (_isSending && index == _displayMessages.length) {
                        return _buildTypingIndicator();
                      }
                      return _buildMessageBubble(_displayMessages[index]);
                    },
                  ),
          ),
          _buildSuggestionChips(),
          _buildInputRow(),
        ],
      ),
    );
  }
}

/// Simple data class for suggestion chip label + message
class _Suggestion {
  final String label;
  final String message;
  const _Suggestion(this.label, this.message);
}
