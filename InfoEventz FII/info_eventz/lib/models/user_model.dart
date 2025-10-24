class UserModel {
  final int id;
  final String fullName;
  final String email;
  final int phoneNumber;
  final int checkinStatus;
  final String? verification;
  final int? accreditationStatus;
  final String qrCode;
  final int status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String name;
  final int? scannedByUserId; // Track who scanned this user

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.checkinStatus,
    this.verification,
    this.accreditationStatus,
    required this.qrCode,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.name,
    this.scannedByUserId,
  });

  bool get isCheckedIn => checkinStatus == 1;
  bool get canCheckIn => checkinStatus == 0;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phone_number'] ?? 0,
      checkinStatus: json['checkin_status'] ?? 0,
      verification: json['verification'],
      accreditationStatus: json['accreditation_status'],
      qrCode: json['qr_code'] ?? '',
      status: json['status'] ?? 0,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toIso8601String()),
      name: json['name'] ?? '',
      scannedByUserId: json['scanned_by_user_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone_number': phoneNumber,
      'checkin_status': checkinStatus,
      'verification': verification,
      'accreditation_status': accreditationStatus,
      'qr_code': qrCode,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'name': name,
      'scanned_by_user_id': scannedByUserId,
    };
  }

  UserModel copyWith({
    int? checkinStatus,
    DateTime? updatedAt,
    int? scannedByUserId,
  }) {
    return UserModel(
      id: id,
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      checkinStatus: checkinStatus ?? this.checkinStatus,
      verification: verification,
      accreditationStatus: accreditationStatus,
      qrCode: qrCode,
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      name: name,
      scannedByUserId: scannedByUserId ?? this.scannedByUserId,
    );
  }
}