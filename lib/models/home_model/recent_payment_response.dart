import 'dart:convert';

RecentPaymentsResponse recentPaymentsResponseFromJson(String str) =>
    RecentPaymentsResponse.fromJson(json.decode(str));

String recentPaymentsResponseToJson(RecentPaymentsResponse data) =>
    json.encode(data.toJson());

class RecentPaymentsResponse {
  bool? success;
  List<Payment>? payments;

  RecentPaymentsResponse({this.success, this.payments});

  factory RecentPaymentsResponse.fromJson(Map<String, dynamic> json) =>
      RecentPaymentsResponse(
        success: json["success"],
        payments: json["payments"] == null
            ? []
            : List<Payment>.from(
                json["payments"]!.map((x) => Payment.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "payments": payments == null
        ? []
        : List<dynamic>.from(payments!.map((x) => x.toJson())),
  };
}

class Payment {
  int? billItemPaymentId;
  int? id;
  int? billId;
  String? paymentId;
  String? amount;
  String? bankReferenceId;
  String? currency;
  String? paymentGroup;
  PaymentMethod? paymentMethod;
  ErrorDetails? errorDetails;
  DateTime? paymentInitiatedTime;
  String? paymentCapturedTime;
  String? paymentStatus;
  String? generatedBillId;
  String? patientName;

  Payment({
    this.billItemPaymentId,
    this.id,
    this.billId,
    this.paymentId,
    this.amount,
    this.bankReferenceId,
    this.currency,
    this.paymentGroup,
    this.paymentMethod,
    this.errorDetails,
    this.paymentInitiatedTime,
    this.paymentCapturedTime,
    this.paymentStatus,
    this.generatedBillId,
    this.patientName,
  });

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
    billItemPaymentId: json["Bill_item_payment_id"],
    id: json["id"],
    billId: json["bill_id"],
    paymentId: json["payment_id"],
    amount: json["amount"],
    bankReferenceId: json["bank_reference_id"],
    currency: json["currency"],
    paymentGroup: json["payment_group"],
    paymentMethod: json["payment_method"] == null
        ? null
        : PaymentMethod.fromJson(json["payment_method"]),
    errorDetails: json["error_details"] == null
        ? null
        : ErrorDetails.fromJson(json["error_details"]),
    paymentInitiatedTime: json["payment_initiated_time"] == null
        ? null
        : DateTime.parse(json["payment_initiated_time"]),
    paymentCapturedTime: json["payment_captured_time"],
    paymentStatus: json["payment_status"],
    generatedBillId: json["generated_bill_id"],
    patientName: json["patient_name"],
  );

  Map<String, dynamic> toJson() => {
    "Bill_item_payment_id": billItemPaymentId,
    "id": id,
    "bill_id": billId,
    "payment_id": paymentId,
    "amount": amount,
    "bank_reference_id": bankReferenceId,
    "currency": currency,
    "payment_group": paymentGroup,
    "payment_method": paymentMethod?.toJson(),
    "error_details": errorDetails?.toJson(),
    "payment_initiated_time": paymentInitiatedTime?.toIso8601String(),
    "payment_captured_time": paymentCapturedTime,
    "payment_status": paymentStatus,
    "generated_bill_id": generatedBillId,
    "patient_name": patientName,
  };
}

class ErrorDetails {
  ErrorDetails();

  factory ErrorDetails.fromJson(Map<String, dynamic> json) => ErrorDetails();

  Map<String, dynamic> toJson() => {};
}

class PaymentMethod {
  String? channel;
  String? netbankingIfsc;
  String? netbankingBankCode;
  String? netbankingBankName;
  String? netbankingAccountNumber;

  PaymentMethod({
    this.channel,
    this.netbankingIfsc,
    this.netbankingBankCode,
    this.netbankingBankName,
    this.netbankingAccountNumber,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) => PaymentMethod(
    channel: json["channel"],
    netbankingIfsc: json["netbanking_ifsc"],
    netbankingBankCode: json["netbanking_bank_code"].toString(),
    netbankingBankName: json["netbanking_bank_name"],
    netbankingAccountNumber: json["netbanking_account_number"],
  );

  Map<String, dynamic> toJson() => {
    "channel": channel,
    "netbanking_ifsc": netbankingIfsc,
    "netbanking_bank_code": netbankingBankCode,
    "netbanking_bank_name": netbankingBankName,
    "netbanking_account_number": netbankingAccountNumber,
  };
}
