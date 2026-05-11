import 'package:flutter/material.dart';

class SessionsNavigationRequest {
  final bool scrollToMySessions;
  final String? bookingId;

  const SessionsNavigationRequest({
    required this.scrollToMySessions,
    this.bookingId,
  });
}

/// Global navigation controller — lets any screen switch the bottom nav tab
/// without needing a NavigatorKey or pushing routes.
class NavController extends ChangeNotifier {
  int _currentIndex = 0;
  bool _scrollToMySessions = false;
  String? _targetBookingId;
  int get currentIndex => _currentIndex;

  void goTo(int index) {
    if (_currentIndex != index) {
      _currentIndex = index;
      notifyListeners();
    }
  }

  void goHome() => goTo(0);
  void goChatbot() => goTo(1);
  void goBooking() => goTo(2);
  void goResources() => goTo(3);
  void goProfile() => goTo(4);

  void goToMySessionsSection({String? bookingId}) {
    _scrollToMySessions = true;
    _targetBookingId = (bookingId == null || bookingId.trim().isEmpty)
        ? null
        : bookingId.trim();
    goProfile();
  }

  SessionsNavigationRequest consumeSessionsNavigationRequest() {
    final request = SessionsNavigationRequest(
      scrollToMySessions: _scrollToMySessions,
      bookingId: _targetBookingId,
    );
    _scrollToMySessions = false;
    _targetBookingId = null;
    return request;
  }
}
