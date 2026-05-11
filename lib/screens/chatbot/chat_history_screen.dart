import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/chat_message_model.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/chat_service.dart';

// ============================================================================
// ChatHistoryScreen  shows all past AI chat sessions (like ChatGPT history)
// Each session is stored privately in Firestore under users/{uid}/chat_sessions
// ============================================================================
class ChatHistoryScreen extends StatefulWidget {
  const ChatHistoryScreen({super.key});

  @override
  State<ChatHistoryScreen> createState() => _ChatHistoryScreenState();
}

class _ChatHistoryScreenState extends State<ChatHistoryScreen> {
  final ChatService _chatService = ChatService();
  late Future<List<ChatSessionSummary>> _sessionsFuture;

  static const Color _teal = Color(0xFF26A69A);
  static const Color _tealDark = Color(0xFF00796B);
  static const Color _bgColor = Color(0xFFF5F9F9);

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    setState(() {
      _sessionsFuture = _chatService.getChatSessions();
    });
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt).inDays;
    if (diff == 0) return 'Today, ${DateFormat('h:mm a').format(dt)}';
    if (diff == 1) return 'Yesterday, ${DateFormat('h:mm a').format(dt)}';
    if (diff < 7) return DateFormat('EEEE, h:mm a').format(dt);
    return DateFormat('MMM d, yyyy').format(dt);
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

  String _emotionEmoji(String emotion) {
    switch (emotion.toLowerCase()) {
      case 'joy':
        return '';
      case 'sadness':
        return '';
      case 'anxiety':
        return '';
      case 'anger':
        return '';
      case 'fear':
        return '';
      case 'calm':
        return '';
      default:
        return '';
    }
  }

  Future<void> _confirmDelete(ChatSessionSummary session) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.chatbotDeleteTitle),
        content: Text(l10n.chatbotDeleteContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.chatbotDeleteButton, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _chatService.deleteSession(session.sessionId);
      _reload();
    }
  }

  Widget _buildSessionCard(ChatSessionSummary session) {
    final color = _emotionColor(session.dominantEmotion);
    final emoji = _emotionEmoji(session.dominantEmotion);
    final topic = session.sessionTopic.trim().isNotEmpty
        ? session.sessionTopic.trim()
        : (session.topics.isNotEmpty ? session.topics.first : session.title);
    final summaryText = session.sessionSummary.trim().isNotEmpty
        ? session.sessionSummary.trim()
        : session.preview;

    return Dismissible(
      key: Key(session.sessionId),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade700,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Colors.white,
          size: 26,
        ),
      ),
      confirmDismiss: (_) async {
        await _confirmDelete(session);
        return false; // we handle reload ourselves
      },
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => _ChatSessionDetailScreen(session: session),
          ),
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Emotion avatar
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: color.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(emoji, style: const TextStyle(fontSize: 22)),
                  ),
                ),
                const SizedBox(width: 12),
                // Text content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatDate(session.updatedAt),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: _teal.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${session.messageCount} ${AppLocalizations.of(context)!.chatHistoryMsgs}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: _teal,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        session.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E3A5F),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        summaryText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF424242),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: color.withValues(alpha: 0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              '$emoji ${session.dominantEmotion}',
                              style: TextStyle(
                                fontSize: 11,
                                color: color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (topic.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF2F7FB),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFFD5E3EF),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                topic,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF0E365E),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.grey,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _tealDark,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.chatHistoryTitle,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            Text(
              l10n.chatHistorySubtitle,
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _reload,
          ),
        ],
      ),
      body: FutureBuilder<List<ChatSessionSummary>>(
        future: _sessionsFuture,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: _teal));
          }
          final sessions = snap.data ?? [];
          if (sessions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: _teal.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text('', style: TextStyle(fontSize: 36)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.chatHistoryNoConversations,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF424242),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.chatHistoryStartChatting,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    icon: const Icon(Icons.chat_bubble_outline_rounded),
                    label: Text(l10n.chatHistoryStartConversation),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: sessions.length,
            itemBuilder: (_, i) => _buildSessionCard(sessions[i]),
          );
        },
      ),
    );
  }
}

// ============================================================================
// _ChatSessionDetailScreen  read-only view of a past conversation
// ============================================================================
class _ChatSessionDetailScreen extends StatefulWidget {
  final ChatSessionSummary session;
  const _ChatSessionDetailScreen({required this.session});

  @override
  State<_ChatSessionDetailScreen> createState() =>
      _ChatSessionDetailScreenState();
}

class _ChatSessionDetailScreenState extends State<_ChatSessionDetailScreen> {
  final ChatService _chatService = ChatService();
  late Future<List<ChatMessage>> _messagesFuture;

  static const Color _teal = Color(0xFF26A69A);
  static const Color _tealDark = Color(0xFF00796B);
  static const Color _bgColor = Color(0xFFF5F9F9);

  @override
  void initState() {
    super.initState();
    _messagesFuture = _chatService.loadSessionMessages(
      widget.session.sessionId,
    );
  }

  String _formatTime(DateTime dt) => DateFormat('h:mm a').format(dt);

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

  Widget _buildBubble(ChatMessage msg) {
    final isUser = msg.isUser;

    Widget bubble = Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            msg.text,
            style: TextStyle(
              color: isUser ? Colors.white : const Color(0xFF212121),
              fontSize: 14.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _formatTime(msg.timestamp),
            style: TextStyle(
              fontSize: 10,
              color: isUser ? Colors.white.withValues(alpha: 0.7) : Colors.grey,
            ),
          ),
        ],
      ),
    );

    Widget? chip;
    if (isUser && msg.userEmotion != null) {
      final e = msg.userEmotion!;
      final color = _emotionColor(e.dominantEmotion);
      chip = Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
        ),
        child: Text(
          '${e.dominantEmoji} ${e.dominantEmotion}',
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: FontWeight.w600,
          ),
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
          if (!isUser) ...[
            Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [_tealDark, _teal]),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text('', style: TextStyle(fontSize: 14)),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Column(
            crossAxisAlignment: isUser
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [bubble, if (chip != null) chip],
          ),
          if (isUser) const SizedBox(width: 8),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dateStr = DateFormat(
      'EEEE, MMMM d, yyyy',
    ).format(widget.session.createdAt);
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _tealDark,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.chatHistoryPastConversation,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            Text(
              dateStr,
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${widget.session.messageCount} ${l10n.chatHistoryMessages}',
              style: const TextStyle(fontSize: 11, color: Colors.white),
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<ChatMessage>>(
        future: _messagesFuture,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: _teal));
          }
          final messages = snap.data ?? [];
          if (messages.isEmpty) {
            return const Center(
              child: Text(
                'No messages found.',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }
          return Column(
            children: [
              if (widget.session.sessionSummary.trim().isNotEmpty ||
                  widget.session.sessionTopic.trim().isNotEmpty)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFDDE7F1)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Session Summary',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0E365E),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.session.sessionSummary.isNotEmpty
                            ? widget.session.sessionSummary
                            : widget.session.preview,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: Color(0xFF425466),
                        ),
                      ),
                      if (widget.session.sessionTopic.trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Chip(
                            label: Text(widget.session.sessionTopic),
                            backgroundColor: const Color(0xFFEAF7F4),
                            side: BorderSide.none,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              // Read-only banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                color: const Color(0xFFFFF8E1),
                child: const Row(
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 14,
                      color: Color(0xFF795548),
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Read-only view of a past session',
                      style: TextStyle(fontSize: 12, color: Color(0xFF795548)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemCount: messages.length,
                  itemBuilder: (_, i) => _buildBubble(messages[i]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
