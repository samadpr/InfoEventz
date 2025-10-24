import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:info_eventz/models/checkin_response.dart';
import 'package:info_eventz/models/user_model.dart';
import 'package:info_eventz/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

final userServiceProvider = Provider((ref) => UserService());

class UserService {
  final ApiService _apiService = ApiService();
  static const String _scannedUsersKey = 'scanned_users';

  Future<UserModel?> getUserFromQR(String qrCode) async {
    try {
      final response = await _apiService.get(
        '/get-registration-from-qr',
        queryParameters: {'qr_value': qrCode},
      );

      if (response.statusCode == 200 && response.data != null) {
        final user = UserModel.fromJson(response.data);
        return user;
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user from QR: ${e.toString()}');
    }
  }

  Future<CheckinResponse> checkInUser(String email) async {
    try {
      final response = await _apiService.post(
        '/checkin-registration',
        data: {'email': email},
      );

      if (response.statusCode == 200) {
        return CheckinResponse.fromJson(response.data);
      }
      throw Exception('Failed to check in user');
    } catch (e) {
      // Re-throw with the actual error message from API if available
      rethrow;
    }
  }

  Future<List<UserModel>> getScannedUsers(int loggedInUserId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final scannedUsersJson = prefs.getStringList(_scannedUsersKey) ?? [];

      final allUsers = scannedUsersJson
          .map((userJson) => UserModel.fromJson(json.decode(userJson)))
          .toList();

      // Filter users scanned by the logged-in user
      return allUsers
          .where((user) => user.scannedByUserId == loggedInUserId)
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveScannedUser(UserModel user, int loggedInUserId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final scannedUsersJson = prefs.getStringList(_scannedUsersKey) ?? [];

      final allUsers = scannedUsersJson
          .map((userJson) => UserModel.fromJson(json.decode(userJson)))
          .toList();

      // Remove existing user if already exists
      allUsers.removeWhere((u) => u.id == user.id && u.scannedByUserId == loggedInUserId);

      // Add updated user with scanned_by_user_id at the beginning
      final updatedUser = user.copyWith(scannedByUserId: loggedInUserId);
      allUsers.insert(0, updatedUser);

      // Keep only last 500 scanned users (across all users)
      if (allUsers.length > 500) {
        allUsers.removeRange(500, allUsers.length);
      }

      final updatedUsersJson = allUsers
          .map((user) => json.encode(user.toJson()))
          .toList();

      await prefs.setStringList(_scannedUsersKey, updatedUsersJson);
    } catch (e) {
      // Handle error silently for local storage
    }
  }

  Future<void> updateUserCheckinStatus(
    UserModel user,
    int newStatus,
    int loggedInUserId,
  ) async {
    try {
      final updatedUser = user.copyWith(
        checkinStatus: newStatus,
        updatedAt: DateTime.now(),
        scannedByUserId: loggedInUserId,
      );
      await saveScannedUser(updatedUser, loggedInUserId);
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> clearAllScannedUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_scannedUsersKey);
    } catch (e) {
      // Handle error silently
    }
  }
}