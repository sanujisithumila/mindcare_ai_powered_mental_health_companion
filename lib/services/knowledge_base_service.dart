import 'package:cloud_firestore/cloud_firestore.dart';

class KnowledgeBaseService {
  KnowledgeBaseService._();
  static final KnowledgeBaseService _instance = KnowledgeBaseService._();
  factory KnowledgeBaseService() => _instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const String collectionName = 'knowledge_base';

  Future<void> ensureSeeded() async {
    final existing = await _firestore.collection(collectionName).limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final batch = _firestore.batch();
    for (final item in _seedDocuments) {
      final id = (item['id'] as String);
      final ref = _firestore.collection(collectionName).doc(id);
      batch.set(ref, {
        'title': item['title'],
        'category': item['category'],
        'keywords': item['keywords'],
        'summary': item['summary'],
        'steps': item['steps'],
        'content': item['content'],
        'created_at': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  Future<List<String>> getKnowledgeBaseResponse(
    String userMessage, {
    int maxWords = 18,
  }) async {
    final message = userMessage.toLowerCase();
    final directTopicId = _detectTopicDocId(message);
    if (directTopicId != null) {
      final doc = await _firestore
          .collection(collectionName)
          .doc(directTopicId)
          .get();
      if (doc.exists) {
        return _buildMessagesFromDoc(
          doc.data() ?? const <String, dynamic>{},
          maxWords: 36,
        );
      }
    }

    final tokens = _tokenize(message);
    var category = _detectCategory(message);

    // GAP 3: Semantic intent matching for broader phrasings
    if (category == null) {
      category = _detectSemanticIntent(message);
    }

    QuerySnapshot<Map<String, dynamic>> snap;
    if (category != null) {
      snap = await _firestore
          .collection(collectionName)
          .where('category', isEqualTo: category)
          .limit(5)
          .get();
    } else if (tokens.isNotEmpty) {
      snap = await _firestore
          .collection(collectionName)
          .where('keywords', arrayContainsAny: tokens.take(10).toList())
          .limit(12)
          .get();
    } else {
      return const [];
    }

    if (snap.docs.isEmpty) {
      return const [];
    }

    Map<String, dynamic>? bestDoc;
    int bestScore = -1;

    for (final doc in snap.docs) {
      final data = doc.data();
      final docKeywords = List<String>.from(
        data['keywords'] as List? ?? const [],
      );
      final score = _score(
        tokens: tokens,
        message: message,
        keywords: docKeywords,
      );
      if (score > bestScore) {
        bestScore = score;
        bestDoc = data;
      }
    }

    if (bestDoc == null) return const [];

    return _buildMessagesFromDoc(bestDoc, maxWords: maxWords);
  }

  List<String> _buildMessagesFromDoc(
    Map<String, dynamic> doc, {
    required int maxWords,
  }) {
    final title = (doc['title'] as String? ?? '').trim();
    final summary = (doc['summary'] as String? ?? '').trim();
    final steps = List<String>.from(doc['steps'] as List? ?? const []);

    if (title.isEmpty && summary.isEmpty && steps.isEmpty) return const [];

    final messages = <String>[];
    if (title.isNotEmpty || summary.isNotEmpty) {
      final opening = title.isNotEmpty && summary.isNotEmpty
          ? '$title: $summary'
          : (summary.isNotEmpty ? summary : title);
      messages.add(_limitWords(opening, maxWords));
    }

    for (var i = 0; i < steps.length; i++) {
      messages.add(_limitWords('Step ${i + 1}: ${steps[i]}', maxWords));
    }

    return messages;
  }

  String? _detectTopicDocId(String message) {
    const direct = <String, List<String>>{
      'anxiety_management': ['anxiety management', 'manage anxiety'],
      'breathing_exercises': ['breathing exercise', 'breathing exercises'],
      'cbt_techniques': [
        'cbt technique',
        'cbt techniques',
        'cognitive behavioral',
      ],
      'sleep_hygiene': ['sleep hygiene', 'sleep tips'],
      'overthinking': ['overthinking', 'looping thoughts'],
      'panic_attack_help': ['panic attack help', 'panic signs'],
      'depression_coping': ['depression help', 'depression coping'],
      'grounding_techniques': ['grounding technique', 'grounding techniques'],
    };
    for (final entry in direct.entries) {
      if (entry.value.any(message.contains)) return entry.key;
    }
    return null;
  }

  int _score({
    required List<String> tokens,
    required String message,
    required List<String> keywords,
  }) {
    var score = 0;
    for (final token in tokens) {
      if (keywords.contains(token)) score += 3;
      if (message.contains(token)) score += 1;
    }
    return score;
  }

  List<String> _tokenize(String message) {
    return message
        .split(RegExp(r'[^a-z0-9]+'))
        .map((e) => e.trim())
        .where((e) => e.length > 2)
        .toSet()
        .toList();
  }

  String? _detectCategory(String message) {
    for (final entry in _categoryTriggers.entries) {
      if (entry.value.any(message.contains)) {
        return entry.key;
      }
    }
    return null;
  }

  /// GAP 3: Semantic intent detection for broader phrasing variations
  String? _detectSemanticIntent(String message) {
    final semanticMappings = {
      'Breathing exercises': [
        'cant calm down',
        'cannot calm down',
        'heart is racing',
        'heart racing',
        'cant breathe',
        'cannot breathe',
        'feeling stuck',
        'overwhelmed quickly',
      ],
      'Grounding techniques': [
        'feel disconnected',
        'feeling dissociated',
        'not feeling real',
        'surreal feeling',
        'detached from',
        'numb',
      ],
      'Anxiety management': [
        'im nervous',
        'i\'m nervous',
        'feeling worried',
        'cant stop worrying',
        'cannot stop worrying',
        'what if',
      ],
      'Stress management': [
        'too much',
        'overwhelm',
        'taking it all in',
        'too many things',
        'drowning',
      ],
      'Depression coping': [
        'feeling empty',
        'no motivation',
        'cant get out of bed',
        'nothing feels good',
        'whats the point',
        'why bother',
      ],
      'Panic attack help': [
        'feels like dying',
        'something is wrong',
        'body feels wrong',
        'chest pain',
        'dizzy',
      ],
      'Sleep hygiene': [
        'wide awake',
        'mind racing',
        'cant fall asleep',
        'cannot fall asleep',
        'toss and turn',
      ],
      'Self-care': [
        'need to recharge',
        'feel run down',
        'exhausted',
        'burnt out',
        'time for me',
      ],
      'Loneliness coping': [
        'feel alone',
        'no one understands',
        'isolated',
        'disconnected from people',
      ],
      'Motivation': ['stuck', 'procrastinating', 'drag myself', 'force myself'],
    };

    for (final entry in semanticMappings.entries) {
      for (final phrase in entry.value) {
        if (message.contains(phrase)) {
          return entry.key;
        }
      }
    }
    return null;
  }

  String _limitWords(String text, int maxWords) {
    final words = text
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.length <= maxWords) return text.trim();
    return words.take(maxWords).join(' ').trim();
  }

  static const Map<String, List<String>> _categoryTriggers = {
    'CBT techniques': [
      'cbt',
      'thought',
      'negative thought',
      'automatic thought',
    ],
    'Breathing exercises': [
      'breathing',
      'box breathing',
      'breath',
      'panic breath',
    ],
    'Grounding techniques': [
      'grounding',
      '5 4 3 2 1',
      'dissociation',
      'here now',
    ],
    'Anxiety management': ['anxiety', 'worry', 'nervous', 'anxious'],
    'Stress management': ['stress', 'overwhelmed', 'pressure'],
    'Depression coping': ['depression', 'low mood', 'hopeless', 'sad all day'],
    'Overthinking': ['overthinking', 'ruminating', 'looping thoughts'],
    'Panic attack help': ['panic attack', 'panic', 'heart racing'],
    'Sleep hygiene': ['sleep', 'insomnia', 'cant sleep', 'cannot sleep'],
    'Self-care': ['self care', 'self-care', 'care routine'],
    'Journaling prompts': ['journal', 'journaling', 'prompt'],
    'Mindfulness': ['mindfulness', 'mindful', 'body scan'],
    'Emotional regulation': [
      'emotion regulation',
      'emotional regulation',
      'intense emotion',
    ],
    'Loneliness coping': ['lonely', 'loneliness', 'isolated'],
    'Motivation': ['motivation', 'unmotivated', 'no motivation'],
    'Habit building': ['habit', 'routine', 'consistency'],
    'Coping strategies': ['coping', 'coping strategy', 'toolkit'],
  };

  static const List<Map<String, Object>> _seedDocuments = [
    {
      'id': 'cbt_techniques',
      'title': 'CBT Thought Record',
      'category': 'CBT techniques',
      'keywords': [
        'cbt',
        'thought',
        'automatic',
        'evidence',
        'reframe',
        'anxiety',
        'depression',
      ],
      'summary':
          'CBT helps you challenge unhelpful thoughts and replace them with balanced, realistic alternatives.',
      'steps': [
        'Write the situation and where it happened.',
        'Rate emotions from 1 to 10.',
        'Write the automatic thought clearly.',
        'List evidence for and against that thought.',
        'Create a balanced alternative thought.',
        'Re-rate emotions and notice the shift.',
      ],
      'content':
          'Use a thought record 3 to 5 times weekly. CBT is evidence-based for anxiety, depression, and overthinking.',
    },
    {
      'id': 'breathing_exercises',
      'title': 'Box and Paced Breathing',
      'category': 'Breathing exercises',
      'keywords': [
        'breathing',
        'box',
        'paced',
        'inhale',
        'exhale',
        'panic',
        'calm',
      ],
      'summary':
          'Slow breathing calms your nervous system and lowers physical anxiety symptoms.',
      'steps': [
        'Inhale through nose for 4 counts.',
        'Hold for 4 counts.',
        'Exhale slowly for 4 counts.',
        'Hold again for 4 counts.',
        'Repeat 4 to 8 cycles.',
        'Try paced 4-in and 6-out for 2 to 5 minutes.',
      ],
      'content':
          'Use box breathing or 4-6 paced breathing during stress spikes or panic sensations.',
    },
    {
      'id': 'grounding_techniques',
      'title': '5-4-3-2-1 Grounding',
      'category': 'Grounding techniques',
      'keywords': [
        'grounding',
        '5-4-3-2-1',
        'dissociation',
        'panic',
        'present',
        'senses',
      ],
      'summary':
          'Grounding reconnects you to the present moment using your senses and body awareness.',
      'steps': [
        'Name 5 things you can see.',
        'Name 4 things you can hear.',
        'Name 3 things you can feel.',
        'Name 2 things you can smell.',
        'Name 1 thing you can taste.',
        'Repeat slowly until your body settles.',
      ],
      'content':
          'You can also press feet into the floor and repeat: I am here, I am safe now.',
    },
    {
      'id': 'anxiety_management',
      'title': 'Daily Anxiety Plan',
      'category': 'Anxiety management',
      'keywords': [
        'anxiety',
        'worry',
        'rumination',
        'morning',
        'checkin',
        'panic',
      ],
      'summary':
          'Anxiety improves with a daily plan combining breathing, thought work, and limited worry-time.',
      'steps': [
        'Start morning with 5 minutes of slow breathing.',
        'Use a CBT thought record when worry spikes.',
        'Set a 10-minute evening worry-time only.',
        'Use grounding and breathing early in panic signs.',
      ],
      'content':
          'Structure reduces uncertainty and helps break all-day worry loops.',
    },
    {
      'id': 'stress_management',
      'title': 'Stress Reset Routine',
      'category': 'Stress management',
      'keywords': [
        'stress',
        'stressor',
        'control',
        'break',
        'routine',
        'relaxation',
      ],
      'summary':
          'Stress reduces when you separate controllable problems from uncontrollable ones and act on small steps.',
      'steps': [
        'List current stressors clearly.',
        'Mark each as control, influence, or accept.',
        'Choose one small action for controllable stressors.',
        'Do 5 to 10 minutes of breathing or relaxation.',
        'Take short movement breaks every 60 to 90 minutes.',
      ],
      'content':
          'Consistent short resets prevent chronic stress buildup and improve focus.',
    },
    {
      'id': 'depression_coping',
      'title': 'Behavioral Activation Basics',
      'category': 'Depression coping',
      'keywords': [
        'depression',
        'low mood',
        'activation',
        'energy',
        'self-compassion',
      ],
      'summary':
          'When mood is low, tiny meaningful actions can improve momentum before motivation appears.',
      'steps': [
        'Rate energy from 1 to 10.',
        'List 5 very small doable tasks.',
        'Pick 2 or 3 tasks matching today\'s energy.',
        'Do each task and re-rate mood.',
        'Add one small social connection step.',
      ],
      'content':
          'Pair activity with self-compassion: hard moments do not mean weakness.',
    },
    {
      'id': 'overthinking',
      'title': 'Thought Stop and Redirect',
      'category': 'Overthinking',
      'keywords': [
        'overthinking',
        'rumination',
        'loop',
        'stop sign',
        'redirect',
      ],
      'summary':
          'Overthinking loops can be interrupted with a stop cue and sensory redirection.',
      'steps': [
        'Notice the thought loop early.',
        'Say Stop mentally or picture a stop sign.',
        'Write worry for later 5-minute thinking block.',
        'Do one sensory task with full attention.',
        'Return to problem-solving only in scheduled block.',
      ],
      'content': 'This reduces all-day rumination and protects mental energy.',
    },
    {
      'id': 'panic_attack_help',
      'title': 'Panic Attack First Aid',
      'category': 'Panic attack help',
      'keywords': [
        'panic',
        'panic attack',
        'heart racing',
        'fear',
        'grounding',
      ],
      'summary':
          'Panic attacks feel intense but usually pass. Breathing and grounding help your body recover safely.',
      'steps': [
        'Breathe 4-in and 6-out slowly.',
        'Ground with 5-4-3-2-1 or feet pressure.',
        'Use self-talk: this is panic, not danger.',
        'Sit or lie down and stay present.',
        'Recheck symptoms after 10 minutes.',
      ],
      'content': 'Most panic episodes begin easing within 20 to 30 minutes.',
    },
    {
      'id': 'sleep_hygiene',
      'title': 'Sleep Hygiene Checklist',
      'category': 'Sleep hygiene',
      'keywords': [
        'sleep',
        'insomnia',
        'bedtime',
        'caffeine',
        'wake time',
        'night',
      ],
      'summary':
          'Sleep quality improves with consistent timing and a predictable wind-down routine.',
      'steps': [
        'Keep consistent wake and sleep times.',
        'Use bed only for sleep and intimacy.',
        'Wind down 30 to 60 minutes before bed.',
        'Limit caffeine after midday and reduce alcohol at night.',
        'If awake over 20 minutes, leave bed briefly.',
      ],
      'content': 'Consistency matters more than perfect nights.',
    },
    {
      'id': 'self_care',
      'title': 'Micro Self-Care Daily',
      'category': 'Self-care',
      'keywords': ['self-care', 'energy', 'burnout', 'restore', 'micro'],
      'summary':
          'Small self-care actions can restore energy and protect mood when done consistently.',
      'steps': [
        'Choose two very small care actions today.',
        'Do one sensory soothing action first.',
        'Take a short outdoor breathing break.',
        'Drink water slowly with full attention.',
        'Play one comforting song without multitasking.',
      ],
      'content':
          'Manageable actions are better than ideal plans that never happen.',
    },
    {
      'id': 'journaling_prompts',
      'title': 'CBT Journaling Prompts',
      'category': 'Journaling prompts',
      'keywords': [
        'journal',
        'prompt',
        'thought record',
        'gratitude',
        'self-kindness',
      ],
      'summary':
          'Journaling helps identify patterns, process emotion, and build kinder self-talk.',
      'steps': [
        'Write today\'s emotional trigger situation.',
        'Write automatic thoughts that appeared.',
        'List evidence for and against those thoughts.',
        'Write one kinder balanced self-statement.',
        'Note three tiny things you appreciated today.',
      ],
      'content':
          'Daily short journaling can reduce rumination and improve self-awareness.',
    },
    {
      'id': 'mindfulness',
      'title': 'Mini Mindfulness Practice',
      'category': 'Mindfulness',
      'keywords': ['mindfulness', 'mindful', 'breath', 'body scan', 'present'],
      'summary':
          'Mindfulness trains gentle present focus and reduces stress, anxiety, and mental noise.',
      'steps': [
        'Sit comfortably and soften your gaze.',
        'Notice breath sensations without forcing rhythm.',
        'When mind wanders, return kindly to breath.',
        'Practice 1 to 3 minutes, once or twice daily.',
        'Try a 5-minute body scan when possible.',
      ],
      'content': 'Gentle consistency beats long inconsistent sessions.',
    },
    {
      'id': 'emotional_regulation',
      'title': 'Name It to Tame It',
      'category': 'Emotional regulation',
      'keywords': [
        'emotion',
        'regulation',
        'label',
        'intense feeling',
        'validation',
      ],
      'summary':
          'Naming emotions lowers intensity and helps you choose a useful next coping action.',
      'steps': [
        'Pause and identify the exact emotion.',
        'Rate intensity from 1 to 10.',
        'State why the feeling makes sense.',
        'Validate yourself without judgment.',
        'Choose one regulation action immediately.',
      ],
      'content':
          'Use physical, mental, or sensory channel-switching when emotions feel overwhelming.',
    },
    {
      'id': 'loneliness_coping',
      'title': 'Loneliness Connection Steps',
      'category': 'Loneliness coping',
      'keywords': ['lonely', 'loneliness', 'connection', 'isolated', 'social'],
      'summary':
          'Loneliness often improves through small connection actions and self-soothing routines.',
      'steps': [
        'Send one low-pressure message to someone.',
        'Spend time in a public shared space.',
        'Join one hobby group or online community.',
        'Use self-talk: loneliness is a signal, not identity.',
        'Practice one soothing ritual like music or blanket.',
      ],
      'content':
          'Low-stakes consistency builds social confidence and belonging over time.',
    },
    {
      'id': 'motivation',
      'title': 'Tiny Goal Momentum Method',
      'category': 'Motivation',
      'keywords': [
        'motivation',
        'tiny goal',
        'action first',
        'stuck',
        'momentum',
      ],
      'summary':
          'When motivation is low, starting with tiny actions creates momentum and improves follow-through.',
      'steps': [
        'Choose the smallest next action possible.',
        'Set a 2-minute timer and start only that.',
        'After timer, choose stop or one more step.',
        'Acknowledge completion with kind self-talk.',
      ],
      'content': 'Action often comes before motivation, not after it.',
    },
    {
      'id': 'habit_building',
      'title': 'Habit Building Framework',
      'category': 'Habit building',
      'keywords': ['habit', 'routine', 'anchor', 'consistency', 'tracking'],
      'summary':
          'Durable habits form from tiny repeated actions anchored to existing routines.',
      'steps': [
        'Pick one keystone habit only.',
        'Anchor it to an existing daily behavior.',
        'Start with a 1 to 3 minute version.',
        'Track completion for 2 to 4 weeks.',
        'Adjust barriers weekly, not daily.',
      ],
      'content':
          'Missing one day is normal. Restart quickly without self-criticism.',
    },
    {
      'id': 'coping_strategies',
      'title': 'Personal Coping Toolkit',
      'category': 'Coping strategies',
      'keywords': [
        'coping',
        'toolkit',
        'quick tools',
        'crisis tools',
        'self-help',
      ],
      'summary':
          'A personal coping toolkit gives fast options for difficult moments and long-term stability.',
      'steps': [
        'Choose quick tools for 0 to 5 minutes.',
        'Choose medium tools for 5 to 20 minutes.',
        'Choose long-term daily support habits.',
        'Write your toolkit in phone notes.',
        'Use tools early, before distress peaks.',
      ],
      'content':
          'Combining breathing, grounding, journaling, movement, and social support improves resilience.',
    },
  ];
}
