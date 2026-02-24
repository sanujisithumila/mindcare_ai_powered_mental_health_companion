import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/questionnaire_response_model.dart';

class QuestionnaireService {
  static final QuestionnaireService _instance =
      QuestionnaireService._internal();
  factory QuestionnaireService() => _instance;
  QuestionnaireService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  String _getTodayDate() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<bool> hasCompletedToday() async {
    if (_userId == null) return false;

    try {
      final doc = await _firestore
          .collection('questionnaire_responses')
          .doc(_userId)
          .collection('responses')
          .doc(_getTodayDate())
          .get();

      return doc.exists;
    } catch (e) {
      debugPrint("Error checking completion: $e");
      return false;
    }
  }

  /// Returns true if the user has completed the questionnaire at least once.
  Future<bool> hasEverCompleted() async {
    if (_userId == null) return false;
    try {
      final snap = await _firestore
          .collection('questionnaire_responses')
          .doc(_userId)
          .collection('responses')
          .limit(1)
          .get();
      return snap.docs.isNotEmpty;
    } catch (e) {
      debugPrint('Error checking questionnaire completion: $e');
      return false;
    }
  }

  /// Returns the date of the most recent questionnaire completion, or null
  /// if the user has never completed it.  Document IDs are YYYY-MM-DD strings
  /// so ordering alphabetically descending gives the most recent.
  Future<DateTime?> getLastCompletionDate() async {
    if (_userId == null) return null;
    try {
      final snap = await _firestore
          .collection('questionnaire_responses')
          .doc(_userId)
          .collection('responses')
          .orderBy(FieldPath.documentId, descending: true)
          .limit(1)
          .get();
      if (snap.docs.isEmpty) return null;
      return DateTime.tryParse(snap.docs.first.id);
    } catch (e) {
      debugPrint('Error getting last completion date: $e');
      return null;
    }
  }

  Future<void> saveResponse({
    required List<int> stressResponses,
    required List<int> anxietyResponses,
    required List<int> lonelinessResponses,
    List<bool>? stressReverseFlags,
    List<bool>? anxietyReverseFlags,
    List<bool>? lonelinessReverseFlags,
    String? questionnaireSetId,
    String? questionnaireSetName,
  }) async {
    if (_userId == null) throw Exception('User not authenticated');

    final adjustedStress = _adjustForReverse(
      stressResponses,
      stressReverseFlags ?? List.filled(stressResponses.length, false),
    );
    final adjustedAnxiety = _adjustForReverse(
      anxietyResponses,
      anxietyReverseFlags ?? List.filled(anxietyResponses.length, false),
    );
    final adjustedLoneliness = _adjustForReverse(
      lonelinessResponses,
      lonelinessReverseFlags ?? List.filled(lonelinessResponses.length, false),
    );

    final stressScore = _calculateScore(adjustedStress);
    final anxietyScore = _calculateScore(adjustedAnxiety);
    final lonelinessScore = _calculateScore(adjustedLoneliness);

    final response = QuestionnaireResponseModel(
      userId: _userId!,
      date: DateTime.now(),
      stress: CategoryResponse(
        responses: stressResponses,
        score: stressScore,
        level: _classifyLevel(stressScore, 'stress'),
      ),
      anxiety: CategoryResponse(
        responses: anxietyResponses,
        score: anxietyScore,
        level: _classifyLevel(anxietyScore, 'anxiety'),
      ),
      loneliness: CategoryResponse(
        responses: lonelinessResponses,
        score: lonelinessScore,
        level: _classifyLevel(lonelinessScore, 'loneliness'),
      ),
      overallScore: (stressScore + anxietyScore + lonelinessScore) / 3,
      completedAt: DateTime.now(),
    );

    await _firestore
        .collection('questionnaire_responses')
        .doc(_userId)
        .collection('responses')
        .doc(_getTodayDate())
        .set(response.toFirestore());

    await _saveEmotionalClassification(
      stressLevel: response.stress.level,
      anxietyLevel: response.anxiety.level,
      lonelinessLevel: response.loneliness.level,
      overallScore: response.overallScore,
      questionnaireSetId: questionnaireSetId,
      questionnaireSetName: questionnaireSetName,
    );
  }

  List<int> _adjustForReverse(List<int> responses, List<bool> reverseFlags) {
    List<int> adjusted = [];
    for (int i = 0; i < responses.length; i++) {
      if (reverseFlags[i]) {
        adjusted.add(6 - responses[i]);
      } else {
        adjusted.add(responses[i]);
      }
    }
    return adjusted;
  }

  double _calculateScore(List<int> responses) {
    if (responses.isEmpty) return 0.0;
    return responses.reduce((a, b) => a + b) / responses.length;
  }

  String _classifyLevel(double averageScore, String category) {
    if (category == 'stress') {
      if (averageScore <= 2.5) return 'Low';
      if (averageScore <= 3.5) return 'Medium';
      return 'High';
    } else if (category == 'anxiety') {
      if (averageScore <= 2.3) return 'Low';
      if (averageScore <= 3.5) return 'Medium';
      return 'High';
    } else if (category == 'loneliness') {
      if (averageScore <= 2.5) return 'Low';
      if (averageScore <= 3.5) return 'Medium';
      return 'High';
    }

    if (averageScore <= 2.5) return 'Low';
    if (averageScore <= 3.5) return 'Medium';
    return 'High';
  }

  Future<void> _saveEmotionalClassification({
    required String stressLevel,
    required String anxietyLevel,
    required String lonelinessLevel,
    required double overallScore,
    String? questionnaireSetId,
    String? questionnaireSetName,
  }) async {
    if (_userId == null) return;

    try {
      await _firestore.collection('emotional_states').doc(_userId).set({
        'stressLevel': stressLevel,
        'anxietyLevel': anxietyLevel,
        'lonelinessLevel': lonelinessLevel,
        'overallScore': overallScore,
        'lastAssessment': FieldValue.serverTimestamp(),
        'questionnaireSetId': questionnaireSetId,
        'questionnaireSetName': questionnaireSetName,
      }, SetOptions(merge: true));

      debugPrint('Emotional classification saved for chatbot personalization');
    } catch (e) {
      debugPrint('Error saving emotional classification: $e');
    }
  }

  Future<Map<String, dynamic>?> getEmotionalState() async {
    if (_userId == null) return null;

    try {
      final doc = await _firestore
          .collection('emotional_states')
          .doc(_userId)
          .get();

      return doc.exists ? doc.data() : null;
    } catch (e) {
      debugPrint('Error fetching emotional state: $e');
      return null;
    }
  }

  Future<List<QuestionnaireResponseModel>> getRecentResponses({
    int limit = 7,
  }) async {
    if (_userId == null) return [];

    try {
      final snapshot = await _firestore
          .collection('questionnaire_responses')
          .doc(_userId)
          .collection('responses')
          .orderBy('date', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => QuestionnaireResponseModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      debugPrint('Error fetching recent responses: $e');
      return [];
    }
  }
}
