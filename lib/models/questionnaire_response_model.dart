import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryResponse {
  final List<int> responses;
  final double score;
  final String level;

  CategoryResponse({
    required this.responses,
    required this.score,
    required this.level,
  });

  factory CategoryResponse.fromMap(Map<String, dynamic> map) {
    return CategoryResponse(
      responses: List<int>.from(map['responses'] ?? []),
      score: (map['score'] ?? 0.0).toDouble(),
      level: map['level'] ?? 'Low',
    );
  }

  Map<String, dynamic> toMap() {
    return {'responses': responses, 'score': score, 'level': level};
  }
}

class QuestionnaireResponseModel {
  final String? id;
  final String userId;
  final DateTime date;
  final CategoryResponse stress;
  final CategoryResponse anxiety;
  final CategoryResponse loneliness;
  final double overallScore;
  final DateTime? completedAt;

  QuestionnaireResponseModel({
    this.id,
    required this.userId,
    required this.date,
    required this.stress,
    required this.anxiety,
    required this.loneliness,
    required this.overallScore,
    this.completedAt,
  });

  factory QuestionnaireResponseModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return QuestionnaireResponseModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      stress: CategoryResponse.fromMap(data['stress'] ?? {}),
      anxiety: CategoryResponse.fromMap(data['anxiety'] ?? {}),
      loneliness: CategoryResponse.fromMap(data['loneliness'] ?? {}),
      overallScore: (data['overallScore'] ?? 0.0).toDouble(),
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'date': Timestamp.fromDate(date),
      'stress': stress.toMap(),
      'anxiety': anxiety.toMap(),
      'loneliness': loneliness.toMap(),
      'overallScore': overallScore,
      'completedAt': completedAt != null
          ? Timestamp.fromDate(completedAt!)
          : FieldValue.serverTimestamp(),
    };
  }
}
