import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:info_eventz/models/heckin_response.dart';
import 'package:info_eventz/models/user_model.dart';
import 'package:info_eventz/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

final userServiceProvider = Provider((ref) => UserService());

class UserService {
  final ApiService _apiService = ApiService();
  static const String _scannedUsersKey = 'scanned_user';

  Future<UserModel?> getUserFromQR(String qrCode) async {
    try {
      final response = await _apiService.get(
        '/get-registration-from-qr',
        queryParameters: {'qr_value': qrCode},
      );

      if (response.statusCode == 200 && response.data != null) {
        final user = UserModel.fromJson(response.data);
        await _saveScannedUser(user);
        return user;
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user from QR: ${e.toString()}');
    }
  }

  // Future<UserModel?> validateUser(String qrCode) async {
  //   try {
  //     final response = await _apiService.post(
  //       '/validate-user',
  //       data: {'qr_code': qrCode},
  //     );

  //     if (response.statusCode == 200) {
  //       return UserModel.fromJson(response.data);
  //     }
  //     return null;
  //   } catch (e) {
  //     throw Exception('Failed to validate user: ${e.toString()}');
  //   }
  // }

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
      throw Exception('Failed to check in user: ${e.toString()}');
    }
  }

  Future<List<UserModel>> getScannedUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final scannedUsersJson = prefs.getStringList(_scannedUsersKey) ?? [];

      return scannedUsersJson
          .map((userJson) => UserModel.fromJson(json.decode(userJson)))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> _saveScannedUser(UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final scannedUsers = await getScannedUsers();

      // Remove existing user if already exists
      scannedUsers.removeWhere((u) => u.id == user.id);

      // Add updated user at the beginning
      scannedUsers.insert(0, user);

      // Keep only last 100 scanned users
      if (scannedUsers.length > 100) {
        scannedUsers.removeRange(100, scannedUsers.length);
      }

      final scannedUsersJson = scannedUsers
          .map((user) => json.encode(user.toJson()))
          .toList();

      await prefs.setStringList(_scannedUsersKey, scannedUsersJson);
    } catch (e) {
      // Handle error silently for local storage
    }
  }

  Future<void> updateUserCheckinStatus(UserModel user, int newStatus) async {
    try {
      final updatedUser = user.copyWith(
        checkinStatus: newStatus,
        updatedAt: DateTime.now(),
      );
      await _saveScannedUser(updatedUser);
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> clearScannedUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_scannedUsersKey);
    } catch (e) {
      // Handle error silently
    }
  }
}
