import 'package:flutter/material.dart';
import '../screens/reset_pwswd_screen.dart';
import '../screens/forgot_pswd_screen.dart';
import '../screens/main_navigation.dart';
import '../screens/splash_onboarding/onboarding_screen.dart';
import '../screens/splash_onboarding/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot_password';
  static const String resetPassword = '/reset_password';
  static const String main = '/main';

  static Map<String, WidgetBuilder> getRoutes() => {
    splash: (context) => const SplashScreen(),
    onboarding: (context) => const OnboardingScreen(),
    login: (context) => const LoginScreen(),
    signup: (context) => const SignupScreen(),
    forgotPassword: (context) => const ForgotPasswordScreen(),
    resetPassword: (context) => const ResetPasswordScreen(resetCode: ''),
    main: (context) => const MainNavigation(),
  };
}
