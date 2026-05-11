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

  /// Subcollection path: moods/{userId}/dates/{dateKey}
  /// All date documents for a user live inside one user document — no clutter.
  CollectionReference<Map<String, dynamic>> get _datesRef {
    if (_userId == null) throw Exception('User not authenticated');
    return _firestore.collection('moods').doc(_userId).collection('dates');
  }

  DocumentReference<Map<String, dynamic>> _moodDoc(String dateKey) =>
      _datesRef.doc(dateKey);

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

    await _moodDoc(dateKey).set(mood.toFirestore());
  }

  Future<MoodModel?> getTodayMood() async {
    if (_userId == null) return null;

    final dateKey = _formatDate(DateTime.now());
    final doc = await _moodDoc(dateKey).get();

    if (!doc.exists) return null;
    return MoodModel.fromFirestore(doc);
  }

  Future<List<MoodModel>> getWeeklyMoods() async {
    if (_userId == null) return [];

    final today = DateTime.now();
    final monday = today.subtract(Duration(days: today.weekday - 1));

    final List<Future<DocumentSnapshot>> fetches = [];
    for (int i = 0; i < 7; i++) {
      final date = monday.add(Duration(days: i));
      fetches.add(_moodDoc(_formatDate(date)).get());
    }

    final docs = await Future.wait(fetches);
    return docs
        .where((d) => d.exists)
        .map((d) => MoodModel.fromFirestore(d))
        .toList();
  }

  /// Returns the last [n] days of mood entries (including today if present).
  Future<List<MoodModel>> getLastNDaysMoods(int n) async {
    if (_userId == null) return [];

    final today = DateTime.now();
    final List<Future<DocumentSnapshot>> fetches = [];
    for (int i = 0; i < n; i++) {
      final date = today.subtract(Duration(days: i));
      fetches.add(_moodDoc(_formatDate(date)).get());
    }

    final docs = await Future.wait(fetches);
    return docs
        .where((d) => d.exists)
        .map((d) => MoodModel.fromFirestore(d))
        .toList();
  }

  Future<List<MoodModel>> getAllMoods() async {
    if (_userId == null) return [];

    final snapshot = await _datesRef.get();
    return snapshot.docs
        .where((d) => d.exists)
        .map((d) => MoodModel.fromFirestore(d))
        .toList();
  }

  Future<MoodModel?> getMoodByDate(DateTime date) async {
    if (_userId == null) return null;

    final doc = await _moodDoc(_formatDate(date)).get();
    if (!doc.exists) return null;
    return MoodModel.fromFirestore(doc);
  }

  Future<bool> hasMoodToday() async {
    final mood = await getTodayMood();
    return mood != null;
  }

  /// Returns the count of consecutive days with a mood log.
  /// Counts backwards from today. If today has no entry yet, starts from
  /// yesterday so the streak isn't reset mid-day before the user logs.
  Future<int> getConsecutiveMoodDays() async {
    if (_userId == null) return 0;

    int streak = 0;
    DateTime date = DateTime.now();
    bool checkedToday = false;

    for (int i = 0; i < 91; i++) {
      final doc = await _moodDoc(_formatDate(date)).get();
      if (!doc.exists) {
        // If today hasn't been logged yet, skip to yesterday and keep going
        if (!checkedToday) {
          checkedToday = true;
          date = date.subtract(const Duration(days: 1));
          continue;
        }
        break;
      }
      checkedToday = true;
      streak++;
      date = date.subtract(const Duration(days: 1));
    }

    return streak;
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
