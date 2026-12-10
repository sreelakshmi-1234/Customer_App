import 'dart:convert';

ClinicSlotResponse clinicSlotResponseFromJson(String str) =>
    ClinicSlotResponse.fromJson(json.decode(str));

String clinicSlotResponseToJson(ClinicSlotResponse data) =>
    json.encode(data.toJson());

class ClinicSlotResponse {
  bool? success;
  String? message;
  int? doctorsVisibleStatus;
  ClinicSlotDuration? clinicSlotDuration;
  List<Schedule>? schedule;

  ClinicSlotResponse({
    this.success,
    this.message,
    this.doctorsVisibleStatus,
    this.clinicSlotDuration,
    this.schedule,
  });

  factory ClinicSlotResponse.fromJson(Map<String, dynamic> json) =>
      ClinicSlotResponse(
        success: json["success"],
        message: json["message"],
        doctorsVisibleStatus: json["doctors_visible_status"],
        clinicSlotDuration: json["clinic_slot_duration"] == null
            ? null
            : ClinicSlotDuration.fromJson(json["clinic_slot_duration"]),
        schedule: json["schedule"] == null
            ? []
            : List<Schedule>.from(
                json["schedule"]!.map((x) => Schedule.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "doctors_visible_status": doctorsVisibleStatus,
    "clinic_slot_duration": clinicSlotDuration?.toJson(),
    "schedule": schedule == null
        ? []
        : List<dynamic>.from(schedule!.map((x) => x.toJson())),
  };
}

class ClinicSlotDuration {
  int? id;
  int? clinicId;
  dynamic description;
  int? durationTime;
  DateTime? createdAt;
  DateTime? updatedAt;

  ClinicSlotDuration({
    this.id,
    this.clinicId,
    this.description,
    this.durationTime,
    this.createdAt,
    this.updatedAt,
  });

  factory ClinicSlotDuration.fromJson(Map<String, dynamic> json) =>
      ClinicSlotDuration(
        id: json["id"],
        clinicId: json["clinic_id"],
        description: json["description"],
        durationTime: json["duration_time"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "clinic_id": clinicId,
    "description": description,
    "duration_time": durationTime,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };
}

class Schedule {
  int? id;
  int? clinicId;
  String? weekName;
  String? startTime;
  String? endTime;
  dynamic breakStartTime;
  dynamic breakEndTime;
  int? status;
  DateTime? createdAt;
  DateTime? updatedAt;
  dynamic userId;
  List<Break>? breaks;
  List<String>? slots;

  Schedule({
    this.id,
    this.clinicId,
    this.weekName,
    this.startTime,
    this.endTime,
    this.breakStartTime,
    this.breakEndTime,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.userId,
    this.breaks,
    this.slots,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) => Schedule(
    id: json["id"],
    clinicId: json["clinic_id"],
    weekName: json["week_name"],
    startTime: json["start_time"],
    endTime: json["end_time"],
    breakStartTime: json["break_start_time"],
    breakEndTime: json["break_end_time"],
    status: json["status"],
    createdAt: json["created_at"] == null
        ? null
        : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null
        ? null
        : DateTime.parse(json["updated_at"]),
    userId: json["user_id"],
    breaks: json["breaks"] == null
        ? []
        : List<Break>.from(json["breaks"]!.map((x) => Break.fromJson(x))),
    slots: json["slots"] == null
        ? []
        : List<String>.from(json["slots"]!.map((x) => x)),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "clinic_id": clinicId,
    "week_name": weekName,
    "start_time": startTime,
    "end_time": endTime,
    "break_start_time": breakStartTime,
    "break_end_time": breakEndTime,
    "status": status,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "user_id": userId,
    "breaks": breaks == null
        ? []
        : List<dynamic>.from(breaks!.map((x) => x.toJson())),
    "slots": slots == null ? [] : List<dynamic>.from(slots!.map((x) => x)),
  };
}

class Break {
  dynamic startTime;
  dynamic endTime;

  Break({this.startTime, this.endTime});

  factory Break.fromJson(Map<String, dynamic> json) =>
      Break(startTime: json["start_time"], endTime: json["end_time"]);

  Map<String, dynamic> toJson() => {
    "start_time": startTime,
    "end_time": endTime,
  };
}
