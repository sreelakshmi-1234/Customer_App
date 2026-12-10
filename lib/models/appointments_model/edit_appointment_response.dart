import 'dart:convert';

EditBookAppointmentResponse editBookAppointmentResponseFromJson(String str) =>
    EditBookAppointmentResponse.fromJson(json.decode(str));

String editBookAppointmentResponseToJson(EditBookAppointmentResponse data) =>
    json.encode(data.toJson());

class EditBookAppointmentResponse {
  bool? success;
  String? message;
  Data? data;

  EditBookAppointmentResponse({this.success, this.message, this.data});

  factory EditBookAppointmentResponse.fromJson(Map<String, dynamic> json) =>
      EditBookAppointmentResponse(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": data?.toJson(),
  };
}

class Data {
  int? id;
  String? appointmentId;
  DateTime? appointmentDate;
  String? appointmentTimeSlot;
  String? appointmentType;
  String? patientType;
  dynamic reasonToVisit;
  dynamic treatment;
  int? status;
  int? checkedInStatus;
  List<dynamic>? chiefComplaints;
  List<MedicalHistory>? medicalHistory;
  dynamic otherChiefComplaints;
  dynamic otherMedicalHistory;
  User? user;
  Doctor? doctor;
  Branch? branch;

  Data({
    this.id,
    this.appointmentId,
    this.appointmentDate,
    this.appointmentTimeSlot,
    this.appointmentType,
    this.patientType,
    this.reasonToVisit,
    this.treatment,
    this.status,
    this.checkedInStatus,
    this.chiefComplaints,
    this.medicalHistory,
    this.otherChiefComplaints,
    this.otherMedicalHistory,
    this.user,
    this.doctor,
    this.branch,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    id: json["id"],
    appointmentId: json["appointment_id"],
    appointmentDate: json["appointment_date"] == null
        ? null
        : DateTime.parse(json["appointment_date"]),
    appointmentTimeSlot: json["appointment_time_slot"],
    appointmentType: json["appointment_type"],
    patientType: json["patient_type"],
    reasonToVisit: json["reason_to_visit"],
    treatment: json["treatment"],
    status: json["status"],
    checkedInStatus: json["checked_in_status"],
    chiefComplaints: json["chief_complaints"] == null
        ? []
        : List<dynamic>.from(json["chief_complaints"]!.map((x) => x)),
    medicalHistory: json["medical_history"] == null
        ? []
        : List<MedicalHistory>.from(
            json["medical_history"]!.map((x) => MedicalHistory.fromJson(x)),
          ),
    otherChiefComplaints: json["other_chief_complaints"],
    otherMedicalHistory: json["other_medical_history"],
    user: json["user"] == null ? null : User.fromJson(json["user"]),
    doctor: json["doctor"] == null ? null : Doctor.fromJson(json["doctor"]),
    branch: json["branch"] == null ? null : Branch.fromJson(json["branch"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "appointment_id": appointmentId,
    "appointment_date":
        "${appointmentDate!.year.toString().padLeft(4, '0')}-${appointmentDate!.month.toString().padLeft(2, '0')}-${appointmentDate!.day.toString().padLeft(2, '0')}",
    "appointment_time_slot": appointmentTimeSlot,
    "appointment_type": appointmentType,
    "patient_type": patientType,
    "reason_to_visit": reasonToVisit,
    "treatment": treatment,
    "status": status,
    "checked_in_status": checkedInStatus,
    "chief_complaints": chiefComplaints == null
        ? []
        : List<dynamic>.from(chiefComplaints!.map((x) => x)),
    "medical_history": medicalHistory == null
        ? []
        : List<dynamic>.from(medicalHistory!.map((x) => x.toJson())),
    "other_chief_complaints": otherChiefComplaints,
    "other_medical_history": otherMedicalHistory,
    "user": user?.toJson(),
    "doctor": doctor?.toJson(),
    "branch": branch?.toJson(),
  };
}

class Branch {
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
  String? rating;
  int? userRatingsTotal;
  int? doctorsAptShow;
  DateTime? createdAt;
  DateTime? updatedAt;
  List<Image>? images;

  Branch({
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
    this.rating,
    this.userRatingsTotal,
    this.doctorsAptShow,
    this.createdAt,
    this.updatedAt,
    this.images,
  });

  factory Branch.fromJson(Map<String, dynamic> json) => Branch(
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
    rating: json["rating"],
    userRatingsTotal: json["user_ratings_total"],
    doctorsAptShow: json["doctors_apt_show"],
    createdAt: json["created_at"] == null
        ? null
        : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null
        ? null
        : DateTime.parse(json["updated_at"]),
    images: json["images"] == null
        ? []
        : List<Image>.from(json["images"]!.map((x) => Image.fromJson(x))),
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
    "rating": rating,
    "user_ratings_total": userRatingsTotal,
    "doctors_apt_show": doctorsAptShow,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "images": images == null
        ? []
        : List<dynamic>.from(images!.map((x) => x.toJson())),
  };
}

class Image {
  int? id;
  String? clinicImages;

  Image({this.id, this.clinicImages});

  factory Image.fromJson(Map<String, dynamic> json) =>
      Image(id: json["id"], clinicImages: json["clinic_images"]);

  Map<String, dynamic> toJson() => {"id": id, "clinic_images": clinicImages};
}

class Doctor {
  int? doctorId;
  int? branchId;
  String? designation;
  String? regNo;
  dynamic bio;
  int? userId;
  String? fullName;
  String? email;
  String? profile;
  String? phoneNumber;
  int? roleId;
  dynamic dob;
  String? gender;
  dynamic alternatePhoneNumber;
  String? alternatePhoneNumberCountryCode;
  dynamic occupation;
  dynamic originCountry;
  dynamic country;
  dynamic state;
  dynamic address;
  int? status;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? clinicId;
  String? clinicName;

  Doctor({
    this.doctorId,
    this.branchId,
    this.designation,
    this.regNo,
    this.bio,
    this.userId,
    this.fullName,
    this.email,
    this.profile,
    this.phoneNumber,
    this.roleId,
    this.dob,
    this.gender,
    this.alternatePhoneNumber,
    this.alternatePhoneNumberCountryCode,
    this.occupation,
    this.originCountry,
    this.country,
    this.state,
    this.address,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.clinicId,
    this.clinicName,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) => Doctor(
    doctorId: json["doctor_id"],
    branchId: json["branch_id"],
    designation: json["designation"],
    regNo: json["reg_no"],
    bio: json["bio"],
    userId: json["user_id"],
    fullName: json["full_name"],
    email: json["email"],
    profile: json["profile"],
    phoneNumber: json["phone_number"],
    roleId: json["role_id"],
    dob: json["dob"],
    gender: json["gender"],
    alternatePhoneNumber: json["alternate_phone_number"],
    alternatePhoneNumberCountryCode:
        json["alternate_phone_number_country_code"],
    occupation: json["occupation"],
    originCountry: json["origin_country"],
    country: json["country"],
    state: json["state"],
    address: json["address"],
    status: json["status"],
    createdAt: json["created_at"] == null
        ? null
        : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null
        ? null
        : DateTime.parse(json["updated_at"]),
    clinicId: json["clinic_id"],
    clinicName: json["clinic_name"],
  );

  Map<String, dynamic> toJson() => {
    "doctor_id": doctorId,
    "branch_id": branchId,
    "designation": designation,
    "reg_no": regNo,
    "bio": bio,
    "user_id": userId,
    "full_name": fullName,
    "email": email,
    "profile": profile,
    "phone_number": phoneNumber,
    "role_id": roleId,
    "dob": dob,
    "gender": gender,
    "alternate_phone_number": alternatePhoneNumber,
    "alternate_phone_number_country_code": alternatePhoneNumberCountryCode,
    "occupation": occupation,
    "origin_country": originCountry,
    "country": country,
    "state": state,
    "address": address,
    "status": status,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "clinic_id": clinicId,
    "clinic_name": clinicName,
  };
}

class MedicalHistory {
  int? id;
  int? umhId;
  String? name;

  MedicalHistory({this.id, this.umhId, this.name});

  factory MedicalHistory.fromJson(Map<String, dynamic> json) =>
      MedicalHistory(id: json["id"], umhId: json["umh_id"], name: json["name"]);

  Map<String, dynamic> toJson() => {"id": id, "umh_id": umhId, "name": name};
}

class User {
  int? id;
  int? roleId;
  String? fullName;
  String? email;
  String? dob;
  String? gender;
  String? phoneNumber;
  dynamic relation;
  String? alternatePhoneNumber;
  String? alternatePhoneNumberCountryCode;
  String? occupation;
  String? originCountry;
  String? country;
  String? state;
  String? address;
  dynamic permenantAddress;
  String? profile;
  dynamic bio;
  int? status;
  int? deleteStatus;
  int? isNri;
  String? bloodGroup;
  DateTime? createdAt;
  DateTime? updatedAt;
  dynamic age;

  User({
    this.id,
    this.roleId,
    this.fullName,
    this.email,
    this.dob,
    this.gender,
    this.phoneNumber,
    this.relation,
    this.alternatePhoneNumber,
    this.alternatePhoneNumberCountryCode,
    this.occupation,
    this.originCountry,
    this.country,
    this.state,
    this.address,
    this.permenantAddress,
    this.profile,
    this.bio,
    this.status,
    this.deleteStatus,
    this.isNri,
    this.bloodGroup,
    this.createdAt,
    this.updatedAt,
    this.age,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json["id"],
    roleId: json["role_id"],
    fullName: json["full_name"],
    email: json["email"],
    dob: json["dob"],
    gender: json["gender"],
    phoneNumber: json["phone_number"],
    relation: json["relation"],
    alternatePhoneNumber: json["alternate_phone_number"],
    alternatePhoneNumberCountryCode:
        json["alternate_phone_number_country_code"],
    occupation: json["occupation"],
    originCountry: json["origin_country"],
    country: json["country"],
    state: json["state"],
    address: json["address"],
    permenantAddress: json["permenant_address"],
    profile: json["profile"],
    bio: json["bio"],
    status: json["status"],
    deleteStatus: json["delete_status"],
    isNri: json["is_nri"],
    bloodGroup: json["blood_group"],
    createdAt: json["created_at"] == null
        ? null
        : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null
        ? null
        : DateTime.parse(json["updated_at"]),
    age: json["age"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "role_id": roleId,
    "full_name": fullName,
    "email": email,
    "dob": dob,
    "gender": gender,
    "phone_number": phoneNumber,
    "relation": relation,
    "alternate_phone_number": alternatePhoneNumber,
    "alternate_phone_number_country_code": alternatePhoneNumberCountryCode,
    "occupation": occupation,
    "origin_country": originCountry,
    "country": country,
    "state": state,
    "address": address,
    "permenant_address": permenantAddress,
    "profile": profile,
    "bio": bio,
    "status": status,
    "delete_status": deleteStatus,
    "is_nri": isNri,
    "blood_group": bloodGroup,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "age": age,
  };
}
