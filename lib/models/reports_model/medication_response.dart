import 'dart:convert';

MedicationsResponse medicationsResponseFromJson(String str) =>
    MedicationsResponse.fromJson(json.decode(str));

String medicationsResponseToJson(MedicationsResponse data) =>
    json.encode(data.toJson());

class MedicationsResponse {
  bool? success;
  String? message;
  List<MedicationData>? data;

  MedicationsResponse({this.success, this.message, this.data});

  factory MedicationsResponse.fromJson(Map<String, dynamic> json) =>
      MedicationsResponse(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<MedicationData>.from(
                json["data"]!.map((x) => MedicationData.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": data == null
        ? []
        : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class MedicationData {
  int? id;
  int? treatmentId;
  String? treatmentName;
  String? clinicName;
  String? branchName;
  String? appointmentId;
  String? appointmentDate;
  int? doctorId;
  String? doctorName;
  String? createdAt;
  String? created;
  bool? billGenerated;
  List<Medication>? medications;

  MedicationData({
    this.id,
    this.treatmentId,
    this.treatmentName,
    this.clinicName,
    this.branchName,
    this.appointmentId,
    this.appointmentDate,
    this.doctorId,
    this.doctorName,
    this.createdAt,
    this.created,
    this.billGenerated,
    this.medications,
  });

  factory MedicationData.fromJson(Map<String, dynamic> json) => MedicationData(
    id: json["id"],
    treatmentId: json["treatment_id"],
    treatmentName: json["treatment_name"],
    clinicName: json["clinic_name"],
    branchName: json["branch_name"],
    appointmentId: json["appointment_id"],
    appointmentDate: json["appointment_date"],
    doctorId: json["doctor_id"],
    doctorName: json["doctor_name"],
    createdAt: json["created_at"]?.toString(),
    created: _parseCreatedField(json["created"]),
    billGenerated: json["bill_generated"],
    medications: json["medications"] == null
        ? []
        : List<Medication>.from(
            json["medications"]!.map((x) => Medication.fromJson(x)),
          ),
  );

  static String _parseCreatedField(dynamic value) {
    if (value == null) return 'N/A';
    if (value is String) return value;
    if (value is DateTime) {
      return '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
    }
    return value.toString();
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "treatment_id": treatmentId,
    "treatment_name": treatmentName,
    "clinic_name": clinicName,
    "branch_name": branchName,
    "appointment_id": appointmentId,
    "appointment_date": appointmentDate,
    "doctor_id": doctorId,
    "doctor_name": doctorName,
    "created_at": createdAt,
    "created": created?.toString() ?? 'N/A',
    "bill_generated": billGenerated,
    "medications": medications == null
        ? []
        : List<dynamic>.from(medications!.map((x) => x.toJson())),
  };
}

class Medication {
  int? id;
  int? appointmentId;
  int? medicationId;
  String? medicationName;
  String? dosageQuantity;
  List<String>? dosageIntakeTiming;
  String? frequency;
  int? days;
  String? price;
  String? notes;
  int? status;
  DateTime? createdAt;
  int? medicationBillingStatus;

  Medication({
    this.id,
    this.appointmentId,
    this.medicationId,
    this.medicationName,
    this.dosageQuantity,
    this.dosageIntakeTiming,
    this.frequency,
    this.days,
    this.price,
    this.notes,
    this.status,
    this.createdAt,
    this.medicationBillingStatus,
  });

  factory Medication.fromJson(Map<String, dynamic> json) => Medication(
    id: json["id"],
    appointmentId: json["appointment_id"],
    medicationId: json["medication_id"],
    medicationName: json["medication_name"],
    dosageQuantity: json["dosage_quantity"],
    dosageIntakeTiming: json["dosage_intake_timing"] == null
        ? []
        : List<String>.from(json["dosage_intake_timing"]!.map((x) => x)),
    frequency: json["frequency"],
    days: json["days"],
    price: json["price"],
    notes: json["notes"],
    status: json["status"],
    createdAt: json["created_at"] == null
        ? null
        : DateTime.parse(json["created_at"]),
    medicationBillingStatus: json["medication_billing_status"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "appointment_id": appointmentId,
    "medication_id": medicationId,
    "medication_name": medicationName,
    "dosage_quantity": dosageQuantity,
    "dosage_intake_timing": dosageIntakeTiming == null
        ? []
        : List<dynamic>.from(dosageIntakeTiming!.map((x) => x)),
    "frequency": frequency,
    "days": days,
    "price": price,
    "notes": notes,
    "status": status,
    "created_at": createdAt?.toIso8601String(),
    "medication_billing_status": medicationBillingStatus,
  };
}
