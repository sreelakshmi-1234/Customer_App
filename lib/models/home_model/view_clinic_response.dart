import 'dart:convert';

ViewClinicsResponse viewClinicsResponseFromJson(String str) =>
    ViewClinicsResponse.fromJson(json.decode(str));

String viewClinicsResponseToJson(ViewClinicsResponse data) =>
    json.encode(data.toJson());

class ViewClinicsResponse {
  bool? success;
  String? message;
  Clinics? clinics;
  int? pageCount;
  List<User>? users;

  ViewClinicsResponse({
    this.success,
    this.message,
    this.clinics,
    this.pageCount,
    this.users,
  });

  factory ViewClinicsResponse.fromJson(Map<String, dynamic> json) =>
      ViewClinicsResponse(
        success: json["success"],
        message: json["message"],
        clinics: json["clinics"] == null
            ? null
            : Clinics.fromJson(json["clinics"]),
        pageCount: json["page_count"],
        users: json["users"] == null
            ? []
            : List<User>.from(json["users"]!.map((x) => User.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "clinics": clinics?.toJson(),
    "page_count": pageCount,
    "users": users == null
        ? []
        : List<dynamic>.from(users!.map((x) => x.toJson())),
  };
}

class Clinics {
  int? clinicId;
  String? clinicName;
  String? branchName;
  String? clinicLogo;
  String? clinicLocation;
  String? clinicCity;
  String? clinicDescription;
  int? doctorsVisibleStatus;
  List<ClinicImage>? clinicImages;

  Clinics({
    this.clinicId,
    this.clinicName,
    this.branchName,
    this.clinicLogo,
    this.clinicLocation,
    this.clinicCity,
    this.clinicDescription,
    this.doctorsVisibleStatus,
    this.clinicImages,
  });

  factory Clinics.fromJson(Map<String, dynamic> json) => Clinics(
    clinicId: json["clinic_id"],
    clinicName: json["clinic_name"],
    branchName: json["branch_name"],
    clinicLogo: json["clinic_logo"],
    clinicLocation: json["clinic_location"],
    clinicCity: json["clinic_city"],
    clinicDescription: json["clinic_description"],
    doctorsVisibleStatus: json["doctors_visible_status"],
    clinicImages: json["clinic_images"] == null
        ? []
        : List<ClinicImage>.from(
            json["clinic_images"]!.map((x) => ClinicImage.fromJson(x)),
          ),
  );

  Map<String, dynamic> toJson() => {
    "clinic_id": clinicId,
    "clinic_name": clinicName,
    "branch_name": branchName,
    "clinic_logo": clinicLogo,
    "clinic_location": clinicLocation,
    "clinic_city": clinicCity,
    "clinic_description": clinicDescription,
    "doctors_visible_status": doctorsVisibleStatus,
    "clinic_images": clinicImages == null
        ? []
        : List<dynamic>.from(clinicImages!.map((x) => x.toJson())),
  };
}

class ClinicImage {
  int? id;
  String? clinicImages;

  ClinicImage({this.id, this.clinicImages});

  factory ClinicImage.fromJson(Map<String, dynamic> json) =>
      ClinicImage(id: json["id"], clinicImages: json["clinic_images"]);

  Map<String, dynamic> toJson() => {"id": id, "clinic_images": clinicImages};
}

class User {
  int? recordId;
  String? role;
  int? branchId;
  int? clinicId;
  String? designation;
  String? description;
  String? clinicName;
  String? branchName;
  int? userId;
  String? fullName;
  String? email;
  String? phoneNumber;
  String? profile;
  int? status;

  User({
    this.recordId,
    this.role,
    this.branchId,
    this.clinicId,
    this.designation,
    this.description,
    this.clinicName,
    this.branchName,
    this.userId,
    this.fullName,
    this.email,
    this.phoneNumber,
    this.profile,
    this.status,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    recordId: json["record_id"],
    role: json["role"],
    branchId: json["branch_id"],
    clinicId: json["clinic_id"],
    designation: json["designation"],
    description: json["description"],
    clinicName: json["clinic_name"],
    branchName: json["branch_name"],
    userId: json["user_id"],
    fullName: json["full_name"],
    email: json["email"],
    phoneNumber: json["phone_number"],
    profile: json["profile"],
    status: json["status"],
  );

  Map<String, dynamic> toJson() => {
    "record_id": recordId,
    "role": role,
    "branch_id": branchId,
    "clinic_id": clinicId,
    "designation": designation,
    "description": description,
    "clinic_name": clinicName,
    "branch_name": branchName,
    "user_id": userId,
    "full_name": fullName,
    "email": email,
    "phone_number": phoneNumber,
    "profile": profile,
    "status": status,
  };
}
