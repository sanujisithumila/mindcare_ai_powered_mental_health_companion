import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'auth_service.dart';

class SessionService {
  static final SessionService _instance = SessionService._internal();
  factory SessionService() => _instance;
  SessionService._internal();

  final AuthService _authService = AuthService();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  static const Duration sessionTimeout = Duration(minutes: 5);
  static const Duration idleTimeout = Duration(minutes: 2);
  static const Duration tokenRefreshInterval = Duration(minutes: 1);

  Timer? _sessionTimer;
  Timer? _idleTimer;
  Timer? _tokenRefreshTimer;
  DateTime? _lastActivityTime;
  DateTime? _sessionStartTime;
  bool _isInitialized = false;

  Function(String message)? _onSessionExpired;

  static const String _keySessionStart = 'session_start_time';
  static const String _keyLastActivity = 'last_activity_time';
  static const String _keySessionValid = 'session_valid';

  void setOnSessionExpiredCallback(Function(String message)? callback) {
    _onSessionExpired = callback;
  }

  Future<void> initializeSession() async {
    if (_isInitialized) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _sessionStartTime = DateTime.now();
    _lastActivityTime = DateTime.now();
    _isInitialized = true;

    await _saveSessionInfo();

    _startSessionTimer();
    _startIdleTimer();
    _startTokenRefreshTimer();

    print('✅ Session initialized for user: ${user.email}');
  }

  void recordActivity() {
    _lastActivityTime = DateTime.now();
    _saveSessionInfo(); // Persist activity time
    _resetIdleTimer();
  }

  void _startSessionTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = Timer(sessionTimeout, () async {
      print('⏰ Session timeout reached - logging out');
      await _handleSessionExpiry('Session expired. Please log in again.');
    });
  }

  void _startIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = Timer(idleTimeout, () async {
      final now = DateTime.now();
      final lastActivity = _lastActivityTime ?? now;
      final idleDuration = now.difference(lastActivity);

      if (idleDuration >= idleTimeout) {
        print('⏰ Idle timeout reached - logging out');
        await _handleSessionExpiry(
          'You have been logged out due to inactivity.',
        );
      }
    });
  }

  void _resetIdleTimer() {
    _startIdleTimer();
  }

  void _startTokenRefreshTimer() {
    _tokenRefreshTimer?.cancel();
    _tokenRefreshTimer = Timer.periodic(tokenRefreshInterval, (timer) async {
      final refreshed = await _authService.refreshToken();
      if (refreshed == null) {
        print('❌ Token refresh failed - session may be invalid');
        timer.cancel();
      } else {
        print('✅ Token refreshed successfully');
      }
    });
  }

  Future<void> _handleSessionExpiry(String message) async {
    await endSession();
    print('🔐 $message');

    if (_onSessionExpired != null) {
      _onSessionExpired!(message);
    }

    try {
      await _authService.signOut();
    } catch (e) {
      print('Error during session expiry logout: $e');
    }
  }

  Future<bool> validateSession() async {
    try {
      final sessionStart = await _secureStorage.read(key: _keySessionStart);
      final sessionValid = await _secureStorage.read(key: _keySessionValid);

      if (sessionStart == null || sessionValid != 'true') {
        return false;
      }

      final isValid = await _authService.validateSession();
      if (!isValid) {
        await endSession();
        return false;
      }

      final startTime = DateTime.parse(sessionStart);
      final now = DateTime.now();
      if (now.difference(startTime) > sessionTimeout) {
        print('⏰ Session expired based on duration');
        await endSession();
        return false;
      }

      final lastActivity = await _secureStorage.read(key: _keyLastActivity);
      if (lastActivity != null) {
        final lastActivityTime = DateTime.parse(lastActivity);
        if (now.difference(lastActivityTime) > idleTimeout) {
          print('⏰ Session expired due to inactivity');
          await endSession();
          return false;
        }
      }

      await initializeSession();
      return true;
    } catch (e) {
      print('❌ Session validation error: $e');
      return false;
    }
  }

  Future<void> _saveSessionInfo() async {
    try {
      await _secureStorage.write(
        key: _keySessionStart,
        value:
            _sessionStartTime?.toIso8601String() ??
            DateTime.now().toIso8601String(),
      );
      await _secureStorage.write(
        key: _keyLastActivity,
        value:
            _lastActivityTime?.toIso8601String() ??
            DateTime.now().toIso8601String(),
      );
      await _secureStorage.write(key: _keySessionValid, value: 'true');
    } catch (e) {
      print('❌ Error saving session info: $e');
    }
  }

  Future<void> endSession() async {
    _sessionTimer?.cancel();
    _idleTimer?.cancel();
    _tokenRefreshTimer?.cancel();

    _sessionTimer = null;
    _idleTimer = null;
    _tokenRefreshTimer = null;
    _lastActivityTime = null;
    _sessionStartTime = null;
    _isInitialized = false;

    await _secureStorage.delete(key: _keySessionStart);
    await _secureStorage.delete(key: _keyLastActivity);
    await _secureStorage.write(key: _keySessionValid, value: 'false');

    print('🔐 Session ended and cleaned up');
  }

  Duration? getSessionTimeRemaining() {
    if (_sessionStartTime == null) return null;

    final elapsed = DateTime.now().difference(_sessionStartTime!);
    final remaining = sessionTimeout - elapsed;

    return remaining.isNegative ? Duration.zero : remaining;
  }

  Duration? getIdleTime() {
    if (_lastActivityTime == null) return null;

    return DateTime.now().difference(_lastActivityTime!);
  }

  bool get isSessionActive => _isInitialized && _sessionStartTime != null;

  DateTime? get sessionStartTime => _sessionStartTime;

  DateTime? get lastActivityTime => _lastActivityTime;

  void dispose() {
    _sessionTimer?.cancel();
    _idleTimer?.cancel();
    _tokenRefreshTimer?.cancel();
  }
}
