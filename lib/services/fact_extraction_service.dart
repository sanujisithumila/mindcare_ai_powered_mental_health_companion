import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/user_fact_model.dart';

class FactExtractionService {
  FactExtractionService._();
  static final FactExtractionService _instance = FactExtractionService._();
  factory FactExtractionService() => _instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Extracts personal facts from user message and saves them to Firestore.
  /// Returns list of extracted facts.
  Future<List<UserFact>> extractAndStoreFacts({
    required String userId,
    required String userMessage,
    required String messageId,
  }) async {
    if (userId == 'anonymous' || userMessage.trim().isEmpty) return [];

    final facts = _extractFactsFromMessage(userMessage);
    if (facts.isEmpty) return [];

    final extractedFacts = <UserFact>[];
    for (var i = 0; i < facts.length; i++) {
      final fact = facts[i];
      final generatedId = _firestore.collection('user_facts').doc().id;
      final userFact = UserFact(
        id: 'fact_${DateTime.now().millisecondsSinceEpoch}_${i}_$generatedId',
        userId: userId,
        factCategory: fact['category'] as String,
        factContent: fact['content'] as String,
        source: 'chat_message_$messageId',
        extractedAt: DateTime.now(),
        confidenceScore: fact['confidence'] as int? ?? 75,
      );

      // Save to Firestore
      await _firestore
          .collection('user_facts')
          .doc(userFact.id)
          .set(userFact.toMap());

      extractedFacts.add(userFact);
    }

    return extractedFacts;
  }

  /// Retrieves recent user facts for context assembly.
  Future<List<UserFact>> getRecentFacts({
    required String userId,
    int limit = 20,
  }) async {
    if (userId == 'anonymous') return [];

    try {
      final snapshot = await _firestore
          .collection('user_facts')
          .where('userId', isEqualTo: userId)
          .orderBy('extractedAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => UserFact.fromMap(doc.data())).toList();
    } catch (e) {
      return [];
    }
  }

  /// Gets facts by category for quick filtering.
  Future<List<UserFact>> getFactsByCategory({
    required String userId,
    required String category,
    int limit = 10,
  }) async {
    if (userId == 'anonymous') return [];

    try {
      final snapshot = await _firestore
          .collection('user_facts')
          .where('userId', isEqualTo: userId)
          .where('factCategory', isEqualTo: category)
          .orderBy('extractedAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => UserFact.fromMap(doc.data())).toList();
    } catch (e) {
      return [];
    }
  }

  /// Extracts facts from a message without saving.
  /// Returns list of {category, content, confidence}.
  List<Map<String, dynamic>> _extractFactsFromMessage(String message) {
    final facts = <Map<String, dynamic>>[];

    // Pattern: "I hate/dislike/can't stand X"
    final dislikePatterns = [
      RegExp(
        r"i\s+(?:hate|dislike|can't\s+stand|really\s+don't\s+like)\s+(.+?)(?:\.|,|$)",
        caseSensitive: false,
      ),
      RegExp(
        r"i\s+don't\s+(?:like|enjoy)\s+(.+?)(?:\.|,|$)",
        caseSensitive: false,
      ),
    ];
    for (final pattern in dislikePatterns) {
      final match = pattern.firstMatch(message);
      if (match != null && match.group(1) != null) {
        facts.add({
          'category': 'dislike',
          'content': match.group(1)!.trim(),
          'confidence': 85,
        });
      }
    }

    // Pattern: "I love/like/enjoy X"
    final likePatterns = [
      RegExp(
        r"i\s+(?:love|like|enjoy|really\s+like)\s+(.+?)(?:\.|,|$)",
        caseSensitive: false,
      ),
      RegExp(
        r"(?:my\s+)?favorite\s+(?:thing|activity|time)\s+is\s+(.+?)(?:\.|,|$)",
        caseSensitive: false,
      ),
    ];
    for (final pattern in likePatterns) {
      final match = pattern.firstMatch(message);
      if (match != null && match.group(1) != null) {
        facts.add({
          'category': 'like',
          'content': match.group(1)!.trim(),
          'confidence': 80,
        });
      }
    }

    // Pattern: "I prefer X" or "I prefer short/long replies"
    final preferencePatterns = [
      RegExp(r"i\s+prefer\s+(.+?)(?:\.|,|$)", caseSensitive: false),
      RegExp(
        r"(?:prefer|like)\s+(?:to\s+)?(?:keep\s+things\s+)?(.+?)(?:replies?|conversations?|messages?|chats?)(.+?)(?:\.|,|$)",
        caseSensitive: false,
      ),
    ];
    for (final pattern in preferencePatterns) {
      final match = pattern.firstMatch(message);
      if (match != null && match.group(1) != null) {
        facts.add({
          'category': 'preference',
          'content': 'Prefers ${match.group(1)!.trim()}',
          'confidence': 75,
        });
      }
    }

    // Pattern: "I have anxiety about X" or "I'm worried about X"
    final concernPatterns = [
      RegExp(
        r"i\s+(?:have|experience)\s+(?:anxiety|worry|stress|fear)\s+(?:about|around|with)\s+(.+?)(?:\.|,|$)",
        caseSensitive: false,
      ),
      RegExp(
        r"i'm\s+(?:worried|anxious|scared|afraid)\s+(?:about|of)\s+(.+?)(?:\.|,|$)",
        caseSensitive: false,
      ),
    ];
    for (final pattern in concernPatterns) {
      final match = pattern.firstMatch(message);
      if (match != null && match.group(1) != null) {
        facts.add({
          'category': 'concern',
          'content': match.group(1)!.trim(),
          'confidence': 88,
        });
      }
    }

    // Pattern: "My schedule is X" or "I usually X in the morning"
    final schedulePatterns = [
      RegExp(
        r"(?:my\s+schedule|i\s+usually)\s+(.+?)(?:\.|,|$)",
        caseSensitive: false,
      ),
      RegExp(
        r"i\s+(?:wake|sleep|work|exercise)\s+(.+?)(?:\.|,|$)",
        caseSensitive: false,
      ),
    ];
    for (final pattern in schedulePatterns) {
      final match = pattern.firstMatch(message);
      if (match != null && match.group(1) != null) {
        final content = match.group(1)!.trim();
        if (content.length < 40) {
          facts.add({
            'category': 'schedule',
            'content': content,
            'confidence': 70,
          });
        }
      }
    }

    // Pattern: "My goal is X" or "I want to X"
    final goalPatterns = [
      RegExp(
        r"(?:my\s+)?goal\s+is\s+(?:to\s+)?(.+?)(?:\.|,|$)",
        caseSensitive: false,
      ),
      RegExp(r"i\s+want\s+to\s+(.+?)(?:\.|,|$)", caseSensitive: false),
      RegExp(r"i'm\s+trying\s+to\s+(.+?)(?:\.|,|$)", caseSensitive: false),
    ];
    for (final pattern in goalPatterns) {
      final match = pattern.firstMatch(message);
      if (match != null && match.group(1) != null) {
        final content = match.group(1)!.trim();
        if (content.length < 50 && !content.contains('know')) {
          facts.add({'category': 'goal', 'content': content, 'confidence': 82});
        }
      }
    }

    // Remove duplicates and low-confidence facts
    final seen = <String>{};
    final filteredFacts = <Map<String, dynamic>>[];
    for (final fact in facts) {
      final key = '${fact['category']}_${fact['content']}';
      if (!seen.contains(key) && (fact['confidence'] as int) >= 65) {
        seen.add(key);
        filteredFacts.add(fact);
      }
    }

    return filteredFacts.length > 5
        ? filteredFacts.take(5).toList()
        : filteredFacts;
  }
}
