import 'package:cloud_firestore/cloud_firestore.dart';

class MoodModel {
  final String? id;
  final String? userId;
  final int rating;
  final String label;
  final String date;
  final DateTime timestamp;

  MoodModel({
    this.id,
    this.userId,
    required this.rating,
    required this.label,
    required this.date,
    required this.timestamp,
  });

  factory MoodModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MoodModel(
      id: doc.id,
      userId: data['userId'],
      rating: data['rating'] ?? 0,
      label: data['label'] ?? '',
      date: data['date'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      if (userId != null) 'userId': userId,
      'rating': rating,
      'label': label,
      'date': date,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  static MoodModel empty() {
    return MoodModel(rating: 0, label: '', date: '', timestamp: DateTime.now());
  }
}
