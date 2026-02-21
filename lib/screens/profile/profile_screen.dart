import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../components/profile_info_card.dart';
import '../../components/profile_mood_history_card.dart';
import '../../components/profile_session_card.dart';
import '../../components/profile_settings_card.dart';
import '../../components/profile_achievements_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final Color primaryBlue = const Color(0xFF0E365E);
  final Color accentGreen = const Color(0xFF00BFA5);
  final Color lightBlue = const Color(0xFF4A90E2);
  final Color softTeal = const Color(0xFF26A69A);

  String _getUserInitials(String? fullName) {
    if (fullName == null || fullName.isEmpty) return "U";
    final names = fullName.split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    }
    return fullName[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          if (userProvider.isLoading) {
            return Center(child: CircularProgressIndicator(color: accentGreen));
          }

          if (userProvider.user == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'Unable to load profile',
                    style: TextStyle(fontSize: 18, color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    userProvider.error ?? 'Please try logging in again',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      userProvider.initializeUser();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentGreen,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            );
          }

          final user = userProvider.user!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 30),

                Center(
                  child: Text(
                    "My Profile",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: primaryBlue,
                    ),
                  ),
                ),
                const SizedBox(height: 25),

                Center(
                  child: Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              accentGreen.withOpacity(0.2),
                              lightBlue.withOpacity(0.2),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.transparent,
                          child: Text(
                            _getUserInitials(user.fullName),
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                              color: primaryBlue,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 4,
                        child: GestureDetector(
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text(
                                  'Image upload coming soon!',
                                ),
                                backgroundColor: accentGreen,
                              ),
                            );
                          },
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
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                ProfileInfoCard(
                  primaryBlue: primaryBlue,
                  accentGreen: accentGreen,
                ),
                const SizedBox(height: 25),

                MoodHistoryCard(
                  calmPurple: primaryBlue,
                  accentGreen: accentGreen,
                ),
                const SizedBox(height: 25),

                SessionsCard(
                  calmPurple: primaryBlue,
                  accentGreen: accentGreen,
                  primaryBlue: lightBlue,
                ),
                const SizedBox(height: 25),

                SettingsCard(calmPurple: primaryBlue, accentGreen: accentGreen),
                const SizedBox(height: 25),

                AchievementsCard(
                  calmPurple: primaryBlue,
                  accentGreen: accentGreen,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
