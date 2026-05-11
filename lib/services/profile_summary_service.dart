import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileSummaryService {
  ProfileSummaryService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<Map<String, dynamic>> getOrRefreshProfileSummary(
    String uid, {
    bool forceRefresh = false,
  }) async {
    final userRef = _firestore.collection('users').doc(uid);
    final userSnap = await userRef.get();
    final data = userSnap.data() ?? <String, dynamic>{};

    final existing = data['profileSummary'];
    final existingSummary = existing is Map
        ? Map<String, dynamic>.from(existing)
        : <String, dynamic>{};

    final existingMetaRaw = data['profileSummaryMeta'];
    final existingMeta = existingMetaRaw is Map
        ? Map<String, dynamic>.from(existingMetaRaw)
        : <String, dynamic>{};

    final currentMeta = await _collectSourceMeta(uid);

    // Conservative refresh rules: only regenerate summary on meaningful signals.
    if (forceRefresh || existingSummary.isEmpty) {
      final generated = await _generateSummary(uid);
      await userRef.set({
        'profileSummary': {
          ...generated,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        'profileSummaryMeta': {
          ...currentMeta,
          'lastGeneratedAt': FieldValue.serverTimestamp(),
        },
      }, SetOptions(merge: true));
      return generated;
    }

    // If questionnaire changed since last summary generation, refresh immediately.
    final lastGeneratedAt = _readDate(existingMeta['lastGeneratedAt']);
    final oldQuestionnaireAt = _readDate(existingMeta['questionnaireLatestAt']);
    final newQuestionnaireAt = _readDate(currentMeta['questionnaireLatestAt']);
    if (newQuestionnaireAt != null &&
        (oldQuestionnaireAt == null ||
            newQuestionnaireAt.isAfter(oldQuestionnaireAt))) {
      final generated = await _generateSummary(uid);
      await userRef.set({
        'profileSummary': {
          ...generated,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        'profileSummaryMeta': {
          ...currentMeta,
          'lastGeneratedAt': FieldValue.serverTimestamp(),
        },
      }, SetOptions(merge: true));
      return generated;
    }

    // If we don't know when the last generation occurred, fall back to prior
    // heuristic (requires multiple changed signals).
    if (lastGeneratedAt == null) {
      final shouldRefresh = _hasEnoughNewData(existingMeta, currentMeta);
      if (!shouldRefresh) return existingSummary;
      final generated = await _generateSummary(uid);
      await userRef.set({
        'profileSummary': {
          ...generated,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        'profileSummaryMeta': {
          ...currentMeta,
          'lastGeneratedAt': FieldValue.serverTimestamp(),
        },
      }, SetOptions(merge: true));
      return generated;
    }

    // Compute counts and signals since lastGeneratedAt.
    final journalSinceSnap = await _firestore
        .collection('users')
        .doc(uid)
        .collection('journal_entries')
        .where('createdAt', isGreaterThan: Timestamp.fromDate(lastGeneratedAt))
        .get();
    final newJournalCount = journalSinceSnap.docs.length;

    final moodSinceSnap = await _firestore
        .collection('moods')
        .doc(uid)
        .collection('dates')
        .where('timestamp', isGreaterThan: Timestamp.fromDate(lastGeneratedAt))
        .get();
    final newMoodCount = moodSinceSnap.docs.length;

    final sessionsSinceSnap = await _firestore
        .collection('users')
        .doc(uid)
        .collection('chat_sessions')
        .where('updatedAt', isGreaterThan: Timestamp.fromDate(lastGeneratedAt))
        .get();
    final newSessionCount = sessionsSinceSnap.docs.length;

    DateTime? preferencesLatest;
    try {
      final prefDoc = await _firestore
          .collection('users')
          .doc(uid)
          .collection('preferences')
          .doc('latest')
          .get();
      if (prefDoc.exists)
        preferencesLatest = _readDate(prefDoc.data()?['updatedAt']);
    } catch (_) {}

    final prefsChanged =
        preferencesLatest != null && preferencesLatest.isAfter(lastGeneratedAt);

    final daysSince = DateTime.now().difference(lastGeneratedAt).inDays;

    final shouldRefreshNow =
        newJournalCount >= 3 ||
        newMoodCount >= 5 ||
        newSessionCount >= 5 ||
        daysSince >= 7 ||
        prefsChanged;

    if (!shouldRefreshNow) return existingSummary;

    final generated = await _generateSummary(uid);
    await userRef.set({
      'profileSummary': {
        ...generated,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      'profileSummaryMeta': {
        ...currentMeta,
        'lastGeneratedAt': FieldValue.serverTimestamp(),
      },
    }, SetOptions(merge: true));

    return generated;
  }

  Future<Map<String, dynamic>> _collectSourceMeta(String uid) async {
    final journalLatest = await _latestTimestamp(
      _firestore
          .collection('journal_entries')
          .where('uid', isEqualTo: uid)
          .orderBy('createdAt', descending: true)
          .limit(1),
      'createdAt',
    );

    final moodLatest = await _latestTimestamp(
      _firestore
          .collection('moods')
          .doc(uid)
          .collection('dates')
          .orderBy('timestamp', descending: true)
          .limit(1),
      'timestamp',
    );

    final questionnaireLatest = await _latestTimestamp(
      _firestore
          .collection('questionnaire_responses')
          .doc(uid)
          .collection('responses')
          .orderBy('createdAt', descending: true)
          .limit(1),
      'createdAt',
    );

    return {
      'journalLatestAt': journalLatest,
      'moodLatestAt': moodLatest,
      'questionnaireLatestAt': questionnaireLatest,
    };
  }

  bool _hasEnoughNewData(
    Map<String, dynamic> oldMeta,
    Map<String, dynamic> newMeta,
  ) {
    DateTime? oldJournal = _readDate(oldMeta['journalLatestAt']);
    DateTime? oldMood = _readDate(oldMeta['moodLatestAt']);
    DateTime? oldQuestionnaire = _readDate(oldMeta['questionnaireLatestAt']);

    DateTime? newJournal = _readDate(newMeta['journalLatestAt']);
    DateTime? newMood = _readDate(newMeta['moodLatestAt']);
    DateTime? newQuestionnaire = _readDate(newMeta['questionnaireLatestAt']);

    var changedSignals = 0;
    if (newJournal != null &&
        (oldJournal == null || newJournal.isAfter(oldJournal))) {
      changedSignals++;
    }
    if (newMood != null && (oldMood == null || newMood.isAfter(oldMood))) {
      changedSignals++;
    }
    if (newQuestionnaire != null &&
        (oldQuestionnaire == null ||
            newQuestionnaire.isAfter(oldQuestionnaire))) {
      changedSignals++;
    }

    return changedSignals >= 2;
  }

  Future<Map<String, dynamic>> _generateSummary(String uid) async {
    final moodSnap = await _firestore
        .collection('moods')
        .doc(uid)
        .collection('dates')
        .orderBy('timestamp', descending: true)
        .limit(10)
        .get();

    final latestMoodRating = moodSnap.docs.isEmpty
        ? 3.0
        : ((moodSnap.docs.first.data()['rating'] as num?)?.toDouble() ?? 3.0);

    final avgMood = moodSnap.docs.isEmpty
        ? 3.0
        : moodSnap.docs
                  .map((d) => ((d.data()['rating'] as num?)?.toDouble() ?? 3.0))
                  .reduce((a, b) => a + b) /
              moodSnap.docs.length;

    final qSnap = await _firestore
        .collection('questionnaire_responses')
        .doc(uid)
        .collection('responses')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();

    final qData = qSnap.docs.isEmpty
        ? <String, dynamic>{}
        : Map<String, dynamic>.from(qSnap.docs.first.data());

    final stress = ((qData['stress_score'] as num?)?.toDouble() ?? 3.0);
    final anxiety = ((qData['anxiety_score'] as num?)?.toDouble() ?? 3.0);
    final loneliness = ((qData['loneliness_score'] as num?)?.toDouble() ?? 3.0);

    final emotionalState = _deriveEmotionalState(
      mood: latestMoodRating,
      stress: stress,
      anxiety: anxiety,
      loneliness: loneliness,
    );

    return {
      'currentMood': _levelFromScore(latestMoodRating),
      'avgMood': double.parse(avgMood.toStringAsFixed(2)),
      'stressLevel': _levelFromScore(stress),
      'anxietyLevel': _levelFromScore(anxiety),
      'lonelinessLevel': _levelFromScore(loneliness),
      'emotionalState': emotionalState,
      'riskLevel': (stress >= 4.2 || anxiety >= 4.2) ? 'high' : 'moderate',
      'conversationSummary':
          'User prefers concise empathetic support with practical next steps.',
      'summaryVersion': 1,
    };
  }

  String _deriveEmotionalState({
    required double mood,
    required double stress,
    required double anxiety,
    required double loneliness,
  }) {
    if (stress >= 4 || anxiety >= 4) return 'high_distress';
    if (mood <= 2.2 || loneliness >= 4) return 'low';
    if (mood >= 3.8 && stress <= 3) return 'stable_positive';
    return 'neutral';
  }

  String _levelFromScore(double score) {
    if (score >= 4.0) return 'high';
    if (score <= 2.0) return 'low';
    return 'moderate';
  }

  Future<DateTime?> _latestTimestamp(
    Query<Map<String, dynamic>> query,
    String field,
  ) async {
    try {
      final snap = await query.get();
      if (snap.docs.isEmpty) return null;
      final value = snap.docs.first.data()[field];
      return _readDate(value);
    } catch (_) {
      return null;
    }
  }

  DateTime? _readDate(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    return null;
  }
}
