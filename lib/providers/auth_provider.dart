import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;

  final AuthService _service = AuthService();

  Future<void> login(String email, String password) async {
    _setLoading(true);
    try {
      final user = await _service.login(email, password);
      _currentUser = user;
      await _service.saveUser(user);
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Login failed: ${e.toString()}';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loginAsGuest() async {
    _setLoading(true);
    try {
      final guest = await _service.loginAsGuest();
      _currentUser = guest;
      await _service.saveUser(guest);
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Guest login failed: ${e.toString()}';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    await _service.signOut();
    notifyListeners();
  }

  Future<void> checkAuthStatus() async {
    _setLoading(true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      
      if (userJson != null) {
        // In a real app, you'd parse the JSON properly
        // For now, we'll just clear it and require login
        await prefs.remove('user');
      }
    } catch (e) {
      _error = 'Auth check failed: ${e.toString()}';
    } finally {
      _setLoading(false);
    }
  }

  void updateAvailability(bool isAvailable) {
    if (_currentUser != null) {
      _currentUser = User(
        id: _currentUser!.id,
        email: _currentUser!.email,
        name: _currentUser!.name,
        role: _currentUser!.role,
        department: _currentUser!.department,
        roomNumber: _currentUser!.roomNumber,
        isAvailable: isAvailable,
      );
      notifyListeners();
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  Future<void> _saveUserToPrefs(User user) async {
    final prefs = await SharedPreferences.getInstance();
    // In a real app, you'd save the full JSON
    await prefs.setString('user_email', user.email);
    await prefs.setString('user_role', user.role.toString());
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
