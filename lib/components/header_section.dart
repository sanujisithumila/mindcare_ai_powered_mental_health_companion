import 'package:flutter/material.dart';
import '../../../models/user_model.dart';

class HeaderSection extends StatelessWidget {
  final UserModel? user;
  final String displayedMotivation;
  final VoidCallback onRatingGuidePressed;

  const HeaderSection({
    super.key,
    required this.user,
    required this.displayedMotivation,
    required this.onRatingGuidePressed,
  });

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Hello, Good Morning';
    if (hour >= 12 && hour < 15) return 'Hello, Good Afternoon';
    if (hour >= 15 && hour < 18) return 'Hello, Good Evening';
    return 'Hello, Good Night';
  }

  String _getReflectionLabel() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Morning Reflection';
    if (hour >= 12 && hour < 15) return 'Afternoon Reflection';
    if (hour >= 15 && hour < 18) return 'Evening Reflection';
    return 'Night Reflection';
  }

  String _getReflectionEmoji() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return '🌞';
    if (hour >= 12 && hour < 15) return '🌤️';
    if (hour >= 15 && hour < 18) return '🌇';
    return '🌙';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0E365E), Color(0xFF00BFA5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40), // Rounded bottom left corner
          bottomRight: Radius.circular(40), // Rounded bottom right corner
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${_getGreeting()}\n${user?.fullName.split(' ').first ?? 'User'}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -10),
                child: const Icon(
                  Icons.notifications_none,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Mood Improving Section
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.trending_up, color: Color(0xFF00BFA5), size: 18),
              const SizedBox(width: 6),
              RichText(
                text: const TextSpan(
                  text: "Mood: ",
                  style: TextStyle(color: Color(0xFF00BFA5), fontSize: 13),
                  children: [
                    TextSpan(
                      text: "Improving",
                      style: TextStyle(
                        color: Color(0xFF00BFA5),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Daily Inspiration
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Color(0xFF4EE2CE),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.lightbulb_outline,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Daily Inspiration',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        displayedMotivation,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Header Footer: Reflection & Rating Guide
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    _getReflectionEmoji(),
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _getReflectionLabel(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: onRatingGuidePressed,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.3)),
                  ),
                  child: const Row(
                    children: [
                      Text(
                        "Rating Guide",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 5),
                      Icon(Icons.help_outline, color: Colors.white, size: 12),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
