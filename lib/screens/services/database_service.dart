import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/mood_log_model.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> saveDailyLog(MoodLogModel log) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception("No user logged in");

    await _db
        .collection('users')
        .doc(uid)
        .collection('daily_logs')
        .add(log.toMap());
  }
}
