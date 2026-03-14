import 'package:flutter/material.dart';

import 'package:firebase_auth/firebase_auth.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

class PersonalizedInsightCard extends StatefulWidget {
  const PersonalizedInsightCard({super.key});

  @override
  State<PersonalizedInsightCard> createState() =>
      _PersonalizedInsightCardState();
}

class _PersonalizedInsightCardState extends State<PersonalizedInsightCard> {
  String _userName = 'there';
  bool _isLoading = true;
  String _insightMessage = '';
  IconData _insightIcon = Icons.lightbulb_outline;
  Color _accentColor = const Color(0xFF4A90E2);
  Color _bgColor = const Color(0xFFEEF4FF);
  Color _borderColor = const Color(0xFFBDD5F5);

  @override
  void initState() {
    super.initState();
    _loadUserDataAndGenerateInsight();
  }
  Future<void> _loadUserDataAndGenerateInsight() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (userDoc.exists) {
        final data = userDoc.data();
        final fullName = data?['fullName'] ?? 'there';
        final firstName = fullName.split(' ').first;
        setState(() => _userName = firstName);
      }
      await _generateInsight(user.uid);
    } catch (e) {
      debugPrint('Error loading user data: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  Future<void> _generateInsight(String userId) async {

    // Priority 1: use questionnaire emotional state if available
    try {
      final esDoc = await FirebaseFirestore.instance
          .collection('emotional_states')
          .doc(userId)
          .get();
      if (esDoc.exists) {
        final d = esDoc.data()!;
        final stressLevel = (d['stressLevel'] as String?) ?? '';
        final anxietyLevel = (d['anxietyLevel'] as String?) ?? '';
        final lonelinessLevel = (d['lonelinessLevel'] as String?) ?? '';

        // Determine worst dimension for messaging
        bool isHigh =
            stressLevel == 'High' ||
            anxietyLevel == 'High' ||
            lonelinessLevel == 'High';
        bool isMedium =
            !isHigh &&
            (stressLevel == 'Medium' ||
                anxietyLevel == 'Medium' ||
                lonelinessLevel == 'Medium');
        if (isHigh) {
          String dim = stressLevel == 'High'
              ? 'stress'
              : anxietyLevel == 'High'
              ? 'anxiety'
              : 'loneliness';
          _setInsight(
            message: dim == 'loneliness'
                ? "It seems you might be feeling lonely, $_userName. Reaching out — even a small message to a friend — can make a real difference. 💙"
                : "It seems you might be under $dim, $_userName. Consider trying a breathing exercise or talking to someone you trust. 💙",
            icon: dim == 'loneliness'
                ? Icons.favorite_rounded
                : Icons.air_rounded,
            accent: const Color(0xFFE57373),
            bg: const Color(0xFFFFF0F0),
            border: const Color(0xFFFFCDD2),
          );
        } else if (isMedium) {
          _setInsight(
            message:
                "Take a moment for yourself today, $_userName. A short break, a walk, or a few deep breaths can help you reset. 🌿",
            icon: Icons.spa_outlined,
            accent: const Color(0xFFF4A261),
            bg: const Color(0xFFFFF8F0),
            border: const Color(0xFFFFDDB3),
          );
        } else {
          _setInsight(
            message:
                "You're doing well, $_userName! Keep maintaining your healthy habits — your consistency is paying off. 🌟",
            icon: Icons.emoji_emotions_outlined,
            accent: const Color(0xFF26A69A),
            bg: const Color(0xFFEFF7F6),
            border: const Color(0xFFB2DFDB),
          );
        }
        return;
      }
    } catch (e) {
      debugPrint('Error reading emotional state: $e');
    }

    // Priority 2: fall back to mood trend
    try {
      final moodSnap = await FirebaseFirestore.instance
          .collection('moods')
          .doc(userId)
          .collection('dates')
          .orderBy('timestamp', descending: true)
          .limit(7)
          .get();
      if (moodSnap.docs.isEmpty) {
        _setInsight(
          message:
              "Start tracking your mood daily, $_userName, to unlock personalised wellbeing insights! 😊",
          icon: Icons.tips_and_updates_outlined,
          accent: const Color(0xFF4A90E2),
          bg: const Color(0xFFEEF4FF),
          border: const Color(0xFFBDD5F5),
        );
        return;
      }
      final ratings = moodSnap.docs
          .map((d) => (d.data()['rating'] as num?)?.toInt() ?? 3)
          .toList();
      final avg = ratings.reduce((a, b) => a + b) / ratings.length;
      if (avg >= 4.0) {
        _setInsight(
          message:
              "You're on a great streak, $_userName! Your positive energy is something to be proud of. 🔥",
          icon: Icons.local_fire_department_rounded,
          accent: const Color(0xFF26A69A),
          bg: const Color(0xFFEFF7F6),
          border: const Color(0xFFB2DFDB),
        );
      } else if (avg >= 3.0) {
        _setInsight(
          message:
              "Things are looking stable, $_userName. Small moments of joy add up — keep noticing them. 🌿",
          icon: Icons.trending_up_rounded,
          accent: const Color(0xFF4A90E2),
          bg: const Color(0xFFEEF4FF),
          border: const Color(0xFFBDD5F5),
        );
      } else {
        _setInsight(
          message:
              "It's okay to not be okay, $_userName. We're here for you — try a breathing exercise or write in your journal. 💙",
          icon: Icons.favorite_outline_rounded,
          accent: const Color(0xFFE57373),
          bg: const Color(0xFFFFF0F0),
          border: const Color(0xFFFFCDD2),
        );
      }
    } catch (e) {
      debugPrint('Error generating mood insight: $e');
      _setInsight(
        message:
            "Keep up the great work, $_userName! You're doing amazing! 🌟",
        icon: Icons.star_outline,
        accent: const Color(0xFF4A90E2),
        bg: const Color(0xFFEEF4FF),
        border: const Color(0xFFBDD5F5),
      );
    }
  }
  void _setInsight({
    required String message,
    required IconData icon,
    required Color accent,
    required Color bg,
    required Color border,
  }) {
    if (mounted) {
      setState(() {
        _insightMessage = message;
        _insightIcon = icon;
        _accentColor = accent;
        _bgColor = bg;
        _borderColor = border;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingCard();
    }
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: _accentColor.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _accentColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_insightIcon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PERSONALIZED INSIGHT',
                      style: TextStyle(
                        color: _accentColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _insightMessage,
                      style: const TextStyle(
                        color: Color(0xFF37474F),
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildLoadingCard() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F9FA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0F2F1), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF26A69A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PERSONALIZED INSIGHT',
                  style: TextStyle(
                    color: Color(0xFF26A69A),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Generating your personalized insight...',
                  style: TextStyle(color: Color(0xFF78909C), fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
