import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class AuthProvider extends ChangeNotifier {
  final _authService = AuthService();
  final _firestore = FirestoreService();

  bool isLoading = false;

  Future<void> signup(
      String name, String email, String password) async {
    try {
      isLoading = true;
      notifyListeners();

      final user = await _authService.signUp(email, password);

      if (user != null) {
        await _firestore.createUser(
          uid: user.uid,
          name: name,
          email: email,
        );
      }
    } catch (e) {
      print("Signup error: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    try {
      isLoading = true;
      notifyListeners();

      await _authService.login(email, password);
    } catch (e) {
      print("Login error: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void logout() {
    _authService.logout();
    notifyListeners();
  }
}