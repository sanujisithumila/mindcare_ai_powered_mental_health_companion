import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserProvider with ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> fetchUser(String uid) async {
    _isLoading = true;
    notifyListeners();

    try {
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(uid)
          .get();
      if (doc.exists) {
        _user = UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
    } catch (e) {
      debugPrint("Error fetching user: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    required String newName,
    required String newEmail,
  }) async {
    if (_user == null) return false;

    try {
      await _firestore.collection('users').doc(_user!.uid).update({
        'fullName': newName,
        'email': newEmail,
      });

      _user = UserModel(
        uid: _user!.uid,
        fullName: newName,
        email: newEmail,
        createdAt: _user!.createdAt,
      );

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Update failed: $e");
      return false;
    }
  }
}
