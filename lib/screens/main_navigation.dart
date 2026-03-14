import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:mindcare_ai_powered_mental_health_companion/components/shared/custom_navbar.dart';
import 'package:mindcare_ai_powered_mental_health_companion/components/shared/activity_detector.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/home_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/chatbot/chatbot_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/booking/booking_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/resources/resources_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/profile/profile_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/auth/suspended_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/audio_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/notification_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/providers/nav_controller.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  int _chatbotRebuildCount = 0; // increments each time user taps chatbot tab
  StreamSubscription<DocumentSnapshot>? _suspensionSub;

  @override
  void initState() {
    super.initState();
    AudioService().stop();
    _startSuspensionListener();
    NotificationService().startInAppNotificationLoop();
    // Sync with NavController
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NavController>().addListener(_onNavControllerChanged);
    });
  }

  void _onNavControllerChanged() {
    final idx = context.read<NavController>().currentIndex;
    if (idx != _currentIndex) {
      setState(() {
        if (idx == 1 && _currentIndex != 1) _chatbotRebuildCount++;
        _currentIndex = idx;
      });
    }
  }

  void _startSuspensionListener() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    _suspensionSub = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots()
        .listen((snap) {
          if (snap.data()?['status'] == 'suspended') {
            FirebaseAuth.instance.signOut();
            if (mounted) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const SuspendedScreen()),
                (route) => false,
              );
            }
          }
        });
  }

  @override
  void dispose() {
    _suspensionSub?.cancel();
    NotificationService().stopInAppNotificationLoop();
    // Remove NavController listener safely
    try {
      context.read<NavController>().removeListener(_onNavControllerChanged);
    } catch (_) {}
    super.dispose();
  }

  final List<Widget> _staticPages = const [
    HomeScreen(),
    BookingScreen(),
    ResourcesScreen(),
    ProfileScreen(),
  ];

  List<Widget> get _pages => [
    _staticPages[0],
    ChatbotScreen(key: ValueKey(_chatbotRebuildCount)),
    _staticPages[1],
    _staticPages[2],
    _staticPages[3],
  ];

  void _onTabTapped(int index) {
    // Fresh chatbot instance each time the tab is tapped (replays the intro)
    if (index == 1 && _currentIndex != 1) {
      _chatbotRebuildCount++;
    }
    context.read<NavController>().goTo(index);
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
