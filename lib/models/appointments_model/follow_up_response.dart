import 'dart:convert';

FollowUpResponse followUpResponseFromJson(String str) =>
    FollowUpResponse.fromJson(json.decode(str));

String followUpResponseToJson(FollowUpResponse data) =>
    json.encode(data.toJson());

class FollowUpResponse {
  bool? success;
  String? message;
  int? hasFollowUp;
  Data? data;

  FollowUpResponse({this.success, this.message, this.hasFollowUp, this.data});

  factory FollowUpResponse.fromJson(Map<String, dynamic> json) =>
      FollowUpResponse(
        success: json["success"],
        message: json["message"],
        hasFollowUp: json["has_follow_up"],
        data: json["Data"] == null ? null : Data.fromJson(json["Data"]),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "has_follow_up": hasFollowUp,
    "Data": data?.toJson(),
  };
}

class Data {
  int? followUpId;
  String? appointmentId;
  int? followUpStatus;
  DateTime? followUpDate;

  Data({
    this.followUpId,
    this.appointmentId,
    this.followUpStatus,
    this.followUpDate,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    followUpId: json["follow_up_id"],
    appointmentId: json["appointment_id"],
    followUpStatus: json["follow_up_status"],
    followUpDate: json["follow_up_date"] == null
        ? null
        : DateTime.parse(json["follow_up_date"]),
  );

  Map<String, dynamic> toJson() => {
    "follow_up_id": followUpId,
    "appointment_id": appointmentId,
    "follow_up_status": followUpStatus,
    "follow_up_date":
        "${followUpDate!.year.toString().padLeft(4, '0')}-${followUpDate!.month.toString().padLeft(2, '0')}-${followUpDate!.day.toString().padLeft(2, '0')}",
  };
}
