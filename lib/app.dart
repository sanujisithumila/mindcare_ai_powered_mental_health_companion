import 'package:flutter/material.dart';
import 'screens/splash_onboarding/splash_screen.dart';
import 'screens/splash_onboarding/onboarding_screen.dart';
import 'routes/routes.dart';
import 'screens/home_screen.dart';
import 'screens/chatbot_screen.dart';
import 'screens/booking_screen.dart';
import 'screens/resources_screen.dart';
import 'screens/profile_screen.dart';
import 'components/custom_navbar.dart';

class MindCareApp extends StatelessWidget {
  const MindCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MindCare',
      debugShowCheckedModeBanner: false,
      // theme: ThemeData(
      //   primarySwatch: Colors.teal,
      //   scaffoldBackgroundColor: Colors.white,
      //   fontFamily: 'Poppins',
      // ),
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.getRoutes(),
    );
  }
}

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: CustomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
      ),
    );
  }
}
