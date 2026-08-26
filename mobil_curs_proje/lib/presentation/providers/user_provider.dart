import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProvider extends ChangeNotifier {
  static const String _userNameKey = 'user_name';
  static const String _userEmailKey = 'user_email';
  
  String _userName = 'User';
  String _userEmail = 'user@example.com';

  String get userName => _userName;
  String get userEmail => _userEmail;

  UserProvider() {
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _userName = prefs.getString(_userNameKey) ?? 'User';
      _userEmail = prefs.getString(_userEmailKey) ?? 'user@example.com';
      notifyListeners();
    } catch (e) {
      // Default values already set
    }
  }

  Future<void> updateUserName(String name) async {
    if (name.trim().isEmpty) return;
    
    _userName = name.trim();
    notifyListeners();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userNameKey, _userName);
    } catch (e) {
      // Ignore error
    }
  }

  Future<void> updateUserEmail(String email) async {
    if (email.trim().isEmpty) return;
    
    _userEmail = email.trim();
    notifyListeners();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userEmailKey, _userEmail);
    } catch (e) {
      // Ignore error
    }
  }
}





