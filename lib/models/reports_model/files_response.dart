import 'dart:convert';

FilesResponse filesResponseFromJson(String str) =>
    FilesResponse.fromJson(json.decode(str));

String filesResponseToJson(FilesResponse data) => json.encode(data.toJson());

class FilesResponse {
  bool? success;
  String? message;
  List<FilesData>? data;

  FilesResponse({this.success, this.message, this.data});

  factory FilesResponse.fromJson(Map<String, dynamic> json) => FilesResponse(
    success: json["success"],
    message: json["message"],
    data: json["data"] == null
        ? []
        : List<FilesData>.from(json["data"]!.map((x) => FilesData.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": data == null
        ? []
        : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class FilesData {
  int? id;
  int? uploadedBy;
  int? uploadedByRoleId;
  int? userId;
  int? clinicId;
  int? branchId;
  String? fileType;
  String? filePath;
  int? deleteStatus;
  int? visibility;
  String? createdAt;
  DateTime? updatedAt;
  int? doctorId;
  String? title;
  double? fileSize;
  int? appointmentId;
  String? aptId;
  int? viewStatus;
  User? user;
  Clinic? clinic;
  Doctor? doctor;

  FilesData({
    this.id,
    this.uploadedBy,
    this.uploadedByRoleId,
    this.userId,
    this.clinicId,
    this.branchId,
    this.fileType,
    this.filePath,
    this.deleteStatus,
    this.visibility,
    this.createdAt,
    this.updatedAt,
    this.doctorId,
    this.title,
    this.fileSize,
    this.appointmentId,
    this.aptId,
    this.viewStatus,
    this.user,
    this.clinic,
    this.doctor,
  });

  factory FilesData.fromJson(Map<String, dynamic> json) => FilesData(
    id: json["id"],
    uploadedBy: json["uploaded_by"],
    uploadedByRoleId: json["uploaded_by_role_id"],
    userId: json["user_id"],
    clinicId: json["clinic_id"],
    branchId: json["branch_id"],
    fileType: json["file_type"],
    filePath: json["file_path"],
    deleteStatus: json["delete_status"],
    visibility: json["visibility"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"] == null
        ? null
        : DateTime.parse(json["updated_at"]),
    doctorId: json["doctor_id"],
    title: json["title"],
    fileSize: json["file_size"]?.toDouble(),
    appointmentId: json["appointment_id"],
    aptId: json["apt_id"],
    viewStatus: json["view_status"],
    user: json["user"] == null ? null : User.fromJson(json["user"]),
    clinic: json["clinic"] == null ? null : Clinic.fromJson(json["clinic"]),
    doctor: json["doctor"] == null ? null : Doctor.fromJson(json["doctor"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "uploaded_by": uploadedBy,
    "uploaded_by_role_id": uploadedByRoleId,
    "user_id": userId,
    "clinic_id": clinicId,
    "branch_id": branchId,
    "file_type": fileType,
    "file_path": filePath,
    "delete_status": deleteStatus,
    "visibility": visibility,
    "created_at": createdAt,
    "updated_at": updatedAt?.toIso8601String(),
    "doctor_id": doctorId,
    "title": title,
    "file_size": fileSize,
    "appointment_id": appointmentId,
    "apt_id": aptId,
    "view_status": viewStatus,
    "user": user?.toJson(),
    "clinic": clinic?.toJson(),
    "doctor": doctor?.toJson(),
  };
}

class Clinic {
  int? id;
  int? userId;
  String? clinicId;
  String? branchId;
  String? personName;
  String? email;
  String? phoneCountryCode;
  String? mobileNumber;
  String? clinicName;
  String? branchName;
  String? brief;
  String? clinicLocation;
  String? clinicCity;
  String? latitude;
  String? longitude;
  dynamic address;
  String? clinicState;
  String? clinicZipCode;
  String? clinicCountry;
  String? clinicTimezone;
  String? clinicLogo;
  dynamic letterHead;
  int? medicationBillingStatus;
  int? createdBy;
  dynamic approvedBy;
  int? status;
  int? showDoctorsForAppointment;
  int? deleteStatus;
  int? mainClinicBankAccount;
  int? doctorsAptShow;
  DateTime? createdAt;
  DateTime? updatedAt;

  Clinic({
    this.id,
    this.userId,
    this.clinicId,
    this.branchId,
    this.personName,
    this.email,
    this.phoneCountryCode,
    this.mobileNumber,
    this.clinicName,
    this.branchName,
    this.brief,
    this.clinicLocation,
    this.clinicCity,
    this.latitude,
    this.longitude,
    this.address,
    this.clinicState,
    this.clinicZipCode,
    this.clinicCountry,
    this.clinicTimezone,
    this.clinicLogo,
    this.letterHead,
    this.medicationBillingStatus,
    this.createdBy,
    this.approvedBy,
    this.status,
    this.showDoctorsForAppointment,
    this.deleteStatus,
    this.mainClinicBankAccount,
    this.doctorsAptShow,
    this.createdAt,
    this.updatedAt,
  });

  factory Clinic.fromJson(Map<String, dynamic> json) => Clinic(
    id: json["id"],
    userId: json["user_id"],
    clinicId: json["clinic_id"],
    branchId: json["branch_id"],
    personName: json["person_name"],
    email: json["email"],
    phoneCountryCode: json["phone_country_code"],
    mobileNumber: json["mobile_number"],
    clinicName: json["clinic_name"],
    branchName: json["branch_name"],
    brief: json["brief"],
    clinicLocation: json["clinic_location"],
    clinicCity: json["clinic_city"],
    latitude: json["latitude"],
    longitude: json["longitude"],
    address: json["address"],
    clinicState: json["clinic_state"],
    clinicZipCode: json["clinic_zip_code"],
    clinicCountry: json["clinic_country"],
    clinicTimezone: json["clinic_timezone"],
    clinicLogo: json["clinic_logo"],
    letterHead: json["letter_head"],
    medicationBillingStatus: json["medication_billing_status"],
    createdBy: json["created_by"],
    approvedBy: json["approved_by"],
    status: json["status"],
    showDoctorsForAppointment: json["show_doctors_for_appointment"],
    deleteStatus: json["delete_status"],
    mainClinicBankAccount: json["main_clinic_bank_account"],
    doctorsAptShow: json["doctors_apt_show"],
    createdAt: json["created_at"] == null
        ? null
        : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null
        ? null
        : DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "user_id": userId,
    "clinic_id": clinicId,
    "branch_id": branchId,
    "person_name": personName,
    "email": email,
    "phone_country_code": phoneCountryCode,
    "mobile_number": mobileNumber,
    "clinic_name": clinicName,
    "branch_name": branchName,
    "brief": brief,
    "clinic_location": clinicLocation,
    "clinic_city": clinicCity,
    "latitude": latitude,
    "longitude": longitude,
    "address": address,
    "clinic_state": clinicState,
    "clinic_zip_code": clinicZipCode,
    "clinic_country": clinicCountry,
    "clinic_timezone": clinicTimezone,
    "clinic_logo": clinicLogo,
    "letter_head": letterHead,
    "medication_billing_status": medicationBillingStatus,
    "created_by": createdBy,
    "approved_by": approvedBy,
    "status": status,
    "show_doctors_for_appointment": showDoctorsForAppointment,
    "delete_status": deleteStatus,
    "main_clinic_bank_account": mainClinicBankAccount,
    "doctors_apt_show": doctorsAptShow,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };
}

class Doctor {
  int? id;
  int? userId;
  String? doctorId;
  int? clinicId;
  int? branchId;
  String? regNo;
  String? designation;
  dynamic bio;
  DateTime? createdAt;
  DateTime? updatedAt;
  User? user;

  Doctor({
    this.id,
    this.userId,
    this.doctorId,
    this.clinicId,
    this.branchId,
    this.regNo,
    this.designation,
    this.bio,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) => Doctor(
    id: json["id"],
    userId: json["user_id"],
    doctorId: json["doctor_id"],
    clinicId: json["clinic_id"],
    branchId: json["branch_id"],
    regNo: json["reg_no"],
    designation: json["designation"],
    bio: json["bio"],
    createdAt: json["created_at"] == null
        ? null
        : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null
        ? null
        : DateTime.parse(json["updated_at"]),
    user: json["user"] == null ? null : User.fromJson(json["user"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "user_id": userId,
    "doctor_id": doctorId,
    "clinic_id": clinicId,
    "branch_id": branchId,
    "reg_no": regNo,
    "designation": designation,
    "bio": bio,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "user": user?.toJson(),
  };
}

class User {
  int? id;
  int? roleId;
  String? fullName;
  String? phoneNumber;
  String? email;
  String? password;
  String? phoneCountryCode;
  String? gender;
  String? dob;
  String? alternatePhoneNumber;
  String? alternatePhoneNumberCountryCode;
  String? relation;
  String? bloodGroup;
  dynamic designation;
  dynamic medicalHistory;
  String? profile;
  String? occupation;
  String? originCountry;
  String? country;
  String? state;
  String? address;
  String? permenantAddress;
  int? isNri;
  int? isADoctor;
  dynamic bio;
  String? authToken;
  int? status;
  int? firstTimeLoginStatus;
  int? deleteStatus;
  DateTime? createdAt;
  DateTime? updatedAt;

  User({
    this.id,
    this.roleId,
    this.fullName,
    this.phoneNumber,
    this.email,
    this.password,
    this.phoneCountryCode,
    this.gender,
    this.dob,
    this.alternatePhoneNumber,
    this.alternatePhoneNumberCountryCode,
    this.relation,
    this.bloodGroup,
    this.designation,
    this.medicalHistory,
    this.profile,
    this.occupation,
    this.originCountry,
    this.country,
    this.state,
    this.address,
    this.permenantAddress,
    this.isNri,
    this.isADoctor,
    this.bio,
    this.authToken,
    this.status,
    this.firstTimeLoginStatus,
    this.deleteStatus,
    this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json["id"],
    roleId: json["role_id"],
    fullName: json["full_name"],
    phoneNumber: json["phone_number"],
    email: json["email"],
    password: json["password"],
    phoneCountryCode: json["phone_country_code"],
    gender: json["gender"],
    dob: json["dob"],
    alternatePhoneNumber: json["alternate_phone_number"],
    alternatePhoneNumberCountryCode:
        json["alternate_phone_number_country_code"],
    relation: json["relation"],
    bloodGroup: json["blood_group"],
    designation: json["designation"],
    medicalHistory: json["medical_history"],
    profile: json["profile"],
    occupation: json["occupation"],
    originCountry: json["origin_country"],
    country: json["country"],
    state: json["state"],
    address: json["address"],
    permenantAddress: json["permenant_address"],
    isNri: json["is_nri"],
    isADoctor: json["is_a_doctor"],
    bio: json["bio"],
    authToken: json["auth_token"],
    status: json["status"],
    firstTimeLoginStatus: json["first_time_login_status"],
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
    "role_id": roleId,
    "full_name": fullName,
    "phone_number": phoneNumber,
    "email": email,
    "password": password,
    "phone_country_code": phoneCountryCode,
    "gender": gender,
    "dob": dob,
    "alternate_phone_number": alternatePhoneNumber,
    "alternate_phone_number_country_code": alternatePhoneNumberCountryCode,
    "relation": relation,
    "blood_group": bloodGroup,
    "designation": designation,
    "medical_history": medicalHistory,
    "profile": profile,
    "occupation": occupation,
    "origin_country": originCountry,
    "country": country,
    "state": state,
    "address": address,
    "permenant_address": permenantAddress,
    "is_nri": isNri,
    "is_a_doctor": isADoctor,
    "bio": bio,
    "auth_token": authToken,
    "status": status,
    "first_time_login_status": firstTimeLoginStatus,
    "delete_status": deleteStatus,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };
}
