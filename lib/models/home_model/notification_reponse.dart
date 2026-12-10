import 'dart:convert';

NotificationResponse notificationResponseFromJson(String str) =>
    NotificationResponse.fromJson(json.decode(str));

String notificationResponseToJson(NotificationResponse data) =>
    json.encode(data.toJson());

class NotificationResponse {
  bool? success;
  String? message;
  int? count;
  List<Notification>? notifications;

  NotificationResponse({
    this.success,
    this.message,
    this.count,
    this.notifications,
  });

  factory NotificationResponse.fromJson(Map<String, dynamic> json) =>
      NotificationResponse(
        success: json["success"],
        message: json["message"],
        count: json["count"] is int
            ? json["count"] as int
            : json["count"] is String
            ? int.tryParse(json["count"] as String)
            : json["count"] != null
            ? int.tryParse(json["count"].toString())
            : null,
        notifications: json["notifications"] == null
            ? []
            : List<Notification>.from(
                json["notifications"]!.map((x) => Notification.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "count": count,
    "notifications": notifications == null
        ? []
        : List<dynamic>.from(notifications!.map((x) => x.toJson())),
  };
}

class Notification {
  int? id;
  String? type;
  String? title;
  String? body;
  int? clinicId;
  int? viewStatus;
  int? countStatus;
  DateTime? cr;
  int? typeId;
  String? createdAt;

  Notification({
    this.id,
    this.type,
    this.title,
    this.body,
    this.clinicId,
    this.viewStatus,
    this.countStatus,
    this.cr,
    this.typeId,
    this.createdAt,
  });

  factory Notification.fromJson(Map<String, dynamic> json) => Notification(
    id: json["id"],
    type: json["type"],
    title: json["title"],
    body: json["body"],
    clinicId: json["clinic_id"],
    viewStatus: json["view_status"],
    countStatus: json["count_status"],
    cr: json["cr"] == null ? null : DateTime.parse(json["cr"]),
    typeId: json["type_id"],
    createdAt: json["created_at"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "type": type,
    "title": title,
    "body": body,
    "clinic_id": clinicId,
    "view_status": viewStatus,
    "count_status": countStatus,
    "cr": cr?.toIso8601String(),
    "type_id": typeId,
    "created_at": createdAt,
  };
}
