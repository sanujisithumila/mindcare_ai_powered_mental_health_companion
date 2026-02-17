import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/mood_model.dart';

class MoodService {
  static final MoodService _instance = MoodService._internal();
  factory MoodService() => _instance;
  MoodService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  Future<void> saveMood({
    required int moodRating,
    required String moodLabel,
  }) async {
    if (_userId == null) throw Exception('User not authenticated');

    final today = DateTime.now();
    final dateKey = _formatDate(today);

    final mood = MoodModel(
      userId: _userId,
      rating: moodRating,
      label: moodLabel,
      date: dateKey,
      timestamp: today,
    );

    await _firestore
        .collection('moods')
        .doc('${_userId}_$dateKey')
        .set(mood.toFirestore());
  }

  Future<MoodModel?> getTodayMood() async {
    if (_userId == null) return null;

    final today = DateTime.now();
    final dateKey = _formatDate(today);

    final doc = await _firestore
        .collection('moods')
        .doc('${_userId}_$dateKey')
        .get();

    if (!doc.exists) return null;
    return MoodModel.fromFirestore(doc);
  }

  Future<List<MoodModel>> getWeeklyMoods() async {
    if (_userId == null) return [];

    final today = DateTime.now();
    final weekAgo = today.subtract(const Duration(days: 7));

    final snapshot = await _firestore
        .collection('moods')
        .where('userId', isEqualTo: _userId)
        .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(weekAgo))
        .orderBy('timestamp', descending: false)
        .get();

    return snapshot.docs.map((doc) => MoodModel.fromFirestore(doc)).toList();
  }

  Future<MoodModel?> getMoodByDate(DateTime date) async {
    if (_userId == null) return null;

    final dateKey = _formatDate(date);
    final doc = await _firestore
        .collection('moods')
        .doc('${_userId}_$dateKey')
        .get();

    if (!doc.exists) return null;
    return MoodModel.fromFirestore(doc);
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<bool> hasMoodToday() async {
    final mood = await getTodayMood();
    return mood != null;
  }
}
