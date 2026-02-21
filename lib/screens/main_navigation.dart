import 'package:flutter/material.dart';
import 'package:mindcare_ai_powered_mental_health_companion/components/custom_navbar.dart';
import 'package:mindcare_ai_powered_mental_health_companion/components/activity_detector.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/home_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/chatbot_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/booking_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/resources/resources_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/profile_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomeScreen(),
    ChatbotScreen(),
    BookingScreen(),
    ResourcesScreen(),
    ProfileScreen(),
  ];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ActivityDetector(
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: _pages),

        bottomNavigationBar: CustomNavBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
        ),
      ),
    );
  }
}
