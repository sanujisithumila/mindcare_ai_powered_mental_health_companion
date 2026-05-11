import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<User?> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    UserCredential userCred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    User user = userCred.user!;

    String cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    if (!cleanPhone.startsWith('0') && cleanPhone.length == 9) {
      cleanPhone = '0$cleanPhone';
    }

    await _firestore.collection('users').doc(user.uid).set({
      'fullName': fullName, // §1: field name admin dashboard reads
      'email': email,
      'phone': cleanPhone,
      'role': 'user', // §1: identifies account type for admin
      'status': 'active', // §1: default active on signup
      'fcmToken': '', // §1: populated after FCM registration
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'profileSummary': {
        'currentMood': 'moderate',
        'avgMood': 3.0,
        'stressLevel': 'moderate',
        'anxietyLevel': 'moderate',
        'lonelinessLevel': 'moderate',
        'emotionalState': 'neutral',
        'riskLevel': 'moderate',
        'conversationSummary':
            'New user profile. No prior mental health data yet.',
        'summaryVersion': 1,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      'profileSummaryMeta': {
        'lastGeneratedAt': FieldValue.serverTimestamp(),
        'journalLatestAt': null,
        'moodLatestAt': null,
        'questionnaireLatestAt': null,
      },
    });

    return user;
  }

  Future<User?> login({required String email, required String password}) async {
    UserCredential userCred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = userCred.user!;

    // §2a: Check suspension before allowing entry
    final snap = await _firestore.collection('users').doc(user.uid).get();
    if (snap.exists && snap.data()?['status'] == 'suspended') {
      await _auth.signOut();
      throw FirebaseAuthException(
        code: 'account-suspended',
        message: 'Your account has been suspended. Please contact support.',
      );
    }

    return user;
  }

  Future<User?> signInWithGoogle() async {
    final googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) return null;

    final googleAuth = await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    User user;

    // If already signed in, link Google as an additional provider instead of
    // replacing the existing account (preserves email/password + Google).
    if (_auth.currentUser != null) {
      try {
        final linked = await _auth.currentUser!.linkWithCredential(credential);
        user = linked.user!;
      } on FirebaseAuthException catch (e) {
        // Already linked with this provider — just sign in normally
        if (e.code == 'credential-already-in-use' ||
            e.code == 'provider-already-linked') {
          final userCred = await _auth.signInWithCredential(credential);
          user = userCred.user!;
        } else {
          rethrow;
        }
      }
    } else {
      try {
        final userCred = await _auth.signInWithCredential(credential);
        user = userCred.user!;
      } on FirebaseAuthException catch (e) {
        if (e.code == 'account-exists-with-different-credential') {
          // An account with this email already exists under a different provider.
          // Sign in with the existing account to get a User, then link Google.
          final email = e.email;
          if (email == null) rethrow;
          // ignore: deprecated_member_use
          final methods = await _auth.fetchSignInMethodsForEmail(email);
          if (methods.contains('password')) {
            // Cannot auto-link without the password — surface a clear error
            throw FirebaseAuthException(
              code: 'link-required',
              message:
                  'An account with this email already exists. '
                  'Please sign in with your email and password first, '
                  'then link Google from your profile.',
            );
          }
          rethrow;
        }
        rethrow;
      }
    }

    final doc = await _firestore.collection('users').doc(user.uid).get();

    // §2a: Check suspension for existing users (Google)
    if (doc.exists && doc.data()?['status'] == 'suspended') {
      await _auth.signOut();
      await GoogleSignIn().signOut();
      throw FirebaseAuthException(
        code: 'account-suspended',
        message: 'Your account has been suspended. Please contact support.',
      );
    }

    if (!doc.exists) {
      await _firestore.collection('users').doc(user.uid).set({
        'fullName': user.displayName ?? '',
        'email': user.email ?? '',
        'role': 'user',
        'status': 'active',
        'fcmToken': '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    return user;
  }

  Future<User?> signInWithFacebook() async {
    final LoginResult result = await FacebookAuth.instance.login();

    if (result.status != LoginStatus.success) {
      throw Exception('Facebook login cancelled');
    }

    final OAuthCredential credential = FacebookAuthProvider.credential(
      result.accessToken!.tokenString,
    );

    User user;

    // If already signed in, link Facebook as an additional provider instead of
    // replacing the existing account.
    if (_auth.currentUser != null) {
      try {
        final linked = await _auth.currentUser!.linkWithCredential(credential);
        user = linked.user!;
      } on FirebaseAuthException catch (e) {
        if (e.code == 'credential-already-in-use' ||
            e.code == 'provider-already-linked') {
          final userCred = await _auth.signInWithCredential(credential);
          user = userCred.user!;
        } else {
          rethrow;
        }
      }
    } else {
      try {
        final userCred = await _auth.signInWithCredential(credential);
        user = userCred.user!;
      } on FirebaseAuthException catch (e) {
        if (e.code == 'account-exists-with-different-credential') {
          final email = e.email;
          if (email == null) rethrow;
          // ignore: deprecated_member_use
          final methods = await _auth.fetchSignInMethodsForEmail(email);
          if (methods.contains('password')) {
            throw FirebaseAuthException(
              code: 'link-required',
              message:
                  'An account with this email already exists. '
                  'Please sign in with your email and password first, '
                  'then link Facebook from your profile.',
            );
          }
          rethrow;
        }
        rethrow;
      }
    }

    final doc = await _firestore.collection('users').doc(user.uid).get();

    // §2a: Check suspension for existing users (Facebook)
    if (doc.exists && doc.data()?['status'] == 'suspended') {
      await _auth.signOut();
      await FacebookAuth.instance.logOut();
      throw FirebaseAuthException(
        code: 'account-suspended',
        message: 'Your account has been suspended. Please contact support.',
      );
    }

    if (!doc.exists) {
      await _firestore.collection('users').doc(user.uid).set({
        'fullName': user.displayName ?? '',
        'email': user.email ?? '',
        'role': 'user',
        'status': 'active',
        'fcmToken': '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    return user;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<String> verifyPasswordResetCode(String code) async {
    return await _auth.verifyPasswordResetCode(code);
  }

  Future<void> confirmPasswordReset({
    required String code,
    required String newPassword,
  }) async {
    await _auth.confirmPasswordReset(code: code, newPassword: newPassword);
  }

  bool isEmailVerified() {
    return _auth.currentUser?.emailVerified ?? false;
  }

  Future<void> sendEmailVerification() async {
    User? user = _auth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  Future<void> reloadUser() async {
    await _auth.currentUser?.reload();
  }

  Future<void> signOut() async {
    try {
      // §5c: Clear FCM token before signing out so stale devices don't receive notifications
      try {
        final uid = _auth.currentUser?.uid;
        if (uid != null) {
          await _firestore.collection('users').doc(uid).update({
            'fcmToken': '',
            'updatedAt': FieldValue.serverTimestamp(),
          });
          // Also remove from fcm_tokens collection so the backend scheduler
          // does not keep sending push notifications to this device after logout.
          await _firestore.collection('fcm_tokens').doc(uid).delete();
        }
      } catch (_) {}

      await _auth.signOut();
      try {
        await GoogleSignIn().signOut();
      } catch (_) {}
      try {
        await FacebookAuth.instance.logOut();
      } catch (_) {}
    } catch (e) {
      rethrow;
    }
  }

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  bool get isLoggedIn => _auth.currentUser != null;

  Future<bool> validateSession() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    try {
      await user.reload();
      final token = await user.getIdToken(true);
      return token != null;
    } catch (e) {
      return false;
    }
  }

  Future<String?> refreshToken() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;
      return await user.getIdToken(true);
    } catch (e) {
      return null;
    }
  }

  DateTime? getSessionCreationTime() {
    final user = _auth.currentUser;
    if (user == null) return null;

    return user.metadata.creationTime;
  }

  DateTime? getLastSignInTime() {
    final user = _auth.currentUser;
    if (user == null) return null;

    return user.metadata.lastSignInTime;
  }
}
