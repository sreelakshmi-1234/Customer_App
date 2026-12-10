import 'dart:convert';

PasswordResponse passwordResponseFromJson(String str) =>
    PasswordResponse.fromJson(json.decode(str));

String passwordResponseToJson(PasswordResponse data) =>
    json.encode(data.toJson());

class PasswordResponse {
  bool? success;
  String? message;
  String? authToken;

  PasswordResponse({this.success, this.message, this.authToken});

  factory PasswordResponse.fromJson(Map<String, dynamic> json) =>
      PasswordResponse(
        success: json["success"],
        message: json["message"],
        authToken: json["auth_token"],
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "auth_token": authToken,
  };
}
