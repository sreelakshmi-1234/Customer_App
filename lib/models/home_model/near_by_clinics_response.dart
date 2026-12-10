import 'dart:convert';

NearByClinicsResponse nearByClinicsResponseFromJson(String str) =>
    NearByClinicsResponse.fromJson(json.decode(str));

String nearByClinicsResponseToJson(NearByClinicsResponse data) =>
    json.encode(data.toJson());

class NearByClinicsResponse {
  bool? success;
  String? message;
  List<Clinic>? clinics;

  NearByClinicsResponse({this.success, this.message, this.clinics});

  factory NearByClinicsResponse.fromJson(Map<String, dynamic> json) =>
      NearByClinicsResponse(
        success: json["success"],
        message: json["message"],
        clinics: json["clinics"] == null
            ? []
            : List<Clinic>.from(
                json["clinics"]!.map((x) => Clinic.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "clinics": clinics == null
        ? []
        : List<dynamic>.from(clinics!.map((x) => x.toJson())),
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
  String? letterHead;
  int? medicationBillingStatus;
  int? createdBy;
  int? approvedBy;
  int? status;
  int? showDoctorsForAppointment;
  int? deleteStatus;
  int? mainClinicBankAccount;
  String? rating;
  int? userRatingsTotal;
  int? doctorsAptShow;
  DateTime? createdAt;
  DateTime? updatedAt;
  double? approxDistance;
  double? distance;
  String? durationText;
  List<String>? googleTimings;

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
    this.rating,
    this.userRatingsTotal,
    this.doctorsAptShow,
    this.createdAt,
    this.updatedAt,
    this.approxDistance,
    this.distance,
    this.durationText,
    this.googleTimings,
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
    rating: json["rating"],
    userRatingsTotal: json["user_ratings_total"],
    doctorsAptShow: json["doctors_apt_show"],
    createdAt: json["created_at"] == null
        ? null
        : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null
        ? null
        : DateTime.parse(json["updated_at"]),
    approxDistance: json["approx_distance"]?.toDouble(),
    distance: json["distance"]?.toDouble(),
    durationText: json["duration_text"],
    googleTimings: json["google_timings"] == null
        ? []
        : List<String>.from(json["google_timings"]!.map((x) => x)),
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
    "approx_distance": approxDistance,
    "distance": distance,
    "duration_text": durationText,
    "google_timings": googleTimings == null
        ? []
        : List<dynamic>.from(googleTimings!.map((x) => x)),
  };
}
