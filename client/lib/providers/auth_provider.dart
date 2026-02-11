import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  Map<String, dynamic>? _user;
  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _error;

  Map<String, dynamic>? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get error => _error;
  bool get isAdmin => _user?['role'] == 'admin';
  bool get isCustomer => _user?['role'] == 'customer';
  String get userName => _user?['full_name'] ?? 'User';
  String get userEmail => _user?['email'] ?? '';

  // Check stored auth on app start
  Future<bool> checkAuth() async {
    try {
      await _api.loadToken();
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString('user_data');

      if (userData != null) {
        _user = jsonDecode(userData);
        _isAuthenticated = true;
        notifyListeners();

        // Verify token is still valid
        try {
          final response = await _api.getProfile();
          _user = response.data['user'];
          await prefs.setString('user_data', jsonEncode(_user));
        } catch (e) {
          // Token expired
          await logout();
          return false;
        }

        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Email/Password Login
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.login(email, password);
      final data = response.data;

      _user = data['user'];
      _isAuthenticated = true;

      await _api.saveToken(data['token']);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(_user));

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = _extractError(e);
      notifyListeners();
      return false;
    }
  }

  // Register
  Future<bool> register(Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.register(data);
      final resData = response.data;

      _user = resData['user'];
      _isAuthenticated = true;

      await _api.saveToken(resData['token']);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(_user));

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = _extractError(e);
      notifyListeners();
      return false;
    }
  }

  // Google Sign-In
  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
      );

      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        _isLoading = false;
        _error = 'Failed to get Google authentication token.';
        notifyListeners();
        return false;
      }

      final response = await _api.googleSignIn(idToken);
      final data = response.data;

      _user = data['user'];
      _isAuthenticated = true;

      await _api.saveToken(data['token']);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(_user));

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = _extractError(e);
      notifyListeners();
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    _user = null;
    _isAuthenticated = false;
    _error = null;
    await _api.clearToken();

    try {
      await GoogleSignIn().signOut();
    } catch (_) {}

    notifyListeners();
  }

  // Update profile
  Future<bool> updateProfile(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.updateProfile(data);
      _user = response.data['user'];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(_user));

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = _extractError(e);
      notifyListeners();
      return false;
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  String _extractError(dynamic e) {
    if (e is DioException && e.response != null) {
      return e.response?.data['message'] ?? 'An error occurred.';
    }
    return 'Connection error. Please check your internet.';
  }
}
