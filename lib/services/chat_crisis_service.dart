import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Handles crisis detection, assessment, and logging
class ChatCrisisService {
  ChatCrisisService._();
  static final ChatCrisisService instance = ChatCrisisService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser?.uid ?? 'anonymous';

  static const List<String> tier1Keywords = [
    'want to die',
    'wanna die',
    'kill myself',
    'end my life',
    'no reason to live',
    'goodbye forever',
    'not worth living',
    'better off dead',
    'suicide',
    'suicidal',
    'hurt myself',
    'hurting myself',
    'self harm',
    'self-harm',
    'cutting',
    'burning myself',
    'can\'t go on',
    'harm others',
  ];

  static const List<String> tier2Keywords = [
    'nothing will ever get better',
    'no hope',
    'completely alone forever',
    'no one cares',
    'i cant breathe',
    'i\'m falling apart',
    'i am falling apart',
  ];

  static const List<String> tier2EscalationPhrases = [
    'need urgent help',
    'not safe mentally',
    'breaking down',
    'spiraling',
  ];

  ({bool tier1, bool tier2}) assessCrisis(String text) {
    final lower = text.toLowerCase();
    final tier1 = tier1Keywords.any(lower.contains);
    if (tier1) return (tier1: true, tier2: false);
    final tier2 =
        tier2Keywords.any(lower.contains) ||
        tier2EscalationPhrases.any(lower.contains);
    return (tier1: false, tier2: tier2);
  }

  Future<void> logCrisisAlert({
    required String message,
    required String severity,
    String? sessionId,
    List<String> bookedCounsellorIds = const [],
    String? lastBookedCounsellorId,
  }) async {
    if (_uid == 'anonymous') return;
    try {
      // Map tier1/tier2 to riskLevel
      final riskLevel = severity == 'tier1' ? 'high' : 'elevated';

      await _firestore.collection('crisis_alerts').add({
        'userId': _uid,
        'message': message,
        'detectedAt': FieldValue.serverTimestamp(),
        'severity': severity,
        'riskLevel': riskLevel,
        'sessionId': sessionId,
        'status': 'active',
        'bookedCounsellors': bookedCounsellorIds,
        'lastBookedCounsellor': lastBookedCounsellorId,
        'resolved': false,
      });
      debugPrint('Crisis alert logged: $severity (riskLevel: $riskLevel)');
    } catch (e) {
      debugPrint('Crisis alert log error: $e');
    }
  }
}
