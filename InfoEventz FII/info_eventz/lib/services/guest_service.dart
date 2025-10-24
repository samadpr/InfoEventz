import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:info_eventz/models/guest_model.dart';
import 'package:info_eventz/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

final guestServiceProvider = Provider((ref) => GuestService());

class GuestService {
  final ApiService _apiService = ApiService();
  static const String _scannedGuestsKey = 'scanned_guests';

  // Get guest from QR code
  Future<GuestResponse> getGuestFromQR(String qrCode) async {
    try {
      final response = await _apiService.getGuestByQR(qrCode);

      if (response.statusCode == 200 && response.data != null) {
        // Check if response has 'success' field
        if (response.data is Map<String, dynamic>) {
          final success = response.data['success'];
          
          if (success == false) {
            return GuestResponse(
              success: false,
              message: response.data['message'] ?? 'Guest not found',
            );
          }
          
          final guest = GuestModel.fromJson(response.data);
          return GuestResponse(
            success: true,
            guest: guest,
          );
        }
      }
      
      return GuestResponse(
        success: false,
        message: 'Failed to fetch guest details',
      );
    } catch (e) {
      return GuestResponse(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  // Check-in guest
  Future<CheckinResponse> checkinGuest({
    required String guestToken,
    required int scannedByUserId,
    required String scannedByUsername,
  }) async {
    try {
      final response = await _apiService.checkinGuest(
        guestToken: guestToken,
        scannedByUserId: scannedByUserId,
        scannedByUsername: scannedByUsername,
      );

      if (response.statusCode == 200 && response.data != null) {
        return CheckinResponse.fromJson(response.data);
      }
      
      return CheckinResponse(
        success: false,
        message: 'Check-in failed. Please try again.',
      );
    } catch (e) {
      return CheckinResponse(
        success: false,
        message: e.toString(),
      );
    }
  }

  // Checkout guest
  Future<CheckinResponse> checkoutGuest({
    required String guestToken,
    required int scannedByUserId,
    required String scannedByUsername,
  }) async {
    try {
      final response = await _apiService.checkoutGuest(
        guestToken: guestToken,
        scannedByUserId: scannedByUserId,
        scannedByUsername: scannedByUsername,
      );

      if (response.statusCode == 200 && response.data != null) {
        return CheckinResponse.fromJson(response.data);
      }
      
      return CheckinResponse(
        success: false,
        message: 'Checkout failed. Please try again.',
      );
    } catch (e) {
      return CheckinResponse(
        success: false,
        message: e.toString(),
      );
    }
  }

  // Checkout all guests in area
  Future<CheckoutAllResponse> checkoutAllGuests({
    required int userId,
    required String username,
    required String area,
  }) async {
    try {
      final response = await _apiService.checkoutAll(
        userId: userId,
        username: username,
        area: area,
      );

      if (response.statusCode == 200 && response.data != null) {
        return CheckoutAllResponse.fromJson(response.data);
      }
      
      return CheckoutAllResponse(
        success: false,
        message: 'Checkout all failed. Please try again.',
      );
    } catch (e) {
      return CheckoutAllResponse(
        success: false,
        message: e.toString(),
      );
    }
  }

  // Local storage methods
  Future<List<GuestModel>> getScannedGuests(int loggedInUserId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final scannedGuestsJson = prefs.getStringList(_scannedGuestsKey) ?? [];

      final allGuests = scannedGuestsJson
          .map((guestJson) => GuestModel.fromJson(json.decode(guestJson)))
          .toList();

      return allGuests
          .where((guest) => guest.scannedByUserId == loggedInUserId)
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<GuestModel>> getCheckedInGuests(int loggedInUserId) async {
    final guests = await getScannedGuests(loggedInUserId);
    return guests.where((g) => g.checkinStatus == 1).toList();
  }

  Future<List<GuestModel>> getCheckedOutGuests(int loggedInUserId) async {
    final guests = await getScannedGuests(loggedInUserId);
    return guests.where((g) => g.checkinStatus == 2).toList();
  }

  Future<void> saveScannedGuest(
    GuestModel guest,
    int loggedInUserId,
    String loggedInUsername,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final scannedGuestsJson = prefs.getStringList(_scannedGuestsKey) ?? [];

      final allGuests = scannedGuestsJson
          .map((guestJson) => GuestModel.fromJson(json.decode(guestJson)))
          .toList();

      allGuests.removeWhere(
        (g) => g.token == guest.token && g.scannedByUserId == loggedInUserId,
      );

      final updatedGuest = guest.copyWith(
        scannedByUserId: loggedInUserId,
        scannedByUsername: loggedInUsername,
      );
      allGuests.insert(0, updatedGuest);

      if (allGuests.length > 1000) {
        allGuests.removeRange(1000, allGuests.length);
      }

      final updatedGuestsJson = allGuests
          .map((guest) => json.encode(guest.toJson()))
          .toList();

      await prefs.setStringList(_scannedGuestsKey, updatedGuestsJson);
    } catch (e) {
      print('Error saving guest: $e');
    }
  }

  Future<void> updateGuestStatus(
    GuestModel guest,
    int newStatus,
    int loggedInUserId,
    String loggedInUsername,
  ) async {
    final updatedGuest = guest.copyWith(
      checkinStatus: newStatus,
      updatedAt: DateTime.now(),
    );
    await saveScannedGuest(updatedGuest, loggedInUserId, loggedInUsername);
  }

  Future<void> clearAllScannedGuests() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_scannedGuestsKey);
    } catch (e) {
      print('Error clearing guests: $e');
    }
  }
}