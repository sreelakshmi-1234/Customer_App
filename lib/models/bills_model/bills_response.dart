import 'dart:convert';

BillsResponse billsResponseFromJson(String str) =>
    BillsResponse.fromJson(json.decode(str));

String billsResponseToJson(BillsResponse data) => json.encode(data.toJson());

class BillsResponse {
  bool? success;
  int? pageCount;
  int? totalPendingAmount;
  int? pendingBillsCount;
  List<Bill>? bills;

  BillsResponse({
    this.success,
    this.pageCount,
    this.totalPendingAmount,
    this.pendingBillsCount,
    this.bills,
  });

  factory BillsResponse.fromJson(Map<String, dynamic> json) => BillsResponse(
    success: json["success"],
    pageCount: json["page_count"],
    totalPendingAmount: json["total_pending_amount"],
    pendingBillsCount: json["pending_bills_count"],
    bills: json["bills"] == null
        ? []
        : List<Bill>.from(json["bills"]!.map((x) => Bill.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "page_count": pageCount,
    "total_pending_amount": totalPendingAmount,
    "pending_bills_count": pendingBillsCount,
    "bills": bills == null
        ? []
        : List<dynamic>.from(bills!.map((x) => x.toJson())),
  };
}

class Bill {
  int? id;
  String? billId;
  int? userId;
  int? clinicId;
  String? appointmentId;
  String? doctorName;
  String? patientName;
  String? clinicName;
  String? amount;
  String? discount;
  String? discountType;
  String? totalAmount;
  String? paidAmount;
  String? dueAmount;
  String? status;
  String? itemType;
  DateTime? createdAt;

  Bill({
    this.id,
    this.billId,
    this.userId,
    this.clinicId,
    this.appointmentId,
    this.doctorName,
    this.patientName,
    this.clinicName,
    this.amount,
    this.discount,
    this.discountType,
    this.totalAmount,
    this.paidAmount,
    this.dueAmount,
    this.status,
    this.itemType,
    this.createdAt,
  });

  factory Bill.fromJson(Map<String, dynamic> json) => Bill(
    id: json["id"],
    billId: json["bill_id"],
    userId: json["user_id"],
    clinicId: json["clinic_id"],
    appointmentId: json["appointment_id"],
    doctorName: json["doctor_name"],
    patientName: json["patient_name"],
    clinicName: json["clinic_name"],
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
    "amount": amount,
    "discount": discount,
    "discount_type": discountType,
    "total_amount": totalAmount,
    "paid_amount": paidAmount,
    "due_amount": dueAmount,
    "status": status,
    "item_type": itemType,
    "created_at": createdAt?.toIso8601String(),
  };
}
