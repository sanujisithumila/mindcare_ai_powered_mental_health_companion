import 'package:flutter/material.dart';
import '../screens/splash_onboarding/splash_screen.dart';
import '../screens/splash_onboarding/onboarding_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/home_screen.dart';
import '../screens/chatbot_screen.dart';
import '../screens/booking_screen.dart';
import '../screens/resources_screen.dart';
import '../screens/profile_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String chatbot = '/chatbot';
  static const String booking = '/booking';
  static const String resources = '/resources';
  static const String profile = '/profile';

  static Map<String, WidgetBuilder> getRoutes() => {
    splash: (context) => const SplashScreen(),
    onboarding: (context) => const OnboardingScreen(),
    login: (context) => const LoginScreen(),
    signup: (context) => const SignupScreen(),
    home: (context) => const HomeScreen(),
    chatbot: (context) => const ChatbotScreen(),
    booking: (context) => const BookingScreen(),
    resources: (context) => const ResourcesScreen(),
    profile: (context) => const ProfileScreen(),
  };
}
