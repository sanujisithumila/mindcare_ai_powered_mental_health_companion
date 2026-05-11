import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/routes/routes.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/language_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/session_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/providers/user_provider.dart';

class MindCareApp extends StatefulWidget {
  const MindCareApp({super.key});

  @override
  State<MindCareApp> createState() => _MindCareAppState();
}

class _MindCareAppState extends State<MindCareApp> with WidgetsBindingObserver {
  final SessionService _sessionService = SessionService();
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _sessionService.setOnSessionExpiredCallback((message) {
      _scaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.logout, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(message, style: const TextStyle(fontSize: 15)),
              ),
            ],
          ),
          backgroundColor: const Color(0xFFF2C94C),
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );

      Future.delayed(const Duration(milliseconds: 500), () {
        _navigatorKey.currentState?.pushNamedAndRemoveUntil(
          '/login',
          (route) => false,
        );
      });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sessionService.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.resumed) {
      _validateSessionOnResume();
    } else if (state == AppLifecycleState.paused) {
      _sessionService.recordActivity();
    }
  }

  Future<void> _validateSessionOnResume() async {
    try {
      final userProvider = context.read<UserProvider>();
      if (userProvider.isAuthenticated) {
        await userProvider.initializeUser();
      }
    } catch (e) {
      debugPrint('Session validation on resume failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, languageService, child) {
        return MaterialApp(
          title: 'MindCare',
          debugShowCheckedModeBanner: false,
          navigatorKey: _navigatorKey,
          scaffoldMessengerKey: _scaffoldMessengerKey,

          initialRoute: AppRoutes.splash,
          routes: AppRoutes.getRoutes(),
          onGenerateRoute: AppRoutes.onGenerateRoute,

          locale: languageService.currentLocale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en'), Locale('si'), Locale('ta')],

          theme: ThemeData(
            primaryColor: const Color(0xFF0E365E),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0E365E),
              secondary: const Color(0xFF00BFA5),
            ),
            snackBarTheme: const SnackBarThemeData(
              backgroundColor: Color(0xFFF2C94C),
              contentTextStyle: TextStyle(color: Colors.white),
            ),
            useMaterial3: true,
          ),
        );
      },
    );
  }
}
