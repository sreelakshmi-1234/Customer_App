import 'dart:convert';

DoctorsListResponse doctorsListResponseFromJson(String str) =>
    DoctorsListResponse.fromJson(json.decode(str));

String doctorsListResponseToJson(DoctorsListResponse data) =>
    json.encode(data.toJson());

class DoctorsListResponse {
  bool? success;
  String? message;
  int? doctorsVisibleStatus;
  List<Doctor>? doctors;

  DoctorsListResponse({
    this.success,
    this.message,
    this.doctorsVisibleStatus,
    this.doctors,
  });

  factory DoctorsListResponse.fromJson(Map<String, dynamic> json) =>
      DoctorsListResponse(
        success: json["success"],
        message: json["message"],
        doctorsVisibleStatus: json["doctors_visible_status"],
        doctors: json["doctors"] == null
            ? []
            : List<Doctor>.from(
                json["doctors"]!.map((x) => Doctor.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "doctors_visible_status": doctorsVisibleStatus,
    "doctors": doctors == null
        ? []
        : List<dynamic>.from(doctors!.map((x) => x.toJson())),
  };
}

class Doctor {
  int? doctorId;
  int? userId;
  String? fullName;
  String? email;
  String? phoneNumber;
  String? designation;
  int? status;

  Doctor({
    this.doctorId,
    this.userId,
    this.fullName,
    this.email,
    this.phoneNumber,
    this.designation,
    this.status,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) => Doctor(
    doctorId: json["doctor_id"],
    userId: json["user_id"],
    fullName: json["full_name"],
    email: json["email"],
    phoneNumber: json["phone_number"],
    designation: json["designation"],
    status: json["status"],
  );

  Map<String, dynamic> toJson() => {
    "doctor_id": doctorId,
    "user_id": userId,
    "full_name": fullName,
    "email": email,
    "phone_number": phoneNumber,
    "designation": designation,
    "status": status,
  };
}
