import 'dart:convert';

AddAppointmentResponse addAppointmentResponseFromJson(String str) =>
    AddAppointmentResponse.fromJson(json.decode(str));

String addAppointmentResponseToJson(AddAppointmentResponse data) =>
    json.encode(data.toJson());

class AddAppointmentResponse {
  bool? success;
  String? message;
  int? id;
  String? appointmentId;

  AddAppointmentResponse({
    this.success,
    this.message,
    this.id,
    this.appointmentId,
  });

  factory AddAppointmentResponse.fromJson(Map<String, dynamic> json) =>
      AddAppointmentResponse(
        success: json["success"],
        message: json["message"],
        id: json["id"],
        appointmentId: json["appointment_id"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "id": id,
    "appointment_id": appointmentId,
  };
}
