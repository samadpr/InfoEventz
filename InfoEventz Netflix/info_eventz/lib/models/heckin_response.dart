class CheckinResponse {
  final String message;
  final int checkinStatus;

  CheckinResponse({
    required this.message,
    required this.checkinStatus,
  });

  factory CheckinResponse.fromJson(Map<String, dynamic> json) {
    return CheckinResponse(
      message: json['message'] ?? '',
      checkinStatus: json['checkin_status'] ?? 0,
    );
  }
}