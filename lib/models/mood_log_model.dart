import 'package:cloud_firestore/cloud_firestore.dart';

class MoodLogModel {
  final DateTime timestamp;
  final double moodRating;
  final double stressLevel;
  final double energyLevel;
  final int sleepHours;
  final Map<String, dynamic> questionnaireResponses;

  MoodLogModel({
    required this.timestamp,
    required this.moodRating,
    required this.stressLevel,
    required this.energyLevel,
    required this.sleepHours,
    required this.questionnaireResponses,
  });

  Map<String, dynamic> toMap() {
    return {
      'timestamp': Timestamp.fromDate(timestamp),
      'moodRating': moodRating,
      'stressLevel': stressLevel,
      'energyLevel': energyLevel,
      'sleepHours': sleepHours,
      'responses': questionnaireResponses,
      'analyzed': false,
    };
  }
}
