import 'package:flutter/material.dart';

/// Global navigation controller — lets any screen switch the bottom nav tab
/// without needing a NavigatorKey or pushing routes.
class NavController extends ChangeNotifier {
  int _currentIndex = 0;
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
}
