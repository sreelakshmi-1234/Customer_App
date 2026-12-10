import 'dart:convert';

DashBoardResponse dashBoardResponseFromJson(String str) =>
    DashBoardResponse.fromJson(json.decode(str));

String dashBoardResponseToJson(DashBoardResponse data) =>
    json.encode(data.toJson());

class DashBoardResponse {
  bool? success;
  String? message;
  int? treatmentCount;
  int? upcomingAppointments;
  int? medicationCount;
  int? pendingBills;

  DashBoardResponse({
    this.success,
    this.message,
    this.treatmentCount,
    this.upcomingAppointments,
    this.medicationCount,
    this.pendingBills,
  });

  factory DashBoardResponse.fromJson(Map<String, dynamic> json) =>
      DashBoardResponse(
        success: json["success"],
        message: json["message"],
        treatmentCount: json["treatment_count"],
        upcomingAppointments: json["upcoming_appointments"],
        medicationCount: json["medication_count"],
        pendingBills: json["pending_bills"],
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "treatment_count": treatmentCount,
    "upcoming_appointments": upcomingAppointments,
    "medication_count": medicationCount,
    "pending_bills": pendingBills,
  };
}

class MedicalHistory {
  int? id;
  int? umhId;
  String? name;
  int? severityStatus;
  int? status;
  int? deleteStatus;
  DateTime? createdAt;
  DateTime? updatedAt;

  MedicalHistory({
    this.id,
    this.umhId,
    this.name,
    this.status,
    this.severityStatus,
    this.deleteStatus,
    this.createdAt,
    this.updatedAt,
  });

  factory MedicalHistory.fromJson(Map<String, dynamic> json) => MedicalHistory(
    id: json["id"],
    umhId: json["umh_id"],
    name: json["name"],
    status: json["status"],
    severityStatus: json["severity_status"],
    deleteStatus: json["delete_status"],
    createdAt: json["created_at"] == null
        ? null
        : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null
        ? null
        : DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "umh_id": umhId,
    "name": name,
    "status": status,
    "severity_status": severityStatus,
    "delete_status": deleteStatus,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };
}
