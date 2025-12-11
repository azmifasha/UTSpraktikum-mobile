import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;

  static const String _userKey = 'user';
  static const String _usersListKey = 'users_list';

  Future<void> checkLoginStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // If no users exist yet, create a demo user to make testing easier.
      final usersListJson = prefs.getStringList(_usersListKey) ?? [];
      if (usersListJson.isEmpty) {
        final demoUser =
            User(username: 'test', password: '123456', name: 'Demo User');
        usersListJson.add(json.encode(demoUser.toJson()));
        await prefs.setStringList(_usersListKey, usersListJson);
        debugPrint('Demo user created: test / 123456');
      }
      final userJson = prefs.getString(_userKey);
      if (userJson != null) {
        _currentUser = User.fromJson(json.decode(userJson));
      } else {
        _currentUser = null;
      }
      notifyListeners();
    } catch (e) {
      _currentUser = null;
      notifyListeners();
      debugPrint('Error checking login status: $e');
    }
  }

  Future<String?> register(String username, String password,
      {String? name}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final usersListJson = prefs.getStringList(_usersListKey) ?? [];

      // Check if username already exists
      for (String userJson in usersListJson) {
        final user = User.fromJson(json.decode(userJson));
        if (user.username == username) {
          _isLoading = false;
          notifyListeners();
          return 'Username sudah digunakan';
        }
      }

      // Create new user
      final newUser = User(
        username: username,
        password: password,
        name: name,
      );

      // Add to users list
      usersListJson.add(json.encode(newUser.toJson()));
      await prefs.setStringList(_usersListKey, usersListJson);

      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return 'Terjadi kesalahan saat registrasi';
    }
  }

  Future<String?> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final usersListJson = prefs.getStringList(_usersListKey) ?? [];

      for (String userJson in usersListJson) {
        final user = User.fromJson(json.decode(userJson));
        if (user.username == username && user.password == password) {
          _currentUser = user;
          await prefs.setString(_userKey, userJson);
          _isLoading = false;
          notifyListeners();
          return null;
        }
      }

      _isLoading = false;
      notifyListeners();
      return 'Username atau password salah';
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return 'Terjadi kesalahan saat login';
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    _currentUser = null;
    notifyListeners();
  }
}
