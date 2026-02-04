import 'package:flutter/material.dart';
import 'screens/reset_pwswd_screen.dart';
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
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.getRoutes(),
      // Add this navigator observer for deep links
      navigatorObservers: [FirebaseDeepLinkObserver()],
      // Optional: Handle initial route when app opens from deep link
      // onGenerateRoute: (settings) {
      //   // You can handle custom deep link routes here if needed
      //   return null; // Fallback to regular routes
      // },
    );
  }
}

// 🔗 Deep Link Observer for Firebase Password Reset
class FirebaseDeepLinkObserver extends NavigatorObserver {
  // This method checks if a route change is due to a Firebase reset link
  void _handlePotentialDeepLink(Route? route) {
    if (route?.settings.name != null) {
      final routeName = route!.settings.name!;

      // Check if the route contains Firebase reset parameters
      if (routeName.contains('resetPassword') ||
          (routeName.contains('mode=resetPassword') &&
              routeName.contains('oobCode'))) {
        // Parse the reset code from the URL
        final uri = Uri.parse(routeName);
        final resetCode = uri.queryParameters['oobCode'];

        if (resetCode != null) {
          // Store the reset code to use later
          // You could use a provider or global key to access navigator
          _navigateToResetPassword(resetCode, route.navigator!.context);
        }
      }
    }
  }

  void _navigateToResetPassword(String resetCode, BuildContext context) {
    // Navigate to the reset password screen with the code
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => ResetPasswordScreen(resetCode: resetCode),
        ),
      );
    });
  }

  @override
  void didPush(Route route, Route? previousRoute) {
    _handlePotentialDeepLink(route);
    super.didPush(route, previousRoute);
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    if (newRoute != null) {
      _handlePotentialDeepLink(newRoute);
    }
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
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
