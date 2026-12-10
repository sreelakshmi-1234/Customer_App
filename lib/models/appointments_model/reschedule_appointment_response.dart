import 'dart:convert';

RescheduleAppointmentResponse rescheduleAppointmentResponseFromJson(String str) =>
    RescheduleAppointmentResponse.fromJson(json.decode(str));

String rescheduleAppointmentResponseToJson(RescheduleAppointmentResponse data) =>
    json.encode(data.toJson());

class RescheduleAppointmentResponse {
  bool? success;
  String? message;
  int? appointmentId;

  RescheduleAppointmentResponse({
    this.success,
    this.message,
    this.appointmentId,
  });

  factory RescheduleAppointmentResponse.fromJson(Map<String, dynamic> json) =>
      RescheduleAppointmentResponse(
        success: json["success"],
        message: json["message"],
        appointmentId: json["appointment_id"],
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "appointment_id": appointmentId,
      };
}

