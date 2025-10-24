class GuestModel {
  final String token;
  final String firstname;
  final String lastname;
  final String category;
  final String rfidToken;
  final String headshot;
  final String company;
  final int checkinStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? scannedByUserId;
  final String? scannedByUsername;

  GuestModel({
    required this.token,
    required this.firstname,
    required this.lastname,
    required this.category,
    required this.rfidToken,
    required this.headshot,
    required this.company,
    required this.checkinStatus,
    required this.createdAt,
    required this.updatedAt,
    this.scannedByUserId,
    this.scannedByUsername,
  });

  String get fullName => '${firstname} ${lastname}'.trim();
  
  bool get isCheckedIn => checkinStatus == 1;
  bool get canCheckIn => checkinStatus == 0 || checkinStatus == 2;
  bool get canCheckout => checkinStatus == 1;

  factory GuestModel.fromJson(Map<String, dynamic> json) {
    return GuestModel(
      token: json['token'] ?? '',
      firstname: json['firstname'] ?? '',
      lastname: json['lastname'] ?? '',
      category: json['category'] ?? '',
      rfidToken: json['rfid_token'] ?? '',
      headshot: json['headshot'] ?? '',
      company: json['company'] ?? '',
      checkinStatus: json['checkin_status'] ?? 0,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toIso8601String()),
      scannedByUserId: json['scanned_by_user_id'],
      scannedByUsername: json['scanned_by_username'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'firstname': firstname,
      'lastname': lastname,
      'category': category,
      'rfid_token': rfidToken,
      'headshot': headshot,
      'company': company,
      'checkin_status': checkinStatus,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'scanned_by_user_id': scannedByUserId,
      'scanned_by_username': scannedByUsername,
    };
  }

  GuestModel copyWith({
    int? checkinStatus,
    DateTime? updatedAt,
    int? scannedByUserId,
    String? scannedByUsername,
  }) {
    return GuestModel(
      token: token,
      firstname: firstname,
      lastname: lastname,
      category: category,
      rfidToken: rfidToken,
      headshot: headshot,
      company: company,
      checkinStatus: checkinStatus ?? this.checkinStatus,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      scannedByUserId: scannedByUserId ?? this.scannedByUserId,
      scannedByUsername: scannedByUsername ?? this.scannedByUsername,
    );
  }
}

// API Response Models
class GuestResponse {
  final bool success;
  final String? message;
  final GuestModel? guest;

  GuestResponse({
    required this.success,
    this.message,
    this.guest,
  });

  factory GuestResponse.fromJson(Map<String, dynamic> json) {
    return GuestResponse(
      success: json['success'] ?? true,
      message: json['message'],
      guest: json['token'] != null ? GuestModel.fromJson(json) : null,
    );
  }
}

class CheckinResponse {
  final bool success;
  final String message;
  final int? checkinStatus;

  CheckinResponse({
    required this.success,
    required this.message,
    this.checkinStatus,
  });

  factory CheckinResponse.fromJson(Map<String, dynamic> json) {
    return CheckinResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      checkinStatus: json['checkin_status'],
    );
  }
}

class CheckoutAllResponse {
  final bool success;
  final String message;
  final int? count;

  CheckoutAllResponse({
    required this.success,
    required this.message,
    this.count,
  });

  factory CheckoutAllResponse.fromJson(Map<String, dynamic> json) {
    return CheckoutAllResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      count: json['count'],
    );
  }
}