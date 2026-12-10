import 'dart:convert';

CancelAppointmentResponse cancelAppointmentResponseFromJson(String str) =>
    CancelAppointmentResponse.fromJson(json.decode(str));

String cancelAppointmentResponseToJson(CancelAppointmentResponse data) =>
    json.encode(data.toJson());

class CancelAppointmentResponse {
  bool? success;
  String? message;

  CancelAppointmentResponse({
    this.success,
    this.message,
  });

  factory CancelAppointmentResponse.fromJson(Map<String, dynamic> json) =>
      CancelAppointmentResponse(
        success: json["success"],
        message: json["message"],
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
      };
}

