import 'package:flutter/foundation.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../../data/database/database_helper.dart';
import '../../core/constants/app_constants.dart';

class AuthProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  int? _currentUserId;
  String? _currentUsername;
  String? _currentEmail;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _error;

  int? get currentUserId => _currentUserId;
  String? get currentUsername => _currentUsername;
  String? get currentEmail => _currentEmail;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get error => _error;

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<bool> register({
    required String username,
    required String email,
    required String password,
    String? fullName,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Check if username exists
      final existingUser = await _dbHelper.query(
        AppConstants.usersTable,
        where: 'username = ? OR email = ?',
        whereArgs: [username, email],
      );

      if (existingUser.isNotEmpty) {
        _error = 'Username or email already exists';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Hash password
      final hashedPassword = _hashPassword(password);
      final now = DateTime.now().toIso8601String();

      // Insert user
      final userId = await _dbHelper.insert(
        AppConstants.usersTable,
        {
          'username': username,
          'email': email,
          'password': hashedPassword,
          'full_name': fullName ?? '',
          'created_at': now,
          'updated_at': now,
        },
      );

      _currentUserId = userId;
      _currentUsername = username;
      _currentEmail = email;
      _isAuthenticated = true;
      _error = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Registration failed: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final hashedPassword = _hashPassword(password);

      final users = await _dbHelper.query(
        AppConstants.usersTable,
        where: 'username = ? AND password = ?',
        whereArgs: [username, hashedPassword],
      );

      if (users.isEmpty) {
        _error = 'Invalid username or password';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final user = users.first;
      _currentUserId = user['id'] as int;
      _currentUsername = user['username'] as String;
      _currentEmail = user['email'] as String;
      _isAuthenticated = true;
      _error = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Login failed: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _currentUserId = null;
    _currentUsername = null;
    _currentEmail = null;
    _isAuthenticated = false;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}


