class LoginResponse {
  final bool success;
  final String message;
  final LoggedInUser? user;

  LoginResponse({
    required this.success,
    required this.message,
    this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      user: json['user'] != null ? LoggedInUser.fromJson(json['user']) : null,
    );
  }
}

class LoggedInUser {
  final int id;
  final String username;
  final String areaName;
  final int status;

  LoggedInUser({
    required this.id,
    required this.username,
    required this.areaName,
    required this.status,
  });

  factory LoggedInUser.fromJson(Map<String, dynamic> json) {
    return LoggedInUser(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      areaName: json['area_name'] ?? '',
      status: json['status'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'area_name': areaName,
      'status': status,
    };
  }
}
