import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/questionnaire_set_model.dart';

class QuestionnaireSetService {
  static final QuestionnaireSetService _instance =
      QuestionnaireSetService._internal();
  factory QuestionnaireSetService() => _instance;
  QuestionnaireSetService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  Future<void> initializeDefaultQuestionnaires() async {
    try {
      final existing = await _firestore
          .collection('questionnaire_sets')
          .where('name', isEqualTo: 'Original Set V1')
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        print('✅ Questionnaires already initialized');
        return;
      }

      final originalSetV1 = QuestionnaireSetModel(
        name: 'Original Set V1',
        version: 1,
        isActive: true,
        categories: [
          CategorySetModel(
            category: 'stress',
            version: 1,
            questions: [
              QuestionModel(
                id: 1,
                text:
                    'In the past week, how often have you felt overwhelmed by responsibilities?',
                isReverse: false,
              ),
              QuestionModel(
                id: 2,
                text:
                    'In the past week, how often have you felt unable to control important things in your life?',
                isReverse: false,
              ),
              QuestionModel(
                id: 3,
                text:
                    'In the past week, how often have you felt nervous or stressed?',
                isReverse: false,
              ),
              QuestionModel(
                id: 4,
                text:
                    'In the past week, how often have you felt difficulties piling up so high that you could not overcome them?',
                isReverse: false,
              ),
              QuestionModel(
                id: 5,
                text:
                    'In the past week, how often have you felt confident in handling personal problems?',
                isReverse: true,
              ),
              QuestionModel(
                id: 6,
                text:
                    'In the past week, how often have you felt that things were going your way?',
                isReverse: true,
              ),
            ],
          ),
          CategorySetModel(
            category: 'anxiety',
            version: 1,
            questions: [
              QuestionModel(
                id: 7,
                text:
                    'In the past week, how often have you felt close to panic?',
                isReverse: false,
              ),
              QuestionModel(
                id: 8,
                text:
                    'In the past week, how often have you experienced sudden fear without clear reason?',
                isReverse: false,
              ),
              QuestionModel(
                id: 9,
                text:
                    'In the past week, how often have you felt your heart racing or trembling?',
                isReverse: false,
              ),
              QuestionModel(
                id: 10,
                text:
                    'In the past week, how often have you found it difficult to relax?',
                isReverse: false,
              ),
              QuestionModel(
                id: 11,
                text:
                    'In the past week, how often have you worried excessively about small matters?',
                isReverse: false,
              ),
              QuestionModel(
                id: 12,
                text:
                    'In the past week, how often have you felt afraid that something bad might happen?',
                isReverse: false,
              ),
            ],
          ),
          CategorySetModel(
            category: 'loneliness',
            version: 1,
            questions: [
              QuestionModel(
                id: 13,
                text: 'In the past week, how often have you felt left out?',
                isReverse: false,
              ),
              QuestionModel(
                id: 14,
                text:
                    'In the past week, how often have you felt isolated from others?',
                isReverse: false,
              ),
              QuestionModel(
                id: 15,
                text:
                    'In the past week, how often have you felt lacking companionship?',
                isReverse: false,
              ),
              QuestionModel(
                id: 16,
                text:
                    'In the past week, how often have you felt understood by people around you?',
                isReverse: true,
              ),
              QuestionModel(
                id: 17,
                text:
                    'In the past week, how often have you felt connected to others?',
                isReverse: true,
              ),
              QuestionModel(
                id: 18,
                text:
                    'In the past week, how often have you felt that no one really knows you well?',
                isReverse: false,
              ),
            ],
          ),
        ],
      );

      final setV2 = QuestionnaireSetModel(
        name: 'Dynamic Set V2',
        version: 2,
        isActive: true,
        categories: [
          CategorySetModel(
            category: 'stress',
            version: 2,
            questions: [
              QuestionModel(
                id: 1,
                text:
                    'How often have you felt mentally exhausted at the end of the day?',
                isReverse: false,
              ),
              QuestionModel(
                id: 2,
                text: 'How often have you felt pressured by expectations?',
                isReverse: false,
              ),
              QuestionModel(
                id: 3,
                text:
                    'How often have you felt frustrated by things outside your control?',
                isReverse: false,
              ),
              QuestionModel(
                id: 4,
                text:
                    'How often have you felt unable to manage your workload effectively?',
                isReverse: false,
              ),
              QuestionModel(
                id: 5,
                text: 'How often have you felt calm when facing challenges?',
                isReverse: true,
              ),
              QuestionModel(
                id: 6,
                text:
                    'How often have you felt capable of handling daily demands?',
                isReverse: true,
              ),
            ],
          ),
          CategorySetModel(
            category: 'anxiety',
            version: 2,
            questions: [
              QuestionModel(
                id: 7,
                text: 'How often have you felt restless or on edge?',
                isReverse: false,
              ),
              QuestionModel(
                id: 8,
                text:
                    'How often have you had trouble sleeping because of worries?',
                isReverse: false,
              ),
              QuestionModel(
                id: 9,
                text: 'How often have you avoided situations due to fear?',
                isReverse: false,
              ),
              QuestionModel(
                id: 10,
                text:
                    'How often have you felt tension in your body without clear reason?',
                isReverse: false,
              ),
              QuestionModel(
                id: 11,
                text: 'How often have you felt uneasy in social situations?',
                isReverse: false,
              ),
              QuestionModel(
                id: 12,
                text:
                    'How often have you experienced sudden shortness of breath due to nervousness?',
                isReverse: false,
              ),
            ],
          ),
          CategorySetModel(
            category: 'loneliness',
            version: 2,
            questions: [
              QuestionModel(
                id: 13,
                text:
                    'How often have you felt emotionally distant from others?',
                isReverse: false,
              ),
              QuestionModel(
                id: 14,
                text:
                    'How often have you felt that people do not truly understand you?',
                isReverse: false,
              ),
              QuestionModel(
                id: 15,
                text: 'How often have you wished for closer relationships?',
                isReverse: false,
              ),
              QuestionModel(
                id: 16,
                text:
                    'How often have you felt satisfied with your social interactions?',
                isReverse: true,
              ),
              QuestionModel(
                id: 17,
                text: 'How often have you felt supported by friends or family?',
                isReverse: true,
              ),
              QuestionModel(
                id: 18,
                text: 'How often have you felt alone even when around others?',
                isReverse: false,
              ),
            ],
          ),
        ],
      );

      await _firestore
          .collection('questionnaire_sets')
          .add(originalSetV1.toFirestore());
      await _firestore
          .collection('questionnaire_sets')
          .add(setV2.toFirestore());

      print('✅ Successfully initialized questionnaire sets');
    } catch (e) {
      print('❌ Error initializing questionnaires: $e');
      rethrow;
    }
  }

  Future<QuestionnaireSetModel?> getActiveQuestionnaire() async {
    try {
      final snapshot = await _firestore
          .collection('questionnaire_sets')
          .where('isActive', isEqualTo: true)
          .get();

      if (snapshot.docs.isEmpty) return null;

      final randomIndex = DateTime.now().millisecond % snapshot.docs.length;
      return QuestionnaireSetModel.fromFirestore(snapshot.docs[randomIndex]);
    } catch (e) {
      print('Error fetching questionnaire: $e');
      return null;
    }
  }

  Future<QuestionnaireSetModel?> getQuestionnaireByName(String name) async {
    try {
      final snapshot = await _firestore
          .collection('questionnaire_sets')
          .where('name', isEqualTo: name)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;
      return QuestionnaireSetModel.fromFirestore(snapshot.docs.first);
    } catch (e) {
      print('Error fetching questionnaire by name: $e');
      return null;
    }
  }

  Future<List<QuestionnaireSetModel>> getAllActiveQuestionnaires() async {
    try {
      final snapshot = await _firestore
          .collection('questionnaire_sets')
          .where('isActive', isEqualTo: true)
          .get();

      return snapshot.docs
          .map((doc) => QuestionnaireSetModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error fetching all questionnaires: $e');
      return [];
    }
  }

  Future<void> updateQuestionnaireStatus(
    String questionnaireId,
    bool isActive,
  ) async {
    try {
      await _firestore
          .collection('questionnaire_sets')
          .doc(questionnaireId)
          .update({
            'isActive': isActive,
            'updatedAt': FieldValue.serverTimestamp(),
          });
      print('✅ Updated questionnaire status');
    } catch (e) {
      print('Error updating questionnaire status: $e');
      rethrow;
    }
  }
}
