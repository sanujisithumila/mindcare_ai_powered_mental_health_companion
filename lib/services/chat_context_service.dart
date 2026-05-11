import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Builds and manages user context summary for personalization
class ChatContextService {
  ChatContextService._();
  static final ChatContextService instance = ChatContextService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser?.uid ?? 'anonymous';

  Map<String, dynamic> defaultContextSummary() {
    return {
      'avgMood': 3.0,
      'moodTrend': 'stable',
      'moodSuddenDrop': false,
      'stressLevel': 'moderate',
      'stressScore': 3.0,
      'anxietyLevel': 'moderate',
      'anxietyScore': 3.0,
      'lonelinessLevel': 'moderate',
      'lonelinessScore': 3.0,
      'journalSentiment': 'neutral',
      'journalThemes': <String>[],
      'chatSummary': 'No previous chat history yet.',
      'unresolvedConcerns': <String>[],
      'keyPatterns': 'No clear historical patterns yet.',
      'userName': 'there',
      'assembledContext': <String, dynamic>{},
    };
  }

  Future<Map<String, dynamic>> buildAndPersistUserContextSummary() async {
    if (_uid == 'anonymous') {
      return defaultContextSummary();
    }

    final moodCtx = await _computeMoodContext();
    final questionnaireCtx = await _computeQuestionnaireContext();
    final journalCtx = await _computeJournalContext();
    final chatCtx = await _computeChatContext();
    final userName = await _resolveUserName();
    final profileSummary = await _loadProfileSummary();
    final extractedFacts = await _loadExtractedFacts();
    final factKeys = extractedFacts.entries
      .where((e) => e.key != 'updatedAt')
      .where((e) => e.value != null && e.value.toString().trim().isNotEmpty)
      .map((e) => '${e.key}:${e.value}')
      .toList();

    final summary = {
      'avgMood': moodCtx['avgMood'],
      'moodTrend': moodCtx['moodTrend'],
      'moodSuddenDrop': moodCtx['moodSuddenDrop'],
      'stressLevel': questionnaireCtx['stressLevel'],
      'stressScore': questionnaireCtx['stressScore'],
      'anxietyLevel': questionnaireCtx['anxietyLevel'],
      'anxietyScore': questionnaireCtx['anxietyScore'],
      'lonelinessLevel': questionnaireCtx['lonelinessLevel'],
      'lonelinessScore': questionnaireCtx['lonelinessScore'],
      'journalSentiment': journalCtx['journalSentiment'],
      'journalThemes': journalCtx['journalThemes'],
      'chatSummary': chatCtx['chatSummary'],
      'unresolvedConcerns': chatCtx['unresolvedConcerns'],
      'profileSummary': (profileSummary['conversationSummary'] ??
              profileSummary['profileSummary'] ??
              '')
          .toString(),
      'assembledContext': {
        'profileSummary': profileSummary,
        'facts': factKeys,
      },
      'keyPatterns': _buildKeyPatternSummary(
        moodCtx: moodCtx,
        questionnaireCtx: questionnaireCtx,
        journalCtx: journalCtx,
        chatCtx: chatCtx,
      ),
      'userName': userName,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await _firestore.collection('users').doc(_uid).set({
      'userContextSummary': summary,
    }, SetOptions(merge: true));

    return summary;
  }

  Future<Map<String, dynamic>> _loadProfileSummary() async {
    try {
      final userDoc = await _firestore.collection('users').doc(_uid).get();
      final raw = userDoc.data()?['profileSummary'];
      if (raw is Map) {
        return Map<String, dynamic>.from(raw);
      }

      final personalDoc = await _firestore
          .collection('users')
          .doc(_uid)
          .collection('personalization')
          .doc('profile_summaries')
          .get();
      if (personalDoc.exists) {
        return personalDoc.data() ?? <String, dynamic>{};
      }

      final altDoc = await _firestore
          .collection('users')
          .doc(_uid)
          .collection('personalization')
          .doc('profile_summary')
          .get();
      if (altDoc.exists) {
        return altDoc.data() ?? <String, dynamic>{};
      }
    } catch (_) {}
    return <String, dynamic>{};
  }

  Future<Map<String, dynamic>> _loadExtractedFacts() async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(_uid)
          .collection('personalization')
          .doc('extracted_facts')
          .get();
      if (!doc.exists) return <String, dynamic>{};
      return doc.data() ?? <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  Future<Map<String, dynamic>> _computeMoodContext() async {
    final since = DateTime.now().subtract(const Duration(days: 21));
    final snap = await _firestore
        .collection('moods')
        .doc(_uid)
        .collection('dates')
        .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(since))
        .get();

    if (snap.docs.isEmpty) {
      return {'avgMood': 3.0, 'moodTrend': 'stable', 'moodSuddenDrop': false};
    }

    final points =
        snap.docs
            .map(
              (d) => {
                'date':
                    (d.data()['timestamp'] as Timestamp?)?.toDate() ??
                    DateTime.now(),
                'rating': ((d.data()['rating'] as num?)?.toDouble() ?? 3.0),
              },
            )
            .toList()
          ..sort(
            (a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime),
          );

    final ratings = points.map((e) => e['rating'] as double).toList();
    final avgMood = ratings.reduce((a, b) => a + b) / ratings.length;

    final split = (ratings.length / 2).floor().clamp(1, ratings.length);
    final firstAvg = ratings.take(split).reduce((a, b) => a + b) / split;
    final secondPart = ratings.skip(split).toList();
    final secondAvg = secondPart.isEmpty
        ? firstAvg
        : secondPart.reduce((a, b) => a + b) / secondPart.length;

    String trend = 'stable';
    if (secondAvg - firstAvg >= 0.35) trend = 'improving';
    if (firstAvg - secondAvg >= 0.35) trend = 'declining';

    bool suddenDrop = false;
    for (int i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final curr = points[i];
      final days = (curr['date'] as DateTime)
          .difference(prev['date'] as DateTime)
          .inDays
          .abs();
      if (days <= 2 &&
          ((prev['rating'] as double) - (curr['rating'] as double) >= 2.0)) {
        suddenDrop = true;
        break;
      }
    }

    return {
      'avgMood': double.parse(avgMood.toStringAsFixed(2)),
      'moodTrend': trend,
      'moodSuddenDrop': suddenDrop,
    };
  }

  Future<Map<String, dynamic>> _computeQuestionnaireContext() async {
    String stressLevel = 'moderate';
    double stressScore = 3.0;
    String anxietyLevel = 'moderate';
    double anxietyScore = 3.0;
    String lonelinessLevel = 'moderate';
    double lonelinessScore = 3.0;

    final qSnap = await _firestore
        .collection('questionnaire_responses')
        .doc(_uid)
        .collection('responses')
        .orderBy(FieldPath.documentId, descending: true)
        .limit(1)
        .get();

    if (qSnap.docs.isNotEmpty) {
      final data = qSnap.docs.first.data();
      final stress = Map<String, dynamic>.from(data['stress'] as Map? ?? {});
      final anxiety = Map<String, dynamic>.from(data['anxiety'] as Map? ?? {});
      final loneliness = Map<String, dynamic>.from(
        data['loneliness'] as Map? ?? {},
      );

      stressLevel = (stress['level'] as String? ?? 'Medium').toLowerCase();
      stressScore = (stress['score'] as num?)?.toDouble() ?? 3.0;
      anxietyLevel = (anxiety['level'] as String? ?? 'Medium').toLowerCase();
      anxietyScore = (anxiety['score'] as num?)?.toDouble() ?? 3.0;
      lonelinessLevel = (loneliness['level'] as String? ?? 'Medium')
          .toLowerCase();
      lonelinessScore = (loneliness['score'] as num?)?.toDouble() ?? 3.0;
    }

    return {
      'stressLevel': _normalizeLevel(stressLevel),
      'stressScore': double.parse(stressScore.toStringAsFixed(2)),
      'anxietyLevel': _normalizeLevel(anxietyLevel),
      'anxietyScore': double.parse(anxietyScore.toStringAsFixed(2)),
      'lonelinessLevel': _normalizeLevel(lonelinessLevel),
      'lonelinessScore': double.parse(lonelinessScore.toStringAsFixed(2)),
    };
  }

  Future<Map<String, dynamic>> _computeJournalContext() async {
    final snap = await _firestore
        .collection('users')
        .doc(_uid)
        .collection('journal_entries')
        .orderBy('createdAt', descending: true)
        .limit(5)
        .get();

    if (snap.docs.isEmpty) {
      return {'journalSentiment': 'neutral', 'journalThemes': <String>[]};
    }

    final sentimentFreq = <String, int>{};
    final themeFreq = <String, int>{};

    for (final doc in snap.docs) {
      final data = doc.data();
      final emotionProfile = Map<String, dynamic>.from(
        data['emotionProfile'] as Map? ?? {},
      );
      final sentiment =
          (emotionProfile['sentimentLabel'] as String? ?? 'neutral')
              .toLowerCase();
      sentimentFreq[sentiment] = (sentimentFreq[sentiment] ?? 0) + 1;

      final tags = List<String>.from(data['tags'] as List? ?? const []);
      final detectedKeywords = List<String>.from(
        emotionProfile['detectedKeywords'] as List? ?? const [],
      );
      for (final t in [...tags, ...detectedKeywords]) {
        final key = t.trim().toLowerCase();
        if (key.isEmpty) continue;
        themeFreq[key] = (themeFreq[key] ?? 0) + 1;
      }
    }

    final journalSentiment = sentimentFreq.isEmpty
        ? 'neutral'
        : sentimentFreq.entries
              .reduce((a, b) => a.value >= b.value ? a : b)
              .key;

    final journalThemes = themeFreq.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return {
      'journalSentiment': journalSentiment,
      'journalThemes': journalThemes.take(5).map((e) => e.key).toList(),
    };
  }

  Future<Map<String, dynamic>> _computeChatContext() async {
    final sessionsRef = _firestore
        .collection('users')
        .doc(_uid)
        .collection('chat_sessions');
    final snap = await sessionsRef
        .orderBy('updatedAt', descending: true)
        .limit(3)
        .get();

    if (snap.docs.isEmpty) {
      return {
        'chatSummary': 'No previous sessions to summarize.',
        'unresolvedConcerns': <String>[],
      };
    }

    final topics = <String>{};
    final unresolved = <String>{};
    final emotionFreq = <String, int>{};

    for (final doc in snap.docs) {
      final data = doc.data();
      final sessionTopics = List<String>.from(
        data['topicsDiscussed'] as List? ?? const [],
      );
      topics.addAll(sessionTopics);

      final un = List<String>.from(
        data['unresolvedConcerns'] as List? ?? const [],
      );
      unresolved.addAll(un);

      final emotion = (data['dominantEmotion'] as String? ?? 'neutral')
          .toLowerCase();
      emotionFreq[emotion] = (emotionFreq[emotion] ?? 0) + 1;
    }

    final topicText = topics.isEmpty
        ? 'general wellbeing'
        : topics.take(4).join(', ');
    final chatSummary =
        'Recent conversations mostly covered $topicText. Responses tailored to emotional context.';

    return {
      'chatSummary': chatSummary,
      'unresolvedConcerns': unresolved.take(6).toList(),
    };
  }

  String _normalizeLevel(String level) {
    final l = level.toLowerCase();
    if (l.contains('high')) return 'high';
    if (l.contains('low')) return 'low';
    return 'moderate';
  }

  Future<String> _resolveUserName() async {
    try {
      final userDoc = await _firestore.collection('users').doc(_uid).get();
      final data = userDoc.data() ?? const <String, dynamic>{};

      final candidates = <String?>[
        data['fullName'] as String?,
        data['name'] as String?,
        data['firstName'] as String?,
        data['username'] as String?,
        data['userName'] as String?,
        data['nickname'] as String?,
        _auth.currentUser?.displayName,
      ];

      String resolved = '';
      for (final candidate in candidates) {
        final first = _deriveFirstName(candidate);
        if (first.isNotEmpty) {
          resolved = first;
          break;
        }
      }

      if (resolved.isEmpty) {
        final email = _auth.currentUser?.email ?? '';
        if (email.contains('@')) {
          final localPart = email.split('@').first.replaceAll('.', ' ').trim();
          resolved = _deriveFirstName(localPart);
        }
      }

      return resolved.isEmpty ? 'there' : resolved;
    } catch (_) {
      return 'there';
    }
  }

  String _deriveFirstName(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return '';
    final first = value
        .split(RegExp(r'\s+'))
        .firstWhere((p) => p.trim().isNotEmpty, orElse: () => '');
    final lowered = first.toLowerCase();
    if (lowered.isEmpty ||
        lowered == 'there' ||
        lowered == 'user' ||
        lowered == 'unknown') {
      return '';
    }
    return first;
  }

  String _buildKeyPatternSummary({
    required Map<String, dynamic> moodCtx,
    required Map<String, dynamic> questionnaireCtx,
    required Map<String, dynamic> journalCtx,
    required Map<String, dynamic> chatCtx,
  }) {
    final trend = moodCtx['moodTrend'];
    final stress = questionnaireCtx['stressLevel'];
    final loneliness = questionnaireCtx['lonelinessLevel'];
    final sentiment = journalCtx['journalSentiment'];
    return 'Mood: $trend, Stress: $stress, Loneliness: $loneliness. Journal sentiment: $sentiment.';
  }
}
