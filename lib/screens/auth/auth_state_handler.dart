import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/main_navigation.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/splash_onboarding/onboarding_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/preferences/wellness_preference_screen.dart';

class AuthStateHandler extends StatelessWidget {
  const AuthStateHandler({super.key});

  /// Checks whether the user has completed the one-time wellness preference
  /// setup (FR-14b). Returns `true` if preferences have been set (even if empty).
  Future<bool> _hasCompletedPreferences(String uid) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      if (!doc.exists) return false;
      final data = doc.data();
      return data != null && data.containsKey('wellnessPreferences');
    } catch (_) {
      return true; // On error, don't block navigation
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.active) {
          if (snapshot.hasData && snapshot.data != null) {
            final uid = snapshot.data!.uid;
            Future.microtask(() async {
              if (!context.mounted) return;
              final done = await _hasCompletedPreferences(uid);
              if (!context.mounted) return;
              Navigator.pushReplacement(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) => done
                      ? const MainNavigation()
                      : const WellnessPreferenceScreen(),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                  transitionDuration: const Duration(milliseconds: 800),
                ),
              );
            });
          } else {
            Future.microtask(() {
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        const OnboardingScreen(),
                    transitionsBuilder:
                        (context, animation, secondaryAnimation, child) {
                          return FadeTransition(
                            opacity: animation,
                            child: child,
                          );
                        },
                    transitionDuration: const Duration(milliseconds: 800),
                  ),
                );
              }
            });
          }
        }

        return Container(color: Colors.white);
      },
    );
  }
}
