import 'dart:convert';

ReportsResponse reportsResponseFromJson(String str) =>
    ReportsResponse.fromJson(json.decode(str));

String reportsResponseToJson(ReportsResponse data) =>
    json.encode(data.toJson());

class ReportsResponse {
  bool? success;
  String? message;
  List<UserExamination>? userExaminations;

  ReportsResponse({this.success, this.message, this.userExaminations});

  factory ReportsResponse.fromJson(Map<String, dynamic> json) =>
      ReportsResponse(
        success: json["success"],
        message: json["message"],
        userExaminations: json["user_examinations"] == null
            ? []
            : List<UserExamination>.from(
                json["user_examinations"]!.map(
                  (x) => UserExamination.fromJson(x),
                ),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "user_examinations": userExaminations == null
        ? []
        : List<dynamic>.from(userExaminations!.map((x) => x.toJson())),
  };
}

class UserExamination {
  int? id;
  int? userId;
  String? examinationId;
  int? doctorId;
  int? appointmentId;
  String? selectionType;
  String? aptId;
  int? diagnosisId;
  int? branchId;
  String? toothId;
  dynamic medicalHistoryId;
  String? complaintId;
  String? observation;
  int? status;
  int? deleteStatus;
  String? createdAt;
  DateTime? updatedAt;
  String? examinationName;
  dynamic medicalHistoryName;
  String? diagnosisName;
  List<UserExaminationDiagnosisDatum>? diagnosisData;
  DoctorData? doctorData;
  BranchData? branchData;
  List<ComplaintDatum>? complaintData;

  UserExamination({
    this.id,
    this.userId,
    this.examinationId,
    this.doctorId,
    this.appointmentId,
    this.selectionType,
    this.aptId,
    this.diagnosisId,
    this.branchId,
    this.toothId,
    this.medicalHistoryId,
    this.complaintId,
    this.observation,
    this.status,
    this.deleteStatus,
    this.createdAt,
    this.updatedAt,
    this.examinationName,
    this.medicalHistoryName,
    this.diagnosisName,
    this.diagnosisData,
    this.doctorData,
    this.branchData,
    this.complaintData,
  });

  factory UserExamination.fromJson(Map<String, dynamic> json) =>
      UserExamination(
        id: json["id"],
        userId: json["user_id"],
        examinationId: json["examination_id"],
        doctorId: json["doctor_id"],
        appointmentId: json["appointment_id"],
        selectionType: json["selection_type"],
        aptId: json["apt_id"],
        diagnosisId: json["diagnosis_id"],
        branchId: json["branch_id"],
        toothId: json["tooth_id"],
        medicalHistoryId: json["medical_history_id"],
        complaintId: json["complaint_id"],
        observation: json["observation"],
        status: json["status"],
        deleteStatus: json["delete_status"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        examinationName: json["examination_name"],
        medicalHistoryName: json["medical_history_name"],
        diagnosisName: json["diagnosis_name"],
        diagnosisData: json["diagnosis_data"] == null
            ? []
            : List<UserExaminationDiagnosisDatum>.from(
                json["diagnosis_data"]!.map(
                  (x) => UserExaminationDiagnosisDatum.fromJson(x),
                ),
              ),
        doctorData: json["doctor_data"] == null
            ? null
            : DoctorData.fromJson(json["doctor_data"]),
        branchData: json["branch_data"] == null
            ? null
            : BranchData.fromJson(json["branch_data"]),
        complaintData: json["complaint_data"] == null
            ? []
            : List<ComplaintDatum>.from(
                json["complaint_data"]!.map((x) => ComplaintDatum.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "user_id": userId,
    "examination_id": examinationId,
    "doctor_id": doctorId,
    "appointment_id": appointmentId,
    "selection_type": selectionType,
    "apt_id": aptId,
    "diagnosis_id": diagnosisId,
    "branch_id": branchId,
    "tooth_id": toothId,
    "medical_history_id": medicalHistoryId,
    "complaint_id": complaintId,
    "observation": observation,
    "status": status,
    "delete_status": deleteStatus,
    "created_at": createdAt,
    "updated_at": updatedAt?.toIso8601String(),
    "examination_name": examinationName,
    "medical_history_name": medicalHistoryName,
    "diagnosis_name": diagnosisName,
    "diagnosis_data": diagnosisData == null
        ? []
        : List<dynamic>.from(diagnosisData!.map((x) => x.toJson())),
    "doctor_data": doctorData?.toJson(),
    "branch_data": branchData?.toJson(),
    "complaint_data": complaintData == null
        ? []
        : List<dynamic>.from(complaintData!.map((x) => x.toJson())),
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

class ComplaintDatum {
  int? id;
  String? chiefName;

  ComplaintDatum({this.id, this.chiefName});

  factory ComplaintDatum.fromJson(Map<String, dynamic> json) =>
      ComplaintDatum(id: json["id"], chiefName: json["chief_name"]);

  Map<String, dynamic> toJson() => {"id": id, "chief_name": chiefName};
}

class UserExaminationDiagnosisDatum {
  List<int>? toothId;
  List<int>? diagnosisId;
  List<DiagnosisDatumDiagnosisDatum>? diagnosisData;

  UserExaminationDiagnosisDatum({
    this.toothId,
    this.diagnosisId,
    this.diagnosisData,
  });

  factory UserExaminationDiagnosisDatum.fromJson(Map<String, dynamic> json) =>
      UserExaminationDiagnosisDatum(
        toothId: json["tooth_id"] == null
            ? []
            : List<int>.from(json["tooth_id"]!.map((x) => x)),
        diagnosisId: json["diagnosis_id"] == null
            ? []
            : List<int>.from(json["diagnosis_id"]!.map((x) => x)),
        diagnosisData: json["diagnosis_data"] == null
            ? []
            : List<DiagnosisDatumDiagnosisDatum>.from(
                json["diagnosis_data"]!.map(
                  (x) => DiagnosisDatumDiagnosisDatum.fromJson(x),
                ),
              ),
      );

  Map<String, dynamic> toJson() => {
    "tooth_id": toothId == null
        ? []
        : List<dynamic>.from(toothId!.map((x) => x)),
    "diagnosis_id": diagnosisId == null
        ? []
        : List<dynamic>.from(diagnosisId!.map((x) => x)),
    "diagnosis_data": diagnosisData == null
        ? []
        : List<dynamic>.from(diagnosisData!.map((x) => x.toJson())),
  };
}

class DiagnosisDatumDiagnosisDatum {
  int? id;
  String? diagnosisName;

  DiagnosisDatumDiagnosisDatum({this.id, this.diagnosisName});

  factory DiagnosisDatumDiagnosisDatum.fromJson(Map<String, dynamic> json) =>
      DiagnosisDatumDiagnosisDatum(
        id: json["id"],
        diagnosisName: json["diagnosis_name"],
      );

  Map<String, dynamic> toJson() => {"id": id, "diagnosis_name": diagnosisName};
}

class DoctorData {
  String? fullName;
  String? email;
  String? phoneNumber;
  String? profile;
  String? designation;
  String? regNo;
  dynamic bio;

  DoctorData({
    this.fullName,
    this.email,
    this.phoneNumber,
    this.profile,
    this.designation,
    this.regNo,
    this.bio,
  });

  factory DoctorData.fromJson(Map<String, dynamic> json) => DoctorData(
    fullName: json["full_name"],
    email: json["email"],
    phoneNumber: json["phone_number"],
    profile: json["profile"],
    designation: json["designation"],
    regNo: json["reg_no"],
    bio: json["bio"],
  );

  Map<String, dynamic> toJson() => {
    "full_name": fullName,
    "email": email,
    "phone_number": phoneNumber,
    "profile": profile,
    "designation": designation,
    "reg_no": regNo,
    "bio": bio,
  };
}
