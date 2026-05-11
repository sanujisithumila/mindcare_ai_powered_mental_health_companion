import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Handles Retrieval-Augmented Generation (RAG) for knowledge base queries
/// Detects knowledge requests and fetches from knowledge_base collection
class ChatKnowledgeService {
  ChatKnowledgeService._();
  static final ChatKnowledgeService instance = ChatKnowledgeService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const Map<String, List<String>> _knowledgeTriggers = {
    'breathing': [
      'breathing exercise',
      'teach me breathing',
      'how to breathe',
      'slow breathing',
      'breathing technique',
    ],
    'anxiety_management': [
      'anxiety management',
      'anxiety tips',
      'manage anxiety',
      'anxiety advice',
      'anxiety help',
    ],
    'grounding': [
      'grounding',
      'ground myself',
      'grounding technique',
      '5-4-3-2-1',
    ],
    'meditation': ['meditation', 'meditate', 'mindfulness', 'meditative'],
    'coping': [
      'coping tip',
      'coping strategy',
      'how to cope',
      'coping skill',
      'cope with',
    ],
    'sleep': [
      'help me sleep better',
      'sleep better',
      'sleep tips',
      'insomnia',
      'night routine',
    ],
    'story': [
      'tell me a story',
      'comfort story',
      'bedtime story',
      'calming story',
    ],
  };

  /// Detect if message is a knowledge-seeking query that needs RAG
  bool isKnowledgeQuery(String userText) {
    final lower = userText.toLowerCase();
    for (final triggers in _knowledgeTriggers.values) {
      if (triggers.any((t) => lower.contains(t))) {
        return true;
      }
    }
    return false;
  }

  /// Infer the matching knowledge topic from free text.
  String? inferTopic(String userText) {
    final lower = userText.toLowerCase();
    for (final entry in _knowledgeTriggers.entries) {
      if (entry.value.any((t) => lower.contains(t))) {
        return entry.key;
      }
    }
    return null;
  }

  Future<Map<String, dynamic>?> fetchKnowledgeDocumentByTopic(String topic) async {
    if (topic.trim().isEmpty) return null;
    try {
      final snap = await _firestore
          .collection('knowledge_base')
          .where('topic', isEqualTo: topic)
          .limit(1)
          .get();

      if (snap.docs.isNotEmpty) {
        return Map<String, dynamic>.from(snap.docs.first.data());
      }

      final fallbackSnap = await _firestore
          .collection('knowledge_base')
          .where('category', isEqualTo: topic)
          .limit(1)
          .get();

      if (fallbackSnap.docs.isNotEmpty) {
        return Map<String, dynamic>.from(fallbackSnap.docs.first.data());
      }
      return null;
    } catch (e) {
      debugPrint('Knowledge doc fetch error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchKnowledgeDocument(String userText) async {
    final topic = inferTopic(userText);
    if (topic == null) return null;
    return fetchKnowledgeDocumentByTopic(topic);
  }

  /// Fetch knowledge base response for the query
  /// Returns structured steps or guidance from knowledge_base collection
  Future<String?> fetchKnowledgeResponse(String userText) async {
    final topic = inferTopic(userText);
    if (topic == null) return null;
    final doc = await fetchKnowledgeDocumentByTopic(topic);
    if (doc == null) return null;
    return _formatKnowledgeResponse(doc);
  }

  /// Format knowledge base document into readable step-by-step response
  String _formatKnowledgeResponse(Map<String, dynamic> doc) {
    final title = (doc['title'] ?? doc['topic'] ?? 'Guidance') as String;
    final description =
        (doc['description'] ?? doc['intro'] ?? 'Here is some guidance:')
            as String;

    final stepsRaw = doc['steps'] ?? doc['content'] ?? [];
    final steps = (stepsRaw is List)
        ? stepsRaw.map((s) => s.toString()).toList()
        : [stepsRaw.toString()];

    final duration = (doc['duration'] ?? '5-10 minutes') as String;
    final benefits = doc['benefits'] ?? [];

    final buffer = StringBuffer();
    buffer.writeln('**$title** ($duration)');
    buffer.writeln();
    buffer.writeln(description);
    buffer.writeln();

    if (steps.isNotEmpty) {
      buffer.writeln('**Steps:**');
      for (int i = 0; i < steps.length; i++) {
        buffer.writeln('${i + 1}. ${steps[i]}');
      }
      buffer.writeln();
    }

    if (benefits is List && benefits.isNotEmpty) {
      buffer.writeln('**Benefits:**');
      for (final benefit in benefits) {
        buffer.writeln('• $benefit');
      }
    }

    return buffer.toString();
  }

  /// Store psychoeducation snippets for later recall
  static const Map<String, String> psychoeducationSnippets = {
    'anxiety':
        'Anxiety often activates the fight-or-flight system. Your body may feel on high alert even when you\'re safe. Grounding techniques can help reset this response.',
    'stress':
        'Ongoing stress keeps your body in a stress cycle where cortisol stays elevated. Taking breaks and practicing slow breathing helps interrupt this cycle.',
    'loneliness':
        'Loneliness is a human signal for connection, not a personal failure. Small, meaningful interactions can help shift this feeling.',
    'sleep':
        'Sleep and mental health strongly affect each other. Poor sleep can intensify anxiety and low mood the next day.',
    'grief':
        'Grief moves in waves through different stages. Shifting patterns in how you feel are normal and part of healing.',
  };

  String getSnippet(String emotion) {
    return psychoeducationSnippets[emotion.toLowerCase()] ?? '';
  }
}
