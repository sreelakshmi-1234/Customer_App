import 'dart:convert';

OtpResponse otpResponseFromJson(String str) =>
    OtpResponse.fromJson(json.decode(str));

String otpResponseToJson(OtpResponse data) => json.encode(data.toJson());

class OtpResponse {
  bool? success;
  String? message;
  int? userId;
  String? fullName;
  String? email;
  String? phoneNumber;

  OtpResponse({
    this.success,
    this.message,
    this.userId,
    this.fullName,
    this.email,
    this.phoneNumber,
  });

  factory OtpResponse.fromJson(Map<String, dynamic> json) => OtpResponse(
    success: json["success"],
    message: json["message"],
    userId: json["user_id"],
    fullName: json["full_name"],
    email: json["email"],
    phoneNumber: json["phone_number"],
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "user_id": userId,
    "full_name": fullName,
    "email": email,
    "phone_number": phoneNumber,
  };
}
