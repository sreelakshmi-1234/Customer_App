import 'dart:convert';

AllAppointmentsResponse allAppointmentsResponseFromJson(String str) =>
    AllAppointmentsResponse.fromJson(json.decode(str));

String allAppointmentsResponseToJson(AllAppointmentsResponse data) =>
    json.encode(data.toJson());

class AllAppointmentsResponse {
  bool? success;
  String? message;
  int? pageCount;
  List<AllData>? data;

  AllAppointmentsResponse({
    this.success,
    this.message,
    this.pageCount,
    this.data,
  });

  factory AllAppointmentsResponse.fromJson(Map<String, dynamic> json) =>
      AllAppointmentsResponse(
        success: json["success"],
        message: json["message"],
        pageCount: json["page_count"],
        data: json["data"] == null
            ? []
            : List<AllData>.from(json["data"]!.map((x) => AllData.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "page_count": pageCount,
    "data": data == null
        ? []
        : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class AllData {
  AppointmentDetails? appointmentDetails;
  List<User>? user;
  List<Doctor?>? doctor;
  List<Branch>? branch;
  List<MedicalHistory>? medicalHistory;

  AllData({
    this.appointmentDetails,
    this.user,
    this.doctor,
    this.branch,
    this.medicalHistory,
  });

  factory AllData.fromJson(Map<String, dynamic> json) => AllData(
    appointmentDetails: json["appointmentDetails"] == null
        ? null
        : AppointmentDetails.fromJson(json["appointmentDetails"]),
    user: json["user"] == null
        ? []
        : List<User>.from(json["user"]!.map((x) => User.fromJson(x))),
    doctor: json["doctor"] == null
        ? []
        : List<Doctor?>.from(
            json["doctor"]!.map((x) => x == null ? null : Doctor.fromJson(x)),
          ),
    branch: json["branch"] == null
        ? []
        : List<Branch>.from(json["branch"]!.map((x) => Branch.fromJson(x))),
    medicalHistory: json["MedicalHistory"] == null
        ? []
        : List<MedicalHistory>.from(
            json["MedicalHistory"]!.map((x) => MedicalHistory.fromJson(x)),
          ),
  );

  Map<String, dynamic> toJson() => {
    "appointmentDetails": appointmentDetails?.toJson(),
    "user": user == null
        ? []
        : List<dynamic>.from(user!.map((x) => x.toJson())),
    "doctor": doctor == null
        ? []
        : List<dynamic>.from(doctor!.map((x) => x?.toJson())),
    "branch": branch == null
        ? []
        : List<dynamic>.from(branch!.map((x) => x.toJson())),
    "MedicalHistory": medicalHistory == null
        ? []
        : List<dynamic>.from(medicalHistory!.map((x) => x.toJson())),
  };
}

class AppointmentDetails {
  int? id;
  String? appointmentId;
  int? branchId;
  String? appointmentDate;
  String? appointmentTimeSlot;
  String? appointmentType;
  dynamic reasonToVisit;
  int? checkedInStatus;
  int? followUpStatus;
  int? editStatus;
  String? clinicName;
  String? branchName;

  AppointmentDetails({
    this.id,
    this.appointmentId,
    this.branchId,
    this.appointmentDate,
    this.appointmentTimeSlot,
    this.appointmentType,
    this.reasonToVisit,
    this.checkedInStatus,
    this.followUpStatus,
    this.editStatus,
    this.clinicName,
    this.branchName,
  });

  factory AppointmentDetails.fromJson(Map<String, dynamic> json) =>
      AppointmentDetails(
        id: json["id"],
        appointmentId: json["appointment_id"],
        branchId: json["branch_id"],
        appointmentDate: json["appointment_date"],
        appointmentTimeSlot: json["appointment_time_slot"],
        appointmentType: json["appointment_type"],
        reasonToVisit: json["reason_to_visit"],
        checkedInStatus: json["checked_in_status"],
        followUpStatus: json["follow_up_status"],
        editStatus: json["edit_status"],
        clinicName: json["clinic_name"],
        branchName: json["branch_name"],
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "appointment_id": appointmentId,
    "branch_id": branchId,
    "appointment_date": appointmentDate,
    "appointment_time_slot": appointmentTimeSlot,
    "appointment_type": appointmentType,
    "reason_to_visit": reasonToVisit,
    "checked_in_status": checkedInStatus,
    "follow_up_status": followUpStatus,
    "edit_status": editStatus,
    "clinic_name": clinicName,
    "branch_name": branchName,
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
  String? letterHead;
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
  String? name;

  MedicalHistory({this.id, this.name});

  factory MedicalHistory.fromJson(Map<String, dynamic> json) =>
      MedicalHistory(id: json["id"], name: json["name"]);

  Map<String, dynamic> toJson() => {"id": id, "name": name};
}

class User {
  int? id;
  int? roleId;
  String? fullName;
  String? email;
  String? dob;
  String? gender;
  String? phoneNumber;
  String? relation;
  dynamic alternatePhoneNumber;
  String? alternatePhoneNumberCountryCode;
  dynamic occupation;
  String? originCountry;
  String? country;
  dynamic state;
  dynamic address;
  dynamic permenantAddress;
  String? profile;
  dynamic bio;
  int? status;
  int? deleteStatus;
  int? isNri;
  dynamic bloodGroup;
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
