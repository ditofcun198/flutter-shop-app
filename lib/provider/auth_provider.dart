import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:doan_lttdd/models/user_model.dart';
import 'package:doan_lttdd/database/database_helper.dart';
import 'package:doan_lttdd/utils/constants.dart';
import 'package:uuid/uuid.dart';

class AuthProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  User? _user;
  bool _isAuthenticated = false;
  bool _isLoading = false;

  User? get user => _user;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _init();
  }

  Future<void> _init() async {
    await checkAuthStatus();
  }

  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(Constants.prefIsLoggedIn) ?? false;

    if (isLoggedIn) {
      final userData = prefs.getString(Constants.prefUser);
      if (userData != null) {
        _user = User.fromJson(json.decode(userData));
        _isAuthenticated = true;
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Check if user exists in database
      final userData = await _dbHelper.query(
        Constants.tableUsers,
        where: 'email = ? AND password = ?',
        whereArgs: [email, password],
      );

      if (userData.isNotEmpty) {
        _user = User.fromJson(userData.first);
        _isAuthenticated = true;

        // Save to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(Constants.prefIsLoggedIn, true);
        await prefs.setString(Constants.prefUser, json.encode(_user!.toJson()));
        await prefs.setString(Constants.prefToken, _user!.id); // Use user id as token

        notifyListeners();
      } else {
        throw Exception('Invalid email or password');
      }
    } catch (e) {
      _isAuthenticated = false;
      notifyListeners();
      throw Exception('Login failed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register(String email, String password, String name) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Check if email already exists
      final existingUser = await _dbHelper.query(
        Constants.tableUsers,
        where: 'email = ?',
        whereArgs: [email],
      );

      if (existingUser.isNotEmpty) {
        throw Exception('Email already exists');
      }

      final userId = const Uuid().v4();

      _user = User(
        id: userId,
        email: email,
        name: name,
        points: 0,
      );

      final userData = _user!.toJson();
      userData['password'] = password;

      await _dbHelper.insert(Constants.tableUsers, userData);

      _isAuthenticated = true;

      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(Constants.prefIsLoggedIn, true);
      await prefs.setString(Constants.prefUser, json.encode(_user!.toJson()));
      await prefs.setString(Constants.prefToken, userId);

      notifyListeners();
    } catch (e) {
      _isAuthenticated = false;
      notifyListeners();
      throw Exception('Registration failed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = null;
      _isAuthenticated = false;

      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      notifyListeners();
    } catch (e) {
      throw Exception('Logout failed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile({
    String? name,
    String? phone,
    String? address,
    String? avatarUrl,
  }) async {
    if (_user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      if (name != null) _user!.name = name;
      if (phone != null) _user!.phone = phone;
      if (address != null) _user!.address = address;
      if (avatarUrl != null) _user!.avatarUrl = avatarUrl;

      await _dbHelper.update(
        Constants.tableUsers,
        _user!.toJson(),
        where: 'id = ?',
        whereArgs: [_user!.id],
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(Constants.prefUser, json.encode(_user!.toJson()));

      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addPoints(int points) async {
    if (_user == null) return;

    _user!.points += points;
    await _dbHelper.update(
      Constants.tableUsers,
      _user!.toJson(),
      where: 'id = ?',
      whereArgs: [_user!.id],
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(Constants.prefUser, json.encode(_user!.toJson()));

    notifyListeners();
  }
}