import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/chat_message_model.dart';

class ChatSessionSummary {
  final String sessionId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String title;
  final String preview;
  final String sessionSummary;
  final String sessionTopic;
  final int messageCount;
  final String dominantEmotion;
  final List<String> topics;

  const ChatSessionSummary({
    required this.sessionId,
    required this.createdAt,
    required this.updatedAt,
    required this.title,
    required this.preview,
    required this.sessionSummary,
    required this.sessionTopic,
    required this.messageCount,
    required this.dominantEmotion,
    required this.topics,
  });
}

/// Manages chat session persistence, history, and summaries
class ChatSessionService {
  ChatSessionService._();
  static final ChatSessionService instance = ChatSessionService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser?.uid ?? 'anonymous';

  CollectionReference<Map<String, dynamic>> sessionsRef(String uid) =>
      _firestore.collection('users').doc(uid).collection('chat_sessions');

  /// Build meaningful session title from first user message
  String buildSessionTitle(String firstUserMessage) {
    if (firstUserMessage.isEmpty) return 'Chat session';

    final lower = firstUserMessage.toLowerCase();

    // Common patterns to extract meaningful titles
    if (lower.contains('presentation')) return 'Presentation anxiety';
    if (lower.contains('exam') || lower.contains('test')) {
      return 'Exam stress';
    }
    if (lower.contains('appointment') || lower.contains('doctor')) {
      return 'Appointment anxiety';
    }
    if (lower.contains('sleep') || lower.contains('insomnia')) {
      return 'Sleep support';
    }
    if (lower.contains('anxiety') || lower.contains('panic')) {
      return 'Anxiety management';
    }
    if (lower.contains('job') ||
        lower.contains('work') ||
        lower.contains('deadline')) {
      return 'Work stress';
    }
    if (lower.contains('relationship')) return 'Relationship support';
    if (lower.contains('interview')) return 'Interview prep';
    if (lower.contains('confidence') || lower.contains('esteem')) {
      return 'Confidence building';
    }
    if (lower.contains('breathing')) return 'Breathing techniques';
    if (lower.contains('grief') || lower.contains('loss'))
      return 'Grief support';
    if (lower.contains('loneliness') || lower.contains('alone'))
      return 'Loneliness';
    if (lower.contains('stress') || lower.contains('overwhelm')) {
      return 'Stress management';
    }

    // Fallback: use the raw message text, trimmed to a sensible title length
    final cleaned = firstUserMessage.trim();
    if (cleaned.isEmpty) return 'Chat session';
    if (cleaned.length <= 45) return cleaned;
    return '${cleaned.substring(0, 42)}...';
  }

  /// Extract key topics from conversation for categorization
  List<String> extractTopics(List<ChatMessage> history) {
    final userText = history
        .where((m) => m.role == 'user')
        .map((m) => m.text.toLowerCase())
        .join(' ');

    final topicMap = <String, List<String>>{
      'work': ['work', 'deadline', 'job', 'office', 'career', 'boss'],
      'anxiety': ['anxious', 'panic', 'worry', 'overthinking', 'nervous'],
      'loneliness': ['lonely', 'alone', 'isolated', 'disconnected'],
      'sleep': ['sleep', 'insomnia', 'night', 'tired', 'rest'],
      'grief': ['loss', 'grief', 'passed away', 'miss', 'mourning'],
      'relationships': ['relationship', 'partner', 'friend', 'family', 'loved'],
      'breathing': ['breathing', 'breathe', 'breath', 'exercise'],
      'meditation': ['meditation', 'meditate', 'mindful', 'calm'],
    };

    final topics = <String>[];
    topicMap.forEach((topic, keywords) {
      if (keywords.any(userText.contains)) {
        topics.add(topic);
      }
    });

    return topics;
  }

  /// Extract unresolved concerns for follow-up
  List<String> extractUnresolvedConcerns(List<ChatMessage> history) {
    final concerns = <String>{};
    for (final m in history.where((m) => m.role == 'user')) {
      final t = m.text.toLowerCase();
      if (t.contains('still') ||
          t.contains('again') ||
          t.contains('still worrying') ||
          t.contains('not getting better')) {
        concerns.add(m.text);
      }
    }
    return concerns.take(6).toList();
  }

  /// Get session dominant emotion from user messages
  String getSessionDominantEmotion(List<ChatMessage> history) {
    final emotions = history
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

  /// Save current chat session with proper metadata
  Future<void> saveSession({
    required String sessionId,
    required DateTime startTime,
    required List<ChatMessage> messages,
    required String title,
    required bool crisisDetected,
    String? sessionMemory,
  }) async {
    if (messages.isEmpty || _uid == 'anonymous') return;
    // Don't persist sessions where the user never typed anything (e.g. only
    // the opening greeting exists).
    final hasUserMessage = messages.any((m) => m.isUser);
    if (!hasUserMessage) return;

    final preview = title.length > 120 ? title.substring(0, 120) : title;
    final topics = extractTopics(messages);
    final unresolved = extractUnresolvedConcerns(messages);
    final dominantEmotion = getSessionDominantEmotion(messages);
    final summary = _buildSessionSummary(messages);
    final sessionTopic = topics.isNotEmpty ? topics.first : title;

    try {
      await sessionsRef(_uid).doc(sessionId).set({
        'sessionId': sessionId,
        'userId': _uid,
        'startTime': startTime,
        'endTime': DateTime.now(),
        'createdAt': startTime,
        'updatedAt': DateTime.now(),
        'title': title,
        'preview': preview,
        'sessionSummary': summary,
        'sessionTopic': sessionTopic,
        'messageCount': messages.length,
        'dominantEmotion': dominantEmotion,
        'topicsDiscussed': topics,
        'messages': messages.map((m) => m.toMap()).toList(),
        'messageLog': messages.map((m) => m.toMap()).toList(),
        'unresolvedConcerns': unresolved,
        'crisisDetected': crisisDetected,
        'sessionMemory': sessionMemory ?? '',
      }, SetOptions(merge: true));

      debugPrint('Session saved: $title');
    } catch (e) {
      debugPrint('Session save error: $e');
    }
  }

  String _buildSessionSummary(List<ChatMessage> messages) {
    final userMsgs = messages.where((m) => m.isUser).map((m) => m.text);
    final firstUserMsg = userMsgs.isNotEmpty
        ? userMsgs.first.length > 100
              ? '${userMsgs.first.substring(0, 100)}...'
              : userMsgs.first
        : '';

    return firstUserMsg.isEmpty
        ? 'Chat session'
        : 'User discussed: $firstUserMsg. Personalized support provided.';
  }

  Future<List<ChatSessionSummary>> getChatSessions() async {
    if (_uid == 'anonymous') return [];
    try {
      final snap = await sessionsRef(
        _uid,
      ).orderBy('updatedAt', descending: true).limit(50).get();

      return snap.docs.map((doc) {
        final d = doc.data();

        // Retroactively resolve a meaningful title for sessions stored as
        // 'Chat session' by falling back to the session summary text.
        final rawTitle = (d['title'] ?? '').toString().trim();
        String resolvedTitle;
        if (rawTitle.isEmpty || rawTitle == 'Chat session') {
          final summary = (d['sessionSummary'] ?? '').toString();
          const prefix = 'User discussed: ';
          if (summary.startsWith(prefix)) {
            final inner = summary.replaceFirst(prefix, '').trim();
            final dot = inner.indexOf('.');
            final candidate = dot > 0 ? inner.substring(0, dot).trim() : inner;
            resolvedTitle = candidate.length > 45
                ? '${candidate.substring(0, 42)}...'
                : candidate.isEmpty
                ? 'Chat session'
                : candidate;
          } else {
            resolvedTitle = 'Chat session';
          }
        } else {
          resolvedTitle = rawTitle;
        }

        return ChatSessionSummary(
          sessionId: doc.id,
          createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          title: resolvedTitle,
          preview: d['preview'] ?? d['title'] ?? 'Chat session',
          sessionSummary: (d['sessionSummary'] ?? '').toString(),
          sessionTopic: (d['sessionTopic'] ?? '').toString(),
          messageCount: (d['messageCount'] ?? 0) as int,
          dominantEmotion: d['dominantEmotion'] ?? 'neutral',
          topics: List<String>.from(d['topicsDiscussed'] as List? ?? const []),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<ChatMessage>> loadSessionMessages(String sessionId) async {
    if (_uid == 'anonymous') return [];
    try {
      final doc = await sessionsRef(_uid).doc(sessionId).get();
      if (!doc.exists) return [];

      final data = doc.data()!;

      // Use 'messages' field, fall back to 'messageLog' if missing
      final rawList =
          (data['messages'] as List?) ?? (data['messageLog'] as List?);
      if (rawList == null || rawList.isEmpty) return [];

      final result = <ChatMessage>[];
      for (final e in rawList) {
        try {
          result.add(ChatMessage.fromMap(Map<String, dynamic>.from(e as Map)));
        } catch (err) {
          debugPrint('[ChatSessionService] Message parse error: $err');
        }
      }
      return result;
    } catch (e, st) {
      debugPrint('[ChatSessionService] loadSessionMessages error: $e\n$st');
      return [];
    }
  }

  Future<Map<String, dynamic>> loadSessionUiState(String sessionId) async {
    if (_uid == 'anonymous') {
      return <String, dynamic>{
        'recommendationAnchors': const <Map<String, dynamic>>[],
        'crisisAnchorIds': const <String>[],
        'showHelplines': false,
        'lastBookedCounsellor': null,
      };
    }

    try {
      final doc = await sessionsRef(_uid).doc(sessionId).get();
      if (!doc.exists) {
        return <String, dynamic>{
          'recommendationAnchors': const <Map<String, dynamic>>[],
          'crisisAnchorIds': const <String>[],
          'showHelplines': false,
          'lastBookedCounsellor': null,
        };
      }

      final data = doc.data() ?? const <String, dynamic>{};
      return <String, dynamic>{
        'recommendationAnchors': List<Map<String, dynamic>>.from(
          (data['recommendationAnchors'] as List? ?? const []).map(
            (e) => Map<String, dynamic>.from(e as Map),
          ),
        ),
        'crisisAnchorIds': List<String>.from(
          data['crisisAnchorIds'] as List? ?? const <String>[],
        ),
        'showHelplines': (data['showHelplines'] as bool?) ?? false,
        'lastBookedCounsellor': data['lastBookedCounsellor'] is Map
            ? Map<String, dynamic>.from(data['lastBookedCounsellor'] as Map)
            : null,
      };
    } catch (_) {
      return <String, dynamic>{
        'recommendationAnchors': const <Map<String, dynamic>>[],
        'crisisAnchorIds': const <String>[],
        'showHelplines': false,
        'lastBookedCounsellor': null,
      };
    }
  }

  Future<void> saveSessionUiState({
    required String sessionId,
    required List<Map<String, dynamic>> recommendationAnchors,
    required List<String> crisisAnchorIds,
    required bool showHelplines,
    Map<String, dynamic>? lastBookedCounsellor,
  }) async {
    if (_uid == 'anonymous' || sessionId.isEmpty) return;
    await sessionsRef(_uid).doc(sessionId).set({
      'recommendationAnchors': recommendationAnchors,
      'crisisAnchorIds': crisisAnchorIds,
      'showHelplines': showHelplines,
      'lastBookedCounsellor': lastBookedCounsellor,
      'updatedAt': DateTime.now(),
    }, SetOptions(merge: true));
  }

  Future<void> saveFeedback({
    required String sessionId,
    required String messageId,
    required int rating,
  }) async {
    if (_uid == 'anonymous' || sessionId.isEmpty || messageId.isEmpty) return;

    await sessionsRef(_uid).doc(sessionId).set({
      'feedback.$messageId': rating,
      'updatedAt': DateTime.now(),
    }, SetOptions(merge: true));
  }

  Future<void> deleteSession(String sessionId) async {
    if (_uid == 'anonymous') return;
    await sessionsRef(_uid).doc(sessionId).delete();
  }
}
