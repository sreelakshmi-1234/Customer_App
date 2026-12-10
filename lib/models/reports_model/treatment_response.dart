import 'dart:convert';

TreatmentResponse treatmentResponseFromJson(String str) =>
    TreatmentResponse.fromJson(json.decode(str));

String treatmentResponseToJson(TreatmentResponse data) =>
    json.encode(data.toJson());

class TreatmentResponse {
  bool? success;
  String? message;
  List<Treatment>? advisedTreatments;
  List<Treatment>? currentTreatments;

  TreatmentResponse({
    this.success,
    this.message,
    this.advisedTreatments,
    this.currentTreatments,
  });

  factory TreatmentResponse.fromJson(Map<String, dynamic> json) =>
      TreatmentResponse(
        success: json["success"],
        message: json["message"],
        advisedTreatments: json["advised_treatments"] == null
            ? []
            : List<Treatment>.from(
                json["advised_treatments"]!.map((x) => Treatment.fromJson(x)),
              ),
        currentTreatments: json["current_treatments"] == null
            ? []
            : List<Treatment>.from(
                json["current_treatments"]!.map((x) => Treatment.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "advised_treatments": advisedTreatments == null
        ? []
        : List<dynamic>.from(advisedTreatments!.map((x) => x.toJson())),
    "current_treatments": currentTreatments == null
        ? []
        : List<dynamic>.from(currentTreatments!.map((x) => x.toJson())),
  };
}

class Treatment {
  int? id;
  int? userId;
  int? examinationId;
  int? doctorId;
  int? branchId;
  String? treatmentId;
  String? treatmentName;
  String? amount;
  dynamic discount;
  dynamic discountType;
  int? deleteStatus;
  String? status;
  int? followUpStatus;
  String? createdAt;
  DateTime? updatedAt;
  int? treatmentType;
  dynamic followUps;
  String? appointmentId;
  String? type;
  int? treatmentTypeId;
  String? treatmentTypeName;
  String? examinationName;
  String? toothId;
  List<DiagnosisDatum>? diagnosisData;
  String? complaintId;
  DoctorData? doctorData;
  BranchData? branchData;
  List<ChiefComplaint>? chiefComplaints;

  Treatment({
    this.id,
    this.userId,
    this.examinationId,
    this.doctorId,
    this.branchId,
    this.treatmentId,
    this.treatmentName,
    this.amount,
    this.discount,
    this.discountType,
    this.deleteStatus,
    this.status,
    this.followUpStatus,
    this.createdAt,
    this.updatedAt,
    this.treatmentType,
    this.followUps,
    this.appointmentId,
    this.type,
    this.treatmentTypeId,
    this.treatmentTypeName,
    this.examinationName,
    this.toothId,
    this.diagnosisData,
    this.complaintId,
    this.doctorData,
    this.branchData,
    this.chiefComplaints,
  });

  factory Treatment.fromJson(Map<String, dynamic> json) => Treatment(
    id: json["id"],
    userId: json["user_id"],
    examinationId: json["examination_id"],
    doctorId: json["doctor_id"],
    branchId: json["branch_id"],
    treatmentId: json["treatment_id"],
    treatmentName: json["treatment_name"],
    amount: json["amount"],
    discount: json["discount"],
    discountType: json["discount_type"],
    deleteStatus: json["delete_status"],
    status: json["status"],
    followUpStatus: json["follow_up_status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"] == null
        ? null
        : DateTime.parse(json["updated_at"]),
    treatmentType: json["treatment_type"],
    followUps: json["follow_ups"],
    appointmentId: json["appointment_id"],
    type: json["type"],
    treatmentTypeId: json["treatment_type_id"],
    treatmentTypeName: json["treatment_type_name"],
    examinationName: json["examination_name"],
    toothId: json["tooth_id"],
    diagnosisData: json["diagnosis_data"] == null
        ? []
        : List<DiagnosisDatum>.from(
            json["diagnosis_data"]!.map((x) => DiagnosisDatum.fromJson(x)),
          ),
    complaintId: json["complaint_id"],
    doctorData: json["doctor_data"] == null
        ? null
        : DoctorData.fromJson(json["doctor_data"]),
    branchData: json["branch_data"] == null
        ? null
        : BranchData.fromJson(json["branch_data"]),
    chiefComplaints: json["chief_complaints"] == null
        ? []
        : List<ChiefComplaint>.from(
            json["chief_complaints"]!.map((x) => ChiefComplaint.fromJson(x)),
          ),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "user_id": userId,
    "examination_id": examinationId,
    "doctor_id": doctorId,
    "branch_id": branchId,
    "treatment_id": treatmentId,
    "treatment_name": treatmentName,
    "amount": amount,
    "discount": discount,
    "discount_type": discountType,
    "delete_status": deleteStatus,
    "status": status,
    "follow_up_status": followUpStatus,
    "created_at": createdAt,
    "updated_at": updatedAt?.toIso8601String(),
    "treatment_type": treatmentType,
    "follow_ups": followUps,
    "appointment_id": appointmentId,
    "type": type,
    "treatment_type_id": treatmentTypeId,
    "treatment_type_name": treatmentTypeName,
    "examination_name": examinationName,
    "tooth_id": toothId,
    "diagnosis_data": diagnosisData == null
        ? []
        : List<dynamic>.from(diagnosisData!.map((x) => x.toJson())),
    "complaint_id": complaintId,
    "doctor_data": doctorData?.toJson(),
    "branch_data": branchData?.toJson(),
    "chief_complaints": chiefComplaints == null
        ? []
        : List<dynamic>.from(chiefComplaints!.map((x) => x.toJson())),
  };
}

class BranchData {
  int? clinicId;
  String? clinicName;
  String? clinicLogo;
  String? clinicCity;
  String? clinicState;
  String? clinicCountry;
  String? clinicEmail;
  String? clinicPhoneNumber;
  String? personName;

  BranchData({
    this.clinicId,
    this.clinicName,
    this.clinicLogo,
    this.clinicCity,
    this.clinicState,
    this.clinicCountry,
    this.clinicEmail,
    this.clinicPhoneNumber,
    this.personName,
  });

  factory BranchData.fromJson(Map<String, dynamic> json) => BranchData(
    clinicId: json["clinic_id"],
    clinicName: json["clinic_name"],
    clinicLogo: json["clinic_logo"],
    clinicCity: json["clinic_city"],
    clinicState: json["clinic_state"],
    clinicCountry: json["clinic_country"],
    clinicEmail: json["clinic_email"],
    clinicPhoneNumber: json["clinic_phone_number"],
    personName: json["person_name"],
  );

  Map<String, dynamic> toJson() => {
    "clinic_id": clinicId,
    "clinic_name": clinicName,
    "clinic_logo": clinicLogo,
    "clinic_city": clinicCity,
    "clinic_state": clinicState,
    "clinic_country": clinicCountry,
    "clinic_email": clinicEmail,
    "clinic_phone_number": clinicPhoneNumber,
    "person_name": personName,
  };
}

class ChiefComplaint {
  int? id;
  String? chiefName;

  ChiefComplaint({this.id, this.chiefName});

  factory ChiefComplaint.fromJson(Map<String, dynamic> json) =>
      ChiefComplaint(id: json["id"], chiefName: json["chief_name"]);

  Map<String, dynamic> toJson() => {"id": id, "chief_name": chiefName};
}

class DiagnosisDatum {
  int? id;
  String? diagnosisName;

  DiagnosisDatum({this.id, this.diagnosisName});

  factory DiagnosisDatum.fromJson(Map<String, dynamic> json) =>
      DiagnosisDatum(id: json["id"], diagnosisName: json["diagnosis_name"]);

  Map<String, dynamic> toJson() => {"id": id, "diagnosis_name": diagnosisName};
}

class DoctorData {
  int? id;
  String? fullName;
  String? email;
  String? phoneNumber;
  String? profile;
  String? designation;
  String? regNo;
  dynamic bio;

  DoctorData({
    this.id,
    this.fullName,
    this.email,
    this.phoneNumber,
    this.profile,
    this.designation,
    this.regNo,
    this.bio,
  });

  factory DoctorData.fromJson(Map<String, dynamic> json) => DoctorData(
    id: json["id"],
    fullName: json["full_name"],
    email: json["email"],
    phoneNumber: json["phone_number"],
    profile: json["profile"],
    designation: json["designation"],
    regNo: json["reg_no"],
    bio: json["bio"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "full_name": fullName,
    "email": email,
    "phone_number": phoneNumber,
    "profile": profile,
    "designation": designation,
    "reg_no": regNo,
    "bio": bio,
  };
}
