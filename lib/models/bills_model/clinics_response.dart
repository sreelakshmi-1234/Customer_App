import 'dart:convert';

ClinicsResponse clinicsResponseFromJson(String str) =>
    ClinicsResponse.fromJson(json.decode(str));

String clinicsResponseToJson(ClinicsResponse data) =>
    json.encode(data.toJson());

class ClinicsResponse {
  bool? success;
  String? message;
  List<Clinic>? clinics;

  ClinicsResponse({this.success, this.message, this.clinics});

  factory ClinicsResponse.fromJson(Map<String, dynamic> json) =>
      ClinicsResponse(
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
  int? clinicId;
  String? clinicName;

  Clinic({this.clinicId, this.clinicName});

  factory Clinic.fromJson(Map<String, dynamic> json) =>
      Clinic(clinicId: json["clinic_id"], clinicName: json["clinic_name"]);

  Map<String, dynamic> toJson() => {
    "clinic_id": clinicId,
    "clinic_name": clinicName,
  };
}
