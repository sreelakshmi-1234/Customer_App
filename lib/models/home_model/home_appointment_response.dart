import 'dart:convert';

AppointmentsResponse appointmentsResponseFromJson(String str) =>
    AppointmentsResponse.fromJson(json.decode(str));

String appointmentsResponseToJson(AppointmentsResponse data) =>
    json.encode(data.toJson());

class AppointmentsResponse {
  bool? success;
  String? message;
  List<UpcomingAppointment>? upcomingAppointments;
  List<RecentlyCompletedAppointment>? recentlyCompletedAppointments;
  List<ActiveMedication>? activeMedications;

  AppointmentsResponse({
    this.success,
    this.message,
    this.upcomingAppointments,
    this.recentlyCompletedAppointments,
    this.activeMedications,
  });

  factory AppointmentsResponse.fromJson(Map<String, dynamic> json) =>
      AppointmentsResponse(
        success: json["success"],
        message: json["message"],
        upcomingAppointments: json["upcoming_appointments"] == null
            ? []
            : List<UpcomingAppointment>.from(
                json["upcoming_appointments"]!.map(
                  (x) => UpcomingAppointment.fromJson(x),
                ),
              ),
        recentlyCompletedAppointments:
            json["recently_completed_appointments"] == null
            ? []
            : List<RecentlyCompletedAppointment>.from(
                json["recently_completed_appointments"]!.map(
                  (x) => RecentlyCompletedAppointment.fromJson(x),
                ),
              ),
        activeMedications: json["active_medications"] == null
            ? []
            : List<ActiveMedication>.from(
                json["active_medications"]!.map(
                  (x) => ActiveMedication.fromJson(x),
                ),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "upcoming_appointments": upcomingAppointments == null
        ? []
        : List<dynamic>.from(upcomingAppointments!.map((x) => x.toJson())),
    "recently_completed_appointments": recentlyCompletedAppointments == null
        ? []
        : List<dynamic>.from(
            recentlyCompletedAppointments!.map((x) => x.toJson()),
          ),
    "active_medications": activeMedications == null
        ? []
        : List<dynamic>.from(activeMedications!.map((x) => x.toJson())),
  };
}

class ActiveMedication {
  int? id;
  int? treatmentId;
  String? medicationName;
  List<String>? dosageIntakeTiming;
  String? frequency;
  String? dosageQuantity;
  int? days;
  String? price;
  String? notes;
  DateTime? appointmentDate;
  ActiveMedicationDoctor? doctor;
  ActiveMedicationBranch? branch;

  ActiveMedication({
    this.id,
    this.treatmentId,
    this.medicationName,
    this.dosageIntakeTiming,
    this.frequency,
    this.dosageQuantity,
    this.days,
    this.price,
    this.notes,
    this.appointmentDate,
    this.doctor,
    this.branch,
  });

  factory ActiveMedication.fromJson(Map<String, dynamic> json) =>
      ActiveMedication(
        id: json["id"],
        treatmentId: json["treatment_id"],
        medicationName: json["medication_name"],
        dosageIntakeTiming: json["dosage_intake_timing"] == null
            ? []
            : List<String>.from(json["dosage_intake_timing"]!.map((x) => x)),
        frequency: json["frequency"],
        dosageQuantity: json["dosage_quantity"],
        days: json["days"],
        price: json["price"],
        notes: json["notes"],
        appointmentDate: json["appointment_date"] == null
            ? null
            : DateTime.parse(json["appointment_date"]),
        doctor: json["doctor"] == null
            ? null
            : ActiveMedicationDoctor.fromJson(json["doctor"]),
        branch: json["branch"] == null
            ? null
            : ActiveMedicationBranch.fromJson(json["branch"]),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "treatment_id": treatmentId,
    "medication_name": medicationName,
    "dosage_intake_timing": dosageIntakeTiming == null
        ? []
        : List<dynamic>.from(dosageIntakeTiming!.map((x) => x)),
    "frequency": frequency,
    "dosage_quantity": dosageQuantity,
    "days": days,
    "price": price,
    "notes": notes,
    "appointment_date":
        "${appointmentDate!.year.toString().padLeft(4, '0')}-${appointmentDate!.month.toString().padLeft(2, '0')}-${appointmentDate!.day.toString().padLeft(2, '0')}",
    "doctor": doctor?.toJson(),
    "branch": branch?.toJson(),
  };
}

class ActiveMedicationBranch {
  String? clinicName;
  String? clinicLocation;

  ActiveMedicationBranch({this.clinicName, this.clinicLocation});

  factory ActiveMedicationBranch.fromJson(Map<String, dynamic> json) =>
      ActiveMedicationBranch(
        clinicName: json["clinic_name"],
        clinicLocation: json["clinic_location"],
      );

  Map<String, dynamic> toJson() => {
    "clinic_name": clinicName,
    "clinic_location": clinicLocation,
  };
}

class ActiveMedicationDoctor {
  int? doctorId;
  String? doctorName;
  String? designation;

  ActiveMedicationDoctor({this.doctorId, this.doctorName, this.designation});

  factory ActiveMedicationDoctor.fromJson(Map<String, dynamic> json) =>
      ActiveMedicationDoctor(
        doctorId: json["doctor_id"],
        doctorName: json["doctor_name"],
        designation: json["designation"],
      );

  Map<String, dynamic> toJson() => {
    "doctor_id": doctorId,
    "doctor_name": doctorName,
    "designation": designation,
  };
}

class RecentlyCompletedAppointment {
  int? id;
  String? appointmentId;
  String? appointmentDate;
  String? appointmentTimeSlot;
  dynamic reasonToVisit;
  int? status;
  int? checkedInStatus;
  dynamic cancelledBy;
  RecentlyCompletedAppointmentBranch? branch;
  RecentlyCompletedAppointmentDoctor? doctor;

  RecentlyCompletedAppointment({
    this.id,
    this.appointmentId,
    this.appointmentDate,
    this.appointmentTimeSlot,
    this.reasonToVisit,
    this.status,
    this.checkedInStatus,
    this.cancelledBy,
    this.branch,
    this.doctor,
  });

  factory RecentlyCompletedAppointment.fromJson(Map<String, dynamic> json) =>
      RecentlyCompletedAppointment(
        id: json["id"],
        appointmentId: json["appointment_id"],
        appointmentDate: json["appointment_date"],
        appointmentTimeSlot: json["appointment_time_slot"],
        reasonToVisit: json["reason_to_visit"],
        status: json["status"],
        checkedInStatus: json["checked_in_status"],
        cancelledBy: json["cancelled_by"],
        branch: json["branch"] == null
            ? null
            : RecentlyCompletedAppointmentBranch.fromJson(json["branch"]),
        doctor: json["doctor"] == null
            ? null
            : RecentlyCompletedAppointmentDoctor.fromJson(json["doctor"]),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "appointment_id": appointmentId,
    "appointment_date": appointmentDate,
    "appointment_time_slot": appointmentTimeSlot,
    "reason_to_visit": reasonToVisit,
    "status": status,
    "checked_in_status": checkedInStatus,
    "cancelled_by": cancelledBy,
    "branch": branch?.toJson(),
    "doctor": doctor?.toJson(),
  };
}

class RecentlyCompletedAppointmentBranch {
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
  int? doctorsAptShow;
  DateTime? createdAt;
  DateTime? updatedAt;
  List<Image>? images;

  RecentlyCompletedAppointmentBranch({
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

  factory RecentlyCompletedAppointmentBranch.fromJson(
    Map<String, dynamic> json,
  ) => RecentlyCompletedAppointmentBranch(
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

class RecentlyCompletedAppointmentDoctor {
  int? doctorId;
  int? branchId;
  String? designation;
  String? regNo;
  dynamic bio;
  int? userId;
  String? fullName;
  String? email;
  dynamic profile;
  String? phoneNumber;
  int? roleId;
  dynamic dob;
  dynamic gender;
  dynamic alternatePhoneNumber;
  dynamic alternatePhoneNumberCountryCode;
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

  RecentlyCompletedAppointmentDoctor({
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

  factory RecentlyCompletedAppointmentDoctor.fromJson(
    Map<String, dynamic> json,
  ) => RecentlyCompletedAppointmentDoctor(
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

class UpcomingAppointment {
  int? id;
  String? appointmentId;
  String? appointmentDate;
  String? appointmentTimeSlot;
  dynamic reasonToVisit;
  int? status;
  int? checkedInStatus;
  dynamic cancelledBy;
  RecentlyCompletedAppointmentBranch? branch;

  UpcomingAppointment({
    this.id,
    this.appointmentId,
    this.appointmentDate,
    this.appointmentTimeSlot,
    this.reasonToVisit,
    this.status,
    this.checkedInStatus,
    this.cancelledBy,
    this.branch,
  });

  factory UpcomingAppointment.fromJson(Map<String, dynamic> json) =>
      UpcomingAppointment(
        id: json["id"],
        appointmentId: json["appointment_id"],
        appointmentDate: json["appointment_date"],
        appointmentTimeSlot: json["appointment_time_slot"],
        reasonToVisit: json["reason_to_visit"],
        status: json["status"],
        checkedInStatus: json["checked_in_status"],
        cancelledBy: json["cancelled_by"],
        branch: json["branch"] == null
            ? null
            : RecentlyCompletedAppointmentBranch.fromJson(json["branch"]),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "appointment_id": appointmentId,
    "appointment_date": appointmentDate,
    "appointment_time_slot": appointmentTimeSlot,
    "reason_to_visit": reasonToVisit,
    "status": status,
    "checked_in_status": checkedInStatus,
    "cancelled_by": cancelledBy,
    "branch": branch?.toJson(),
  };
}
