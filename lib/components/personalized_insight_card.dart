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
      print('Error loading user data: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _generateInsight(String userId) async {
    try {
      final moodLogs = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('daily_logs')
          .orderBy('timestamp', descending: true)
          .limit(7)
          .get();

      if (moodLogs.docs.isEmpty) {
        _setInsight(
          message: "Start tracking your mood to get personalized insights!",
          icon: Icons.tips_and_updates_outlined,
        );
        return;
      }

      final moodValues = moodLogs.docs.map((doc) {
        final data = doc.data();
        return data['mood'] as int? ?? 3;
      }).toList();

      final avgMood = moodValues.reduce((a, b) => a + b) / moodValues.length;
      final recentMood = moodValues.first;

      if (avgMood >= 4.0) {
        _setInsight(
          message:
              "You're doing great, $_userName! Your positive streak is inspiring",
          icon: Icons.emoji_emotions,
        );
      } else if (avgMood >= 3.0) {
        if (recentMood > avgMood) {
          _setInsight(
            message:
                "Things are looking up, $_userName! Keep the momentum going",
            icon: Icons.trending_up,
          );
        } else {
          _setInsight(
            message: "Take a moment to breathe, $_userName. Small steps matter",
            icon: Icons.spa_outlined,
          );
        }
      } else {
        if (recentMood > avgMood) {
          _setInsight(
            message: "Progress, $_userName! You're stronger than you think",
            icon: Icons.favorite_border,
          );
        } else {
          _setInsight(
            message: "It's okay to not be okay, $_userName. We're here for you",
            icon: Icons.favorite,
          );
        }
      }

      final hasStreak = moodLogs.docs.length >= 3;
      if (hasStreak && avgMood >= 3.5) {
        _setInsight(
          message:
              "Amazing, $_userName! ${moodLogs.docs.length} days tracked! 🔥",
          icon: Icons.local_fire_department,
        );
      }
    } catch (e) {
      print('Error generating insight: $e');
      _setInsight(
        message: "Keep up the great work, $_userName! You're doing amazing!",
        icon: Icons.star_outline,
      );
    }
  }

  void _setInsight({required String message, required IconData icon}) {
    if (mounted) {
      setState(() {
        _insightMessage = message;
        _insightIcon = icon;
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
        color: const Color(0xFFF5F9FA), // Light teal/gray background
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0F2F1), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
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
                  color: const Color(0xFF00897B),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_insightIcon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PERSONALIZED INSIGHT',
                      style: TextStyle(
                        color: Color(0xFF00897B),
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
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Explore more insights coming soon!'),
                  backgroundColor: Color(0xFF00897B),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00897B),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            icon: const Icon(Icons.visibility_outlined, size: 18),
            label: const Text(
              'View Insight',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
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
            color: Colors.black.withOpacity(0.05),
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
              color: const Color(0xFF00897B),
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
                    color: Color(0xFF00897B),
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
