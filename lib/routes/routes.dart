import 'package:flutter/material.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/splash_onboarding/onboarding_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/auth/login_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/auth/signup_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/auth/forgot_pswd_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/auth/suspended_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/main_navigation.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/auth/auth_state_handler.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/splash_onboarding/splash_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/terms_and_conditions_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/privacy_policy_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/settings/language_settings_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/settings/privacy_settings_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/settings/change_password_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/settings/support_help_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/settings/feedback_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/journal/write_journal_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/journal/journal_list_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/chatbot/chatbot_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/chatbot/chat_history_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/notification_center_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/preferences/wellness_preference_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/personalize_tracking_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String authCheck = '/auth_check';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot_password';
  static const String resetPassword = '/reset_password';
  static const String termsConditions = '/terms_conditions';
  static const String privacyPolicy = '/privacy_policy';
  static const String main = '/main';
  static const String suspended = '/suspended';
  static const String languageSettings = '/language_settings';
  static const String writeJournal = '/write_journal';
  static const String journalList = '/journal_list';
  static const String chatbot = '/chatbot';
  static const String chatHistory = '/chat_history';
  static const String notificationCenter = '/notification_center';
  static const String wellnessPreferences = '/wellness_preferences';
  static const String privacySettings = '/privacy_settings';
  static const String changePassword = '/change_password';
  static const String supportHelp = '/support_help';
  static const String feedback = '/feedback';
  static const String personalizeTracking = '/personalize_tracking';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      splash: (context) => const SplashScreen(),
      authCheck: (context) => const AuthStateHandler(),
      onboarding: (context) => const OnboardingScreen(),
      login: (context) => const LoginScreen(),
      signup: (context) => const SignupScreen(),
      forgotPassword: (context) => const ForgotPasswordScreen(),
      termsConditions: (context) => const TermsAndConditionsScreen(),
      privacyPolicy: (context) => const PrivacyPolicyScreen(),
      main: (context) => const MainNavigation(),
      suspended: (context) => const SuspendedScreen(),
      languageSettings: (context) => const LanguageSettingsScreen(),
      writeJournal: (context) => const WriteJournalScreen(),
      journalList: (context) => const JournalListScreen(),
      chatbot: (context) => const ChatbotScreen(),
      chatHistory: (context) => const ChatHistoryScreen(),
      notificationCenter: (context) => const NotificationCenterScreen(),
      wellnessPreferences: (context) => const WellnessPreferenceScreen(),
      privacySettings: (context) => const PrivacySettingsScreen(),
      changePassword: (context) => const ChangePasswordScreen(),
      supportHelp: (context) => const SupportHelpScreen(),
      feedback: (context) => const FeedbackScreen(),
      personalizeTracking: (context) => const PersonalizeTrackingScreen(),
    };
  }

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    if (settings.name?.startsWith('/reset_password') ?? false) {
      final uri = Uri.parse(settings.name!);
      final resetCode =
          uri.queryParameters['oobCode'] ?? uri.queryParameters['code'] ?? '';

      if (resetCode.isNotEmpty) {
        return MaterialPageRoute(
          builder: (context) => ForgotPasswordScreen(),
          settings: settings,
        );
      }
    }

    if (settings.name != null) {
      final uri = Uri.parse(settings.name!);

      if (uri.queryParameters.containsKey('mode') &&
          uri.queryParameters.containsKey('oobCode')) {
        final mode = uri.queryParameters['mode'];
        final oobCode = uri.queryParameters['oobCode'];

        if (mode == 'resetPassword' && oobCode != null) {
          return MaterialPageRoute(
            builder: (context) => ForgotPasswordScreen(),
            settings: settings,
          );
        }
      }
    }

    return null;
  }
}
