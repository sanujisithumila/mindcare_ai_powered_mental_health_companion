import 'package:cloud_firestore/cloud_firestore.dart';

class QuestionModel {
  final int id;
  final String text;
  final bool isReverse;

  QuestionModel({
    required this.id,
    required this.text,
    required this.isReverse,
  });

  factory QuestionModel.fromMap(Map<String, dynamic> map) {
    return QuestionModel(
      id: map['id'] ?? 0,
      text: map['text'] ?? '',
      isReverse: map['isReverse'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'text': text, 'isReverse': isReverse};
  }
}

class CategorySetModel {
  final String category;
  final int version;
  final List<QuestionModel> questions;

  CategorySetModel({
    required this.category,
    required this.version,
    required this.questions,
  });

  factory CategorySetModel.fromMap(Map<String, dynamic> map) {
    return CategorySetModel(
      category: map['category'] ?? '',
      version: map['version'] ?? 1,
      questions:
          (map['questions'] as List<dynamic>?)
              ?.map((q) => QuestionModel.fromMap(q as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'category': category,
      'version': version,
      'questions': questions.map((q) => q.toMap()).toList(),
    };
  }
}

class QuestionnaireSetModel {
  final String? id;
  final String name;
  final int version;
  final bool isActive;
  final List<CategorySetModel> categories;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  QuestionnaireSetModel({
    this.id,
    required this.name,
    required this.version,
    required this.isActive,
    required this.categories,
    this.createdAt,
    this.updatedAt,
  });

  factory QuestionnaireSetModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return QuestionnaireSetModel(
      id: doc.id,
      name: data['name'] ?? '',
      version: data['version'] ?? 1,
      isActive: data['isActive'] ?? true,
      categories:
          (data['categories'] as List<dynamic>?)
              ?.map((c) => CategorySetModel.fromMap(c as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'version': version,
      'isActive': isActive,
      'categories': categories.map((c) => c.toMap()).toList(),
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
