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
      await _dbHelper.insert(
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

      // Do NOT auto-authenticate the user after registration. Require explicit sign-in.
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

  /// Update current user's profile. Only non-null fields are updated.
  /// If [newPassword] is provided, [currentPassword] must match the existing password.
  Future<bool> updateProfile({
    String? username,
    String? email,
    String? currentPassword,
    String? newPassword,
  }) async {
    if (_currentUserId == null) {
      _error = 'No authenticated user';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Check uniqueness for username/email against OTHER users
      if (username != null || email != null) {
        final existing = await _dbHelper.query(
          AppConstants.usersTable,
          where: '(username = ? OR email = ?) AND id != ?',
          whereArgs: [username ?? '', email ?? '', _currentUserId],
        );
        if (existing.isNotEmpty) {
          _error = 'Username or email already taken';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      }

      // If changing password, verify current password
      if (newPassword != null) {
        if (currentPassword == null) {
          _error = 'Current password is required to change password';
          _isLoading = false;
          notifyListeners();
          return false;
        }

        final hashedCurrent = _hashPassword(currentPassword);
        final users = await _dbHelper.query(
          AppConstants.usersTable,
          where: 'id = ? AND password = ?',
          whereArgs: [_currentUserId, hashedCurrent],
        );
        if (users.isEmpty) {
          _error = 'Current password is incorrect';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      }

      final updates = <String, dynamic>{'updated_at': DateTime.now().toIso8601String()};
      if (username != null) updates['username'] = username;
      if (email != null) updates['email'] = email;
      if (newPassword != null) updates['password'] = _hashPassword(newPassword);

      if (updates.length > 1) {
        await _dbHelper.update(
          AppConstants.usersTable,
          updates,
          where: 'id = ?',
          whereArgs: [_currentUserId],
        );
      }

      // Update in-memory state
      if (username != null) _currentUsername = username;
      if (email != null) _currentEmail = email;

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Update failed: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}





