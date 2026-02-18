import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DataPrivacyService {
  static final DataPrivacyService _instance = DataPrivacyService._internal();
  factory DataPrivacyService() => _instance;
  DataPrivacyService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<bool> deleteAllUserData() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    try {
      final batch = _firestore.batch();

      final userDoc = _firestore.collection('users').doc(user.uid);
      batch.delete(userDoc);

      final moodLogs = await _firestore
          .collection('mood_logs')
          .where('userId', isEqualTo: user.uid)
          .get();
      for (var doc in moodLogs.docs) {
        batch.delete(doc.reference);
      }

      final journals = await _firestore
          .collection('journals')
          .where('userId', isEqualTo: user.uid)
          .get();
      for (var doc in journals.docs) {
        batch.delete(doc.reference);
      }

      final sessions = await _firestore
          .collection('sessions')
          .where('userId', isEqualTo: user.uid)
          .get();
      for (var doc in sessions.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();

      await _storage.deleteAll();

      await user.delete();

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> saveConsentRecord({
    required String userId,
    required Map<String, bool> consents,
  }) async {
    try {
      await _firestore.collection('user_consents').doc(userId).set({
        'userId': userId,
        'dataCollection': consents['dataCollection'] ?? false,
        'moodTracking': consents['moodTracking'] ?? false,
        'analytics': consents['analytics'] ?? false,
        'thirdPartySharing': consents['thirdPartySharing'] ?? false,
        'timestamp': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, bool>?> getUserConsents(String userId) async {
    try {
      final doc = await _firestore
          .collection('user_consents')
          .doc(userId)
          .get();
      if (!doc.exists) return null;

      final data = doc.data()!;
      return {
        'dataCollection': data['dataCollection'] ?? false,
        'moodTracking': data['moodTracking'] ?? false,
        'analytics': data['analytics'] ?? false,
        'thirdPartySharing': data['thirdPartySharing'] ?? false,
      };
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>> exportUserData() async {
    final user = _auth.currentUser;
    if (user == null) return {};

    try {
      final userData = await _firestore.collection('users').doc(user.uid).get();

      final moodLogs = await _firestore
          .collection('moods')
          .where('userId', isEqualTo: user.uid)
          .get();

      final journals = await _firestore
          .collection('journals')
          .where('userId', isEqualTo: user.uid)
          .get();

      return {
        'user': userData.data(),
        'moodLogs': moodLogs.docs.map((doc) => doc.data()).toList(),
        'journals': journals.docs.map((doc) => doc.data()).toList(),
        'exportDate': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      return {};
    }
  }
}
