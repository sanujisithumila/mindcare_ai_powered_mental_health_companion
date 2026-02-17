import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/session_service.dart';

class UserProvider with ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final SessionService _sessionService = SessionService();

  UserProvider() {
    _auth.authStateChanges().listen((User? firebaseUser) async {
      if (firebaseUser != null) {
        final sessionValid = await _sessionService.validateSession();
        if (sessionValid) {
          await fetchUser(firebaseUser.uid);
          if (!_sessionService.isSessionActive) {
            await _sessionService.initializeSession();
          }
        } else {
          await _sessionService.endSession();
          clearUser();
        }
      } else {
        await _sessionService.endSession();
        clearUser();
      }
    });
  }

  Future<void> initializeUser() async {
    final currentUser = _auth.currentUser;

    if (currentUser == null) {
      _error = 'No user logged in';
      _isLoading = false;
      notifyListeners();
      return;
    }

    final sessionValid = await _sessionService.validateSession();
    if (!sessionValid) {
      _error = 'Session expired. Please log in again.';
      await _sessionService.endSession();
      clearUser();
      _isLoading = false;
      notifyListeners();
      return;
    }

    await fetchUser(currentUser.uid);
  }

  Future<void> fetchUser(String uid) async {
    if (uid.isEmpty) {
      _error = 'Invalid user ID';
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      debugPrint("Fetching user with UID: $uid");

      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(uid)
          .get();

      if (doc.exists && doc.data() != null) {
        _user = UserModel.fromMap(doc.data() as Map<String, dynamic>);
        _error = null;
        debugPrint("User loaded successfully: ${_user?.fullName}");

        _sessionService.recordActivity();
      } else {
        _error = 'User data not found in Firestore';
        debugPrint("User document does not exist for UID: $uid");
      }
    } catch (e) {
      _error = e.toString();
      debugPrint("Error fetching user: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateUserName(String newName) async {
    final currentUser = _auth.currentUser;

    if (currentUser == null) {
      _error = 'No user logged in';
      notifyListeners();
      return false;
    }

    if (newName.trim().isEmpty) {
      _error = 'Name cannot be empty';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      debugPrint("Updating name for UID: ${currentUser.uid}");

      await _firestore.collection('users').doc(currentUser.uid).update({
        'fullName': newName.trim(),
      });

      if (_user != null) {
        _user = UserModel(
          uid: _user!.uid,
          fullName: newName.trim(),
          email: _user!.email,
          createdAt: _user!.createdAt,
        );
      }

      _error = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      debugPrint("Update name failed: $e");
      return false;
    }
  }

  Future<bool> updateUserEmail(String newEmail) async {
    final currentUser = _auth.currentUser;

    if (currentUser == null) {
      _error = 'No user logged in';
      notifyListeners();
      return false;
    }

    if (newEmail.trim().isEmpty) {
      _error = 'Email cannot be empty';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      debugPrint("Updating email for UID: ${currentUser.uid}");

      await _firestore.collection('users').doc(currentUser.uid).update({
        'email': newEmail.trim(),
      });

      await currentUser.verifyBeforeUpdateEmail(newEmail.trim());

      if (_user != null) {
        _user = UserModel(
          uid: _user!.uid,
          fullName: _user!.fullName,
          email: newEmail.trim(),
          createdAt: _user!.createdAt,
        );
      }

      _error = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      debugPrint("Update email failed: $e");
      return false;
    }
  }

  void clearUser() {
    _user = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
    debugPrint("User data cleared");
  }

  Future<void> refreshUser() async {
    final currentUser = _auth.currentUser;
    if (currentUser != null) {
      await fetchUser(currentUser.uid);
    }
  }

  void recordActivity() {
    _sessionService.recordActivity();
  }

  Duration? getSessionTimeRemaining() {
    return _sessionService.getSessionTimeRemaining();
  }

  Duration? getIdleTime() {
    return _sessionService.getIdleTime();
  }

  bool get isSessionActive => _sessionService.isSessionActive;
}
