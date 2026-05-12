// ignore_for_file: depend_on_referenced_packages

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/user_model.dart';
import 'package:mindcare_ai_powered_mental_health_companion/providers/nav_controller.dart';
import 'package:mindcare_ai_powered_mental_health_companion/providers/user_provider.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/profile/profile_screen.dart';
import 'package:provider/provider.dart';

class _MockUserProvider extends Mock implements UserProvider {}

class _StableMockUserProvider extends _MockUserProvider {
  _StableMockUserProvider(this._user);

  final UserModel _user;

  @override
  bool get isLoading => false;

  @override
  bool get isAuthenticated => true;

  @override
  UserModel? get user => _user;

  @override
  Future<void> initializeUser() async {}
}

void main() {
  late _MockUserProvider userProvider;
  late NavController navController;

  setUpAll(() async {
    Provider.debugCheckInvalidValueType = null;
    setupFirebaseCoreMocks();
    try {
      await Firebase.initializeApp();
    } catch (_) {
      // Already initialized in another test isolate.
    }
  });

  setUp(() {
    userProvider = _StableMockUserProvider(
      UserModel(
        uid: 'u1',
        fullName: 'Test User',
        email: 'test@example.com',
        phone: '0771234567',
        createdAt: DateTime(2026, 3, 1),
      ),
    );
    navController = NavController();
  });

  testWidgets(
    'Profile screen renders, user name and settings options are visible',
    (tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<UserProvider>.value(value: userProvider),
            Provider<NavController>.value(value: navController),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const ProfileScreen(),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('Test User'), findsWidgets);
      expect(find.text('Privacy Settings'), findsOneWidget);
    },
  );
}
