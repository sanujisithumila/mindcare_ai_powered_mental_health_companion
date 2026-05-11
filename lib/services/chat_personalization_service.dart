import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/chat_message_model.dart';

/// Handles personalized guided flows, quick actions, and smart suggestion chips
class ChatPersonalizationService {
  ChatPersonalizationService._();
  static final ChatPersonalizationService instance =
      ChatPersonalizationService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser?.uid ?? 'anonymous';

  /// Check if user's message is asking for a guided flow
  /// (e.g., "how to manage anxiety", "help me sleep better")
  bool detectGuidedFlow(String userText) {
    final lower = userText.toLowerCase();
    return lower.contains('how to') ||
        lower.contains('help me') ||
        lower.contains('teach me') ||
        lower.contains('step by step') ||
        lower.contains('guide me') ||
        lower.contains('advice on') ||
        lower.contains('tips for');
  }

  /// Check if message is a quick action (single, specific request)
  /// that doesn't need deep conversation
  bool isQuickAction(String userText) {
    final lower = userText.toLowerCase();
    return lower.length < 100 &&
        !lower.contains('?') &&
        (lower.startsWith('i feel') ||
            lower.startsWith('i\'m feeling') ||
            lower.startsWith('can you') ||
            lower.startsWith('do you') ||
            lower.startsWith('what is') ||
            lower.startsWith('tell me'));
  }

  /// Build quick action reply (breathing exercise, grounding, affirmation, etc)
  String buildQuickActionReply(String userText, String dominantEmotion) {
    final lower = userText.toLowerCase();

    if (lower.contains('tired') || lower.contains('fatigue')) {
      return '''
I sense you might need some energy.

Let's try a quick **energizing breath**:
1. Breathe in for 4 counts
2. Exhale for 4 counts  
3. Repeat 5-6 times

This helps reset your energy levels. How does that feel?
''';
    }

    if (lower.contains('overwhelm') ||
        lower.contains('too much') ||
        lower.contains('can\'t take')) {
      return '''
It sounds like things are feeling like a lot right now.

Let's ground you with the **5-4-3-2-1 technique**:
• 5 things you see
• 4 things you can touch
• 3 things you hear
• 2 things you smell
• 1 thing you taste

This brings you back to the present. Shall we try it?
''';
    }

    if (dominantEmotion.contains('anxious') || lower.contains('anxious')) {
      return '''
I notice some anxiety might be present.

Try this **4-7-8 breathing** (calms the nervous system):
1. Breathe in for 4 counts
2. Hold for 7 counts
3. Exhale for 8 counts
4. Repeat 4 times

This naturally calms your system. Ready to try?
''';
    }

    if (lower.contains('lonely') || lower.contains('alone')) {
      return '''
I hear that loneliness is present.

Remember: **You're not alone in feeling this way.** Many people experience this, and reaching out (like you just did) is a powerful first step.

Would it help to talk more about what's contributing to this feeling?
''';
    }

    if (lower.contains('motivation') || lower.contains('unmotivated')) {
      return '''
Let's reconnect with your strength.

**Quick affirmation**:
"I have overcome challenges before. I am capable. Even small steps count."

What's one small thing you could do today?
''';
    }

    // Default compassionate response
    return '''
I'm here to support you.

Would you like to:
• Try a calming technique together
• Explore what's on your mind
• Get practical coping tips
''';
  }

  /// Detect if conversation has entered a guided flow
  /// (following structured process like sleep hygiene coaching)
  bool hasGuidedFlowStarted(List<ChatMessage> history) {
    if (history.length < 3) return false;
    final recent = history.skip(history.length - 3).join(' ').toLowerCase();
    return recent.contains('step') ||
        recent.contains('next') ||
        recent.contains('follow') ||
        recent.contains('progress');
  }

  /// Generate suggestion chips for user to pick topics
  List<String> generateSuggestionChips(
    Map<String, dynamic> userContext,
    List<ChatMessage> history,
  ) {
    final suggestions = <String>{};
    final stressLevel = (userContext['stressLevel'] as String? ?? 'moderate')
        .toLowerCase();
    final anxietyLevel = (userContext['anxietyLevel'] as String? ?? 'moderate')
        .toLowerCase();
    final lonelinessLevel =
        (userContext['lonelinessLevel'] as String? ?? 'moderate').toLowerCase();
    final journalSentiment =
        (userContext['journalSentiment'] as String? ?? 'neutral').toLowerCase();

    // Base suggestions
    suggestions.addAll(const [
      'Help me sleep better',
      'Anxiety management tips',
      'Tell me a story',
    ]);

    if (stressLevel == 'high') {
      suggestions.add('Stress relief breathing');
    }
    if (anxietyLevel == 'high') {
      suggestions.add('Grounding exercise');
    }
    if (lonelinessLevel == 'high') {
      suggestions.add('Building connections');
    }
    if (journalSentiment == 'negative') {
      suggestions.add('Mood-lifting activity');
    }

    // Adaptive suggestions based on conversation flow
    final conversationLength = history.length;
    if (conversationLength > 6 && conversationLength < 20) {
      suggestions.add('Get professional support');
    }

    if (history.any(
      (m) =>
          m.isUser &&
          (m.text.toLowerCase().contains('recurring') ||
              m.text.toLowerCase().contains('always') ||
              m.text.toLowerCase().contains('never gets better')),
    )) {
      suggestions.add('Pattern recognition help');
    }

    return suggestions.toList().take(4).toList(); // Return max 4 suggestions
  }

  /// Check if conversation matches a known guided flow pattern
  /// and return appropriate guidance
  bool shouldFollowGuidedFlow(String userText, List<ChatMessage> history) {
    if (!detectGuidedFlow(userText)) return false;
    if (history.any(
      (m) => m.isUser && m.text.toLowerCase().contains('how to'),
    )) {
      return true;
    }
    return false;
  }

  /// Determine which tone mode to use based on personalization
  String determineBestTone(Map<String, dynamic> userContext) {
    final stressLevel = (userContext['stressLevel'] as String? ?? 'moderate')
        .toLowerCase();
    final anxietyLevel = (userContext['anxietyLevel'] as String? ?? 'moderate')
        .toLowerCase();

    if (stressLevel == 'high' || anxietyLevel == 'high') {
      return 'counselor'; // Professional, calm, grounded
    }

    final journalSentiment =
        (userContext['journalSentiment'] as String? ?? 'neutral').toLowerCase();
    if (journalSentiment == 'negative') {
      return 'motivational'; // Uplifting, encouraging
    }

    return 'friendly'; // Default warm, approachable
  }

  /// Get personalized opening message based on time and user state
  Future<String> getPersonalizedGreeting(String userName) async {
    if (_uid == 'anonymous') {
      return 'Hi there! How are you doing today?';
    }

    try {
      final userDoc = await _firestore.collection('users').doc(_uid).get();
      final userData = userDoc.data() ?? const <String, dynamic>{};

      final currentMood = (userData['currentMood'] ?? '') as String;
      final emotionalState = (userData['emotionalState'] ?? '') as String;
      final lastCheckIn = (userData['lastCheckIn'] as Timestamp?)?.toDate();

      String greeting = 'Hi ${userName.isNotEmpty ? userName : 'there'}!';

      if (emotionalState.toLowerCase() == 'anxious') {
        greeting += ' I notice some anxiety. How can I support you?';
      } else if (emotionalState.toLowerCase() == 'stressed') {
        greeting += ' Stress can be heavy. Let\'s work through it together.';
      } else if (currentMood.toLowerCase().contains('sad')) {
        greeting += ' I\'m here for you. What\'s on your mind?';
      } else {
        greeting += ' How are you doing today?';
      }

      if (lastCheckIn != null) {
        final hoursSince = DateTime.now().difference(lastCheckIn).inHours;
        if (hoursSince > 24) {
          greeting += ' I\'ve missed our chats!';
        } else if (hoursSince > 12) {
          greeting += ' Welcome back!';
        }
      }

      return greeting;
    } catch (e) {
      debugPrint('Greeting generation error: $e');
      return 'Hi ${userName.isNotEmpty ? userName : 'there'}! How can I help?';
    }
  }
}
