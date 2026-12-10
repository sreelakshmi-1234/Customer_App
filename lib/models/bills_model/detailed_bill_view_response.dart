import 'dart:convert';

DetailedBillViewResponse detailedBillViewResponseFromJson(String str) =>
    DetailedBillViewResponse.fromJson(json.decode(str));

String detailedBillViewResponseToJson(DetailedBillViewResponse data) =>
    json.encode(data.toJson());

class DetailedBillViewResponse {
  bool? success;
  List<DetailedBill>? bills;

  DetailedBillViewResponse({this.success, this.bills});

  factory DetailedBillViewResponse.fromJson(Map<String, dynamic> json) =>
      DetailedBillViewResponse(
        success: json["success"],
        bills: json["bills"] == null
            ? []
            : List<DetailedBill>.from(
                json["bills"]!.map((x) => DetailedBill.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "bills": bills == null
        ? []
        : List<dynamic>.from(bills!.map((x) => x.toJson())),
  };
}

class DetailedBill {
  int? id;
  String? billId;
  int? userId;
  int? clinicId;
  String? appointmentId;
  String? doctorName;
  String? patientName;
  String? clinicName;
  String? clinicLogo;
  String? clinicAddress;
  String? clinicEmail;
  String? clinicPhoneCountryCode;
  String? clinicPhoneNumber;
  String? amount;
  String? discount;
  String? discountType;
  String? totalAmount;
  String? paidAmount;
  String? dueAmount;
  String? status;
  String? itemType;
  DateTime? createdAt;
  List<BillItemModel>? items;
  List<BillPayment>? payments;

  DetailedBill({
    this.id,
    this.billId,
    this.userId,
    this.clinicId,
    this.appointmentId,
    this.doctorName,
    this.patientName,
    this.clinicName,
    this.clinicLogo,
    this.clinicAddress,
    this.clinicEmail,
    this.clinicPhoneCountryCode,
    this.clinicPhoneNumber,
    this.amount,
    this.discount,
    this.discountType,
    this.totalAmount,
    this.paidAmount,
    this.dueAmount,
    this.status,
    this.itemType,
    this.createdAt,
    this.items,
    this.payments,
  });

  factory DetailedBill.fromJson(Map<String, dynamic> json) => DetailedBill(
    id: json["id"],
    billId: json["bill_id"],
    userId: json["user_id"],
    clinicId: json["clinic_id"],
    appointmentId: json["appointment_id"],
    doctorName: json["doctor_name"],
    patientName: json["patient_name"],
    clinicName: json["clinic_name"],
    clinicLogo: json["clinic_logo"],
    clinicAddress: json["clinic_address"],
    clinicEmail: json["clinic_email"],
    clinicPhoneCountryCode: json["clinic_phone_country_code"],
    clinicPhoneNumber: json["clinic_phone_number"],
    amount: json["amount"],
    discount: json["discount"],
    discountType: json["discount_type"],
    totalAmount: json["total_amount"],
    paidAmount: json["paid_amount"],
    dueAmount: json["due_amount"],
    status: json["status"],
    itemType: json["item_type"],
    createdAt: json["created_at"] == null
        ? null
        : DateTime.parse(json["created_at"]),
    items: json["items"] == null
        ? []
        : List<BillItemModel>.from(
            json["items"]!.map((x) => BillItemModel.fromJson(x)),
          ),
    payments: json["payments"] == null
        ? []
        : List<BillPayment>.from(
            json["payments"]!.map((x) => BillPayment.fromJson(x)),
          ),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "bill_id": billId,
    "user_id": userId,
    "clinic_id": clinicId,
    "appointment_id": appointmentId,
    "doctor_name": doctorName,
    "patient_name": patientName,
    "clinic_name": clinicName,
    "clinic_logo": clinicLogo,
    "clinic_address": clinicAddress,
    "clinic_email": clinicEmail,
    "clinic_phone_country_code": clinicPhoneCountryCode,
    "clinic_phone_number": clinicPhoneNumber,
    "amount": amount,
    "discount": discount,
    "discount_type": discountType,
    "total_amount": totalAmount,
    "paid_amount": paidAmount,
    "due_amount": dueAmount,
    "status": status,
    "item_type": itemType,
    "created_at": createdAt?.toIso8601String(),
    "items": items == null
        ? []
        : List<dynamic>.from(items!.map((x) => x.toJson())),
    "payments": payments == null
        ? []
        : List<dynamic>.from(payments!.map((x) => x.toJson())),
  };
}

class BillItemModel {
  int? id;
  String? generatedBillId;
  int? billId;
  String? amount;
  String? paidAmount;
  String? dueAmount;
  String? status;
  DateTime? createdAt;
  int? medicationId;
  String? medicationName;
  int? treatmentId;
  String? treatmentName;
  String? treatmentStatus;

  BillItemModel({
    this.id,
    this.generatedBillId,
    this.billId,
    this.amount,
    this.paidAmount,
    this.dueAmount,
    this.status,
    this.createdAt,
    this.medicationId,
    this.medicationName,
    this.treatmentId,
    this.treatmentName,
    this.treatmentStatus,
  });

  factory BillItemModel.fromJson(Map<String, dynamic> json) => BillItemModel(
    id: json["id"],
    generatedBillId: json["generated_bill_id"],
    billId: json["bill_id"],
    amount: json["amount"],
    paidAmount: json["paid_amount"],
    dueAmount: json["due_amount"],
    status: json["status"],
    createdAt: json["created_at"] == null
        ? null
        : DateTime.parse(json["created_at"]),
    medicationId: json["medication_id"],
    medicationName: json["medication_name"],
    treatmentId: json["treatment_id"],
    treatmentName: json["treatment_name"],
    treatmentStatus: json["treatment_status"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "generated_bill_id": generatedBillId,
    "bill_id": billId,
    "amount": amount,
    "paid_amount": paidAmount,
    "due_amount": dueAmount,
    "status": status,
    "created_at": createdAt?.toIso8601String(),
    "medication_id": medicationId,
    "medication_name": medicationName,
    "treatment_id": treatmentId,
    "treatment_name": treatmentName,
    "treatment_status": treatmentStatus,
  };
}

class BillPayment {
  int? id;
  int? billId;
  String? razorpayPaymentId;
  String? paymentId;
  String? amount;
  String? status;
  DateTime? paidAt;

  BillPayment({
    this.id,
    this.billId,
    this.razorpayPaymentId,
    this.paymentId,
    this.amount,
    this.status,
    this.paidAt,
  });

  factory BillPayment.fromJson(Map<String, dynamic> json) => BillPayment(
    id: json["id"],
    billId: json["bill_id"],
    razorpayPaymentId: json["razorpay_payment_id"],
    paymentId: json["payment_id"],
    amount: json["amount"],
    status: json["status"],
    paidAt: json["paid_at"] == null ? null : DateTime.parse(json["paid_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "bill_id": billId,
    "razorpay_payment_id": razorpayPaymentId,
    "payment_id": paymentId,
    "amount": amount,
    "status": status,
    "paid_at": paidAt?.toIso8601String(),
  };
}
