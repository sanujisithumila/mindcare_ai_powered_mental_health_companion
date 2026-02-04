import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../Components/question_card.dart';
import '../models/user_model.dart';
import '../Screens/personalize_tracking_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Map<String, dynamic> responses = {};

  UserModel? _user;
  bool _isLoadingUser = true;
  String _displayedMotivation = '';
  int _motivationIndex = 0;
  double _moodRating = 3.0; // Default mood rating

  @override
  void initState() {
    super.initState();
    _loadUser();
    _startTypewriterEffect();
  }

  void _startTypewriterEffect() {
    Future.delayed(const Duration(milliseconds: 50), () {
      if (_motivationIndex < _getMotivation().length) {
        setState(() {
          _displayedMotivation = _getMotivation().substring(
            0,
            _motivationIndex + 1,
          );
          _motivationIndex++;
        });
        _startTypewriterEffect();
      }
    });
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
          _isLoadingUser = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading user: $e');
      setState(() => _isLoadingUser = false);
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 12) {
      return 'Good Morning';
    } else if (hour >= 12 && hour < 17) {
      return 'Good Afternoon';
    } else if (hour >= 17 && hour < 21) {
      return 'Good Evening';
    } else {
      return 'Hello';
    }
  }

  String _getMotivation() {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 12) {
      return 'Start your day with a calm mind and positive thoughts.';
    } else if (hour >= 12 && hour < 17) {
      return 'Keep going. You are doing better than you think.';
    } else if (hour >= 17 && hour < 21) {
      return 'Every sunset is an opportunity to reset yourself.';
    } else {
      return 'Slow down, breathe, and give yourself the rest you deserve.';
    }
  }

  void _showNotifications(BuildContext context) {
    // Placeholder for notifications functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("No new notifications"),
        backgroundColor: Color(0xFF00BFA5),
      ),
    );
  }

  void _showRatingInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.info, color: Color(0xFF0E365E)),
            SizedBox(width: 10),
            Text('Rating Guide'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'How to answer the questions:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _buildRatingInfoItem('1', 'Very Low/Not at all'),
            _buildRatingInfoItem('2', 'Low/Rarely'),
            _buildRatingInfoItem('3', 'Moderate/Sometimes'),
            _buildRatingInfoItem('4', 'High/Often'),
            _buildRatingInfoItem('5', 'Very High/Always'),
            const SizedBox(height: 15),
            const Text(
              'Instructions:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            const Text(
              '1. Please answer all questions in order\n'
              '2. Be honest with your responses\n'
              '3. This helps us provide better support',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF00BFA5),
            ),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingInfoItem(String rating, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFF0E365E),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Center(
              child: Text(
                rating,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(description, style: const TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmojiMoodSelector() {
    final emojis = ['😢', '😞', '😐', '🙂', '😄'];
    final labels = ['Very Low', 'Low', 'Neutral', 'Good', 'Excellent'];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0E365E).withOpacity(0.08),
            blurRadius: 15,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "How would you rate your overall mood today?",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0E365E),
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            "Tap an emoji to set your mood",
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 15),

          // Emoji Selection Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(5, (index) {
              final rating = index + 1;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _moodRating = rating.toDouble();
                    responses['mood'] = _moodRating;
                  });
                },
                child: Column(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: _moodRating == rating
                            ? const Color(0xFF00BFA5).withOpacity(0.15)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _moodRating == rating
                              ? const Color(0xFF00BFA5)
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          emojis[index],
                          style: const TextStyle(fontSize: 28),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      labels[index],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: _moodRating == rating
                            ? const Color(0xFF00BFA5)
                            : Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _moodRating == rating
                            ? const Color(0xFF00BFA5)
                            : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),

          const SizedBox(height: 20),

          // Slider for fine-tuning
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('Low', style: TextStyle(color: Colors.grey)),
                  Text('Medium', style: TextStyle(color: Colors.grey)),
                  Text('High', style: TextStyle(color: Colors.grey)),
                ],
              ),
              Slider(
                value: _moodRating,
                min: 1,
                max: 5,
                divisions: 4,
                activeColor: const Color(0xFF00BFA5),
                inactiveColor: const Color(0xFF0E365E).withOpacity(0.2),
                onChanged: (value) {
                  setState(() {
                    _moodRating = value;
                    responses['mood'] = value;
                  });
                },
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('1', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('2', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('3', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('4', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('5', style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalizationCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0E365E), Color(0xFF1A4A7A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0E365E).withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Personalize Your Tracking',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PersonalizeTrackingScreen(),
                    ),
                  );
                },
                child: const Text(
                  'Customize',
                  style: TextStyle(
                    color: Color(0xFF00BFA5),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Customize your daily tracking to better understand your wellness patterns and get personalized insights.',
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PersonalizeTrackingScreen(),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00BFA5),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.visibility, color: Colors.white, size: 16),
                      SizedBox(width: 6),
                      Text(
                        'View Suggestions',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.trending_up, color: Colors.white, size: 16),
                    SizedBox(width: 6),
                    Text(
                      'Track Progress',
                      style: TextStyle(color: Colors.white, fontSize: 14),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header Section with Dark Blue to Teal Gradient
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF0E365E), // Dark Blue
                      Color(0xFF00BFA5), // Teal
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    stops: [0.3, 0.9],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0E365E).withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: _isLoadingUser
                    ? const SizedBox(
                        height: 60,
                        child: Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _getGreeting(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      _user?.fullName ?? '',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black26,
                                            blurRadius: 4,
                                            offset: Offset(1, 1),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () => _showNotifications(context),
                                icon: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.all(8),
                                  child: const Icon(
                                    Icons.notifications_outlined,
                                    color: Colors.white,
                                    size: 26,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withOpacity(0.18),
                                  Colors.white.withOpacity(0.08),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.25),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00BFA5),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  padding: const EdgeInsets.all(8),
                                  child: const Icon(
                                    Icons.lightbulb_outline_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Daily Inspiration',
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.9),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _displayedMotivation,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                          height: 1.4,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Icon(
                                Icons.access_time_filled,
                                color: Colors.white.withOpacity(0.8),
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _getTimeBasedPeriod(),
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: () => _showRatingInfo(context),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.help_outline,
                                      color: Colors.white.withOpacity(0.8),
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Rating Guide',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.8),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),

              const SizedBox(height: 20),

              // Emoji Mood Selector (Replaces first question)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildEmojiMoodSelector(),
              ),

              const SizedBox(height: 20),

              // Personalization Card
              _buildPersonalizationCard(),

              const SizedBox(height: 15),

              // Modern Question Cards
              QuestionCard(
                question: "How stressed are you feeling right now?",
                minValue: 1,
                maxValue: 5,
                cardColor: const Color(0xFFFFF8E1),
                borderColor: const Color(0xFFFFC107).withOpacity(0.3),
                showRatingInfo: () => _showRatingInfo(context),
                onChanged: (val) =>
                    setState(() => responses['stress'] = val.toDouble()),
              ),
              QuestionCard(
                question: "How much energy do you have today?",
                minValue: 1,
                maxValue: 5,
                cardColor: const Color(0xFFE8F5E9),
                borderColor: const Color(0xFF4CAF50).withOpacity(0.3),
                showRatingInfo: () => _showRatingInfo(context),
                onChanged: (val) =>
                    setState(() => responses['energy'] = val.toDouble()),
              ),
              QuestionCard(
                question: "How many hours did you sleep last night?",
                isNumeric: true,
                cardColor: const Color(0xFFE3F2FD),
                borderColor: const Color(0xFF2196F3).withOpacity(0.3),
                showRatingInfo: () => _showRatingInfo(context),
                onChanged: (val) =>
                    setState(() => responses['sleep'] = val.toInt()),
              ),

              const SizedBox(height: 10),

              QuestionCard(
                question: "How often did you feel nervous or stressed?",
                minValue: 1,
                maxValue: 5,
                cardColor: const Color(0xFFF3E5F5),
                borderColor: const Color(0xFF9C27B0).withOpacity(0.3),
                showRatingInfo: () => _showRatingInfo(context),
                onChanged: (val) =>
                    setState(() => responses['q1'] = val.toDouble()),
              ),
              QuestionCard(
                question:
                    "How often did you feel that things were out of control?",
                minValue: 1,
                maxValue: 5,
                cardColor: const Color(0xFFFFEBEE),
                borderColor: const Color(0xFFF44336).withOpacity(0.3),
                showRatingInfo: () => _showRatingInfo(context),
                onChanged: (val) =>
                    setState(() => responses['q2'] = val.toDouble()),
              ),
              QuestionCard(
                question:
                    "How often did you feel difficulties were piling up so high that you could not overcome them?",
                minValue: 1,
                maxValue: 5,
                cardColor: const Color(0xFFFCE4EC),
                borderColor: const Color(0xFFE91E63).withOpacity(0.3),
                showRatingInfo: () => _showRatingInfo(context),
                onChanged: (val) =>
                    setState(() => responses['q3'] = val.toDouble()),
              ),
              QuestionCard(
                question:
                    "How often did you feel upset because of something unexpected?",
                minValue: 1,
                maxValue: 5,
                cardColor: const Color(0xFFE8EAF6),
                borderColor: const Color(0xFF3F51B5).withOpacity(0.3),
                showRatingInfo: () => _showRatingInfo(context),
                onChanged: (val) =>
                    setState(() => responses['q4'] = val.toDouble()),
              ),

              const SizedBox(height: 25),

              // Submit Button
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0E365E), Color(0xFF00BFA5)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00BFA5).withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 16,
                    ),
                    minimumSize: const Size(double.infinity, 56),
                  ),
                  onPressed: () {
                    debugPrint(responses.toString());
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text(
                          "Responses submitted successfully!",
                        ),
                        backgroundColor: const Color(0xFF00BFA5),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    "Submit Your Wellness Check",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  String _getTimeBasedPeriod() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return '🌅 Morning Reflection';
    if (hour >= 12 && hour < 17) return '☀️ Afternoon Check-in';
    if (hour >= 17 && hour < 21) return '🌇 Evening Reflection';
    return '🌙 Night Reflection';
  }
}
