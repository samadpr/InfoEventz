import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:info_eventz/models/login_response.dart';
import 'package:info_eventz/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

final authServiceProvider = Provider((ref) => AuthService());

class AuthService {
  final ApiService _apiService = ApiService();
  static const String _userKey = 'logged_in_user';
  static const String _isLoggedInKey = 'is_logged_in';

  Future<LoginResponse> login(String username, String password) async {
    try {
      // Initialize Dio before first API call
      _apiService.initialize();

      final response = await _apiService.post(
        '/login/',
        data: {
          'username': username,
          'password': password,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final loginResponse = LoginResponse.fromJson(response.data);

        if (loginResponse.success && loginResponse.user != null) {
          await _saveLoginData(loginResponse.user!);
        }

        return loginResponse;
      }

      return LoginResponse(
        success: false,
        message: 'Login failed. Please try again.',
      );
    } catch (e) {
      print('❌ Login Exception: $e');
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  Future<void> _saveLoginData(LoggedInUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, json.encode(user.toJson()));
    await prefs.setBool(_isLoggedInKey, true);
  }

  Future<LoggedInUser?> getLoggedInUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_userKey);
      if (userJson != null) {
        return LoggedInUser.fromJson(json.decode(userJson));
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.setBool(_isLoggedInKey, false);
  }
}