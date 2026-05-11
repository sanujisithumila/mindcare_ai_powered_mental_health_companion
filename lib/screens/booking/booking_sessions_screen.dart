import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mindcare_ai_powered_mental_health_companion/components/profile/profile_session_card.dart';
import 'package:mindcare_ai_powered_mental_health_companion/providers/nav_controller.dart';

class BookingSessionsScreen extends StatelessWidget {
  const BookingSessionsScreen({super.key});

  static const Color _navy = Color(0xFF0E365E);
  static const Color _teal = Color(0xFF00BFA5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF5),
      appBar: AppBar(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        title: const SizedBox.shrink(),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFEAF4F7), Color(0xFFF4FBF8)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: SessionsCard(
            calmPurple: _navy,
            accentGreen: _teal,
            primaryBlue: const Color(0xFF4DD0E1),
            onBookNew: () {
              Navigator.pop(context);
              context.read<NavController>().goTo(2);
            },
          ),
        ),
      ),
    );
  }
}
