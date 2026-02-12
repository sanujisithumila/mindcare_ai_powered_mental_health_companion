import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../components/header_section.dart';
import '../components/mood_selector.dart';
import '../components/action_cards.dart';
import '../components/questionnaire_dialog.dart';
import '../components/tracking_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  UserModel? _user;
  bool _isLoadingUser = true;
  String _displayedMotivation = '';
  int _motivationIndex = 0;
  bool _showQuestionnaire = false;

  final List<String> _emojis = ['😢', '😞', '😐', '🙂', '😄'];
  final List<String> _labels = [
    'Very Low',
    'Low',
    'Neutral',
    'Good',
    'Excellent',
  ];

  @override
  void initState() {
    super.initState();
    _loadUser();
    _startTypewriterEffect();
  }

  void _startTypewriterEffect() {
    String motivation = _getMotivation();
    if (_motivationIndex < motivation.length) {
      Future.delayed(const Duration(milliseconds: 30), () {
        if (mounted) {
          setState(() {
            _displayedMotivation = motivation.substring(
              0,
              _motivationIndex + 1,
            );
            _motivationIndex++;
          });
          _startTypewriterEffect();
        }
      });
    }
  }

  String _getMotivation() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Start your day with a calm mind.';
    if (hour >= 12 && hour < 15)
      return 'Keep going. You are doing better than you think.';
    if (hour >= 15 && hour < 18)
      return 'Every sunset is an opportunity to reset.';
    return 'Slow down, breathe, and give yourself rest.';
  }

  Future<void> _loadUser() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) return;

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (doc.exists) {
        setState(() {
          _user = UserModel.fromMap(doc.data()!);
        });
      }
    } catch (e) {
      debugPrint("Error loading user: $e");
    } finally {
      setState(() => _isLoadingUser = false);
    }
  }

  void _showRatingGuide() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          "Mood Rating Guide",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(5, (index) {
            return ListTile(
              leading: Text(
                _emojis[index],
                style: const TextStyle(fontSize: 24),
              ),
              title: Text(
                _labels[index],
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text("Level ${index + 1}"),
            );
          }),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Close",
              style: TextStyle(color: Color(0xFF009688)),
            ),
          ),
        ],
      ),
    );
  }

  void _startQuestionnaire() {
    setState(() => _showQuestionnaire = true);
  }

  void _completeQuestionnaire() {
    setState(() => _showQuestionnaire = false);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          "Check-In Complete!",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          "Thank you for completing today's check-in. Your responses have been recorded.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Done",
              style: TextStyle(color: Color(0xFF009688)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingUser) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF009688)),
        ),
      );
    }

    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFFF8FAFF),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  HeaderSection(
                    user: _user,
                    displayedMotivation: _displayedMotivation,
                    onRatingGuidePressed: _showRatingGuide,
                  ),
                  const SizedBox(height: 20),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: MoodSelector(),
                  ),
                  const SizedBox(height: 25),
                  ActionCards(onStartQuestionnaire: _startQuestionnaire),
                  const SizedBox(height: 40),
                  const TrackingCard(),
                ],
              ),
            ),
          ),
        ),
        if (_showQuestionnaire)
          QuestionnaireDialog(onComplete: _completeQuestionnaire),
      ],
    );
  }
}
