import 'dart:convert';

PaymentResponse paymentResponseFromJson(String str) =>
    PaymentResponse.fromJson(json.decode(str));

String paymentResponseToJson(PaymentResponse data) =>
    json.encode(data.toJson());

class PaymentResponse {
  bool? success;
  String? phoneNumber;
  OrderData? orderData;
  int? paymentId;
  int? dueAmount;
  String? image;
  String? name;

  PaymentResponse({
    this.success,
    this.phoneNumber,
    this.orderData,
    this.paymentId,
    this.dueAmount,
    this.image,
    this.name,
  });

  factory PaymentResponse.fromJson(Map<String, dynamic> json) =>
      PaymentResponse(
        success: json["success"],
        phoneNumber: json["phone_number"],
        orderData: json["orderData"] == null
            ? null
            : OrderData.fromJson(json["orderData"]),
        paymentId: json["payment_id"],
        dueAmount: json["dueAmount"],
        image: json["image"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "phone_number": phoneNumber,
    "orderData": orderData?.toJson(),
    "payment_id": paymentId,
    "dueAmount": dueAmount,
    "image": image,
    "name": name,
  };
}

class OrderData {
  dynamic cartDetails;
  String? cfOrderId;
  DateTime? createdAt;
  CustomerDetails? customerDetails;
  String? entity;
  int? orderAmount;
  String? orderCurrency;
  DateTime? orderExpiryTime;
  String? orderId;
  OrderMeta? orderMeta;
  dynamic orderNote;
  List<dynamic>? orderSplits;
  String? orderStatus;
  dynamic orderTags;
  String? paymentSessionId;
  Products? products;
  dynamic terminalData;

  OrderData({
    this.cartDetails,
    this.cfOrderId,
    this.createdAt,
    this.customerDetails,
    this.entity,
    this.orderAmount,
    this.orderCurrency,
    this.orderExpiryTime,
    this.orderId,
    this.orderMeta,
    this.orderNote,
    this.orderSplits,
    this.orderStatus,
    this.orderTags,
    this.paymentSessionId,
    this.products,
    this.terminalData,
  });

  factory OrderData.fromJson(Map<String, dynamic> json) => OrderData(
    cartDetails: json["cart_details"],
    cfOrderId: json["cf_order_id"],
    createdAt: json["created_at"] == null
        ? null
        : DateTime.parse(json["created_at"]),
    customerDetails: json["customer_details"] == null
        ? null
        : CustomerDetails.fromJson(json["customer_details"]),
    entity: json["entity"],
    orderAmount: json["order_amount"] is int
        ? json["order_amount"] as int?
        : (json["order_amount"] as num?)?.toInt(),
    orderCurrency: json["order_currency"],
    orderExpiryTime: json["order_expiry_time"] == null
        ? null
        : DateTime.parse(json["order_expiry_time"]),
    orderId: json["order_id"],
    orderMeta: json["order_meta"] == null
        ? null
        : OrderMeta.fromJson(json["order_meta"]),
    orderNote: json["order_note"],
    orderSplits: json["order_splits"] == null
        ? []
        : List<dynamic>.from(json["order_splits"]!.map((x) => x)),
    orderStatus: json["order_status"],
    orderTags: json["order_tags"],
    paymentSessionId: json["payment_session_id"],
    products: json["products"] == null
        ? null
        : Products.fromJson(json["products"]),
    terminalData: json["terminal_data"],
  );

  Map<String, dynamic> toJson() => {
    "cart_details": cartDetails,
    "cf_order_id": cfOrderId,
    "created_at": createdAt?.toIso8601String(),
    "customer_details": customerDetails?.toJson(),
    "entity": entity,
    "order_amount": orderAmount,
    "order_currency": orderCurrency,
    "order_expiry_time": orderExpiryTime?.toIso8601String(),
    "order_id": orderId,
    "order_meta": orderMeta?.toJson(),
    "order_note": orderNote,
    "order_splits": orderSplits == null
        ? []
        : List<dynamic>.from(orderSplits!.map((x) => x)),
    "order_status": orderStatus,
    "order_tags": orderTags,
    "payment_session_id": paymentSessionId,
    "products": products?.toJson(),
    "terminal_data": terminalData,
  };
}

class CustomerDetails {
  String? customerId;
  dynamic customerName;
  String? customerEmail;
  String? customerPhone;
  dynamic customerUid;

  CustomerDetails({
    this.customerId,
    this.customerName,
    this.customerEmail,
    this.customerPhone,
    this.customerUid,
  });

  factory CustomerDetails.fromJson(Map<String, dynamic> json) =>
      CustomerDetails(
        customerId: json["customer_id"],
        customerName: json["customer_name"],
        customerEmail: json["customer_email"],
        customerPhone: json["customer_phone"],
        customerUid: json["customer_uid"],
      );

  Map<String, dynamic> toJson() => {
    "customer_id": customerId,
    "customer_name": customerName,
    "customer_email": customerEmail,
    "customer_phone": customerPhone,
    "customer_uid": customerUid,
  };
}

class OrderMeta {
  dynamic notifyUrl;
  dynamic paymentMethods;
  dynamic paymentMethodsFilters;
  String? returnUrl;

  OrderMeta({
    this.notifyUrl,
    this.paymentMethods,
    this.paymentMethodsFilters,
    this.returnUrl,
  });

  factory OrderMeta.fromJson(Map<String, dynamic> json) => OrderMeta(
    notifyUrl: json["notify_url"],
    paymentMethods: json["payment_methods"],
    paymentMethodsFilters: json["payment_methods_filters"],
    returnUrl: json["return_url"],
  );

  Map<String, dynamic> toJson() => {
    "notify_url": notifyUrl,
    "payment_methods": paymentMethods,
    "payment_methods_filters": paymentMethodsFilters,
    "return_url": returnUrl,
  };
}

class Products {
  OneClickCheckout? oneClickCheckout;
  OneClickCheckout? verifyPay;

  Products({this.oneClickCheckout, this.verifyPay});

  factory Products.fromJson(Map<String, dynamic> json) => Products(
    oneClickCheckout: json["one_click_checkout"] == null
        ? null
        : OneClickCheckout.fromJson(json["one_click_checkout"]),
    verifyPay: json["verify_pay"] == null
        ? null
        : OneClickCheckout.fromJson(json["verify_pay"]),
  );

  Map<String, dynamic> toJson() => {
    "one_click_checkout": oneClickCheckout?.toJson(),
    "verify_pay": verifyPay?.toJson(),
  };
}

class OneClickCheckout {
  bool? enabled;
  List<dynamic>? conditions;

  OneClickCheckout({this.enabled, this.conditions});

  factory OneClickCheckout.fromJson(Map<String, dynamic> json) =>
      OneClickCheckout(
        enabled: json["enabled"],
        conditions: json["conditions"] == null
            ? []
            : List<dynamic>.from(json["conditions"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
    "enabled": enabled,
    "conditions": conditions == null
        ? []
        : List<dynamic>.from(conditions!.map((x) => x)),
  };
}
