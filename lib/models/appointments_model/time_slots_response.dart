import 'dart:convert';

TimeSlotsResponse timeSlotsResponseFromJson(String str) =>
    TimeSlotsResponse.fromJson(json.decode(str));

String timeSlotsResponseToJson(TimeSlotsResponse data) =>
    json.encode(data.toJson());

class TimeSlotsResponse {
  bool? success;
  String? message;
  DoctorSlotDuration? doctorSlotDuration;
  List<Schedule>? schedule;

  TimeSlotsResponse({
    this.success,
    this.message,
    this.doctorSlotDuration,
    this.schedule,
  });

  factory TimeSlotsResponse.fromJson(Map<String, dynamic> json) =>
      TimeSlotsResponse(
        success: json["success"],
        message: json["message"],
        doctorSlotDuration: json["doctor_slot_duration"] == null
            ? null
            : DoctorSlotDuration.fromJson(json["doctor_slot_duration"]),
        schedule: json["schedule"] == null
            ? []
            : List<Schedule>.from(
                json["schedule"]!.map((x) => Schedule.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "doctor_slot_duration": doctorSlotDuration?.toJson(),
    "schedule": schedule == null
        ? []
        : List<dynamic>.from(schedule!.map((x) => x.toJson())),
  };
}

class DoctorSlotDuration {
  int? id;
  int? clinicId;
  int? branchId;
  int? doctorId;
  dynamic description;
  int? durationTime;
  DateTime? createdAt;
  DateTime? updatedAt;

  DoctorSlotDuration({
    this.id,
    this.clinicId,
    this.branchId,
    this.doctorId,
    this.description,
    this.durationTime,
    this.createdAt,
    this.updatedAt,
  });

  factory DoctorSlotDuration.fromJson(Map<String, dynamic> json) =>
      DoctorSlotDuration(
        id: json["id"],
        clinicId: json["clinic_id"],
        branchId: json["branch_id"],
        doctorId: json["doctor_id"],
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
    "branch_id": branchId,
    "doctor_id": doctorId,
    "description": description,
    "duration_time": durationTime,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };
}

class Schedule {
  int? id;
  String? doctorId;
  int? clinicId;
  int? branchId;
  String? weekName;
  String? startTime;
  String? endTime;
  int? status;
  DateTime? createdAt;
  DateTime? updatedAt;
  dynamic userId;
  String? breakStartTime;
  String? breakEndTime;
  List<Break>? breaks;
  List<String>? slots;

  Schedule({
    this.id,
    this.doctorId,
    this.clinicId,
    this.branchId,
    this.weekName,
    this.startTime,
    this.endTime,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.userId,
    this.breakStartTime,
    this.breakEndTime,
    this.breaks,
    this.slots,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) => Schedule(
    id: json["id"],
    doctorId: json["doctor_id"],
    clinicId: json["clinic_id"],
    branchId: json["branch_id"],
    weekName: json["week_name"],
    startTime: json["start_time"],
    endTime: json["end_time"],
    status: json["status"],
    createdAt: json["created_at"] == null
        ? null
        : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null
        ? null
        : DateTime.parse(json["updated_at"]),
    userId: json["user_id"],
    breakStartTime: json["break_start_time"],
    breakEndTime: json["break_end_time"],
    breaks: json["breaks"] == null
        ? []
        : List<Break>.from(json["breaks"]!.map((x) => Break.fromJson(x))),
    slots: json["slots"] == null
        ? []
        : List<String>.from(json["slots"]!.map((x) => x)),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "doctor_id": doctorId,
    "clinic_id": clinicId,
    "branch_id": branchId,
    "week_name": weekName,
    "start_time": startTime,
    "end_time": endTime,
    "status": status,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "user_id": userId,
    "break_start_time": breakStartTime,
    "break_end_time": breakEndTime,
    "breaks": breaks == null
        ? []
        : List<dynamic>.from(breaks!.map((x) => x.toJson())),
    "slots": slots == null ? [] : List<dynamic>.from(slots!.map((x) => x)),
  };
}

class Break {
  String? startTime;
  String? endTime;

  Break({this.startTime, this.endTime});

  factory Break.fromJson(Map<String, dynamic> json) =>
      Break(startTime: json["start_time"], endTime: json["end_time"]);

  Map<String, dynamic> toJson() => {
    "start_time": startTime,
    "end_time": endTime,
  };
}
