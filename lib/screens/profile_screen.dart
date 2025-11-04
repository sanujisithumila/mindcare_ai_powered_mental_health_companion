import 'package:flutter/material.dart';
import '../components/profile_info_card.dart';
import '../components/profile_mood_history_card.dart';
import '../components/profile_session_card.dart';
import '../components/profile_settings_card.dart';
import '../components/profile_acheivements_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  final Color primaryBlue = const Color(0xFF0E365E);
  final Color accentGreen = const Color(0xFF00BFA5);
  final Color calmPurple = const Color(0xFF9C27B0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 30),
            //Centered Page Title
            Center(
              child: Text(
                "My Profile",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: calmPurple,
                ),
              ),
            ),
            const SizedBox(height: 25),

            //Profile Avatar Section
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: calmPurple.withOpacity(0.1),
                    child: Text(
                      "SJ",
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: calmPurple,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 4,
                    child: Container(
                      height: 30,
                      width: 30,
                      decoration: BoxDecoration(
                        color: accentGreen,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),
            ProfileInfoCard(calmPurple: calmPurple, accentGreen: accentGreen),
            const SizedBox(height: 25),
            MoodHistoryCard(calmPurple: calmPurple, accentGreen: accentGreen),
            const SizedBox(height: 25),
            SessionsCard(
              calmPurple: calmPurple,
              accentGreen: accentGreen,
              primaryBlue: primaryBlue,
            ),
            const SizedBox(height: 25),
            SettingsCard(calmPurple: calmPurple, accentGreen: accentGreen),
            const SizedBox(height: 25),
            AchievementsCard(calmPurple: calmPurple, accentGreen: accentGreen),
          ],
        ),
      ),
    );
  }
}
