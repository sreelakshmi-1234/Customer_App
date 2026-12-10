import 'dart:convert';

ChiefComplaintsResponse chiefComplaintsResponseFromJson(String str) =>
    ChiefComplaintsResponse.fromJson(json.decode(str));

String chiefComplaintsResponseToJson(ChiefComplaintsResponse data) =>
    json.encode(data.toJson());

class ChiefComplaintsResponse {
  bool? success;
  List<ChiefData>? data;

  ChiefComplaintsResponse({this.success, this.data});

  factory ChiefComplaintsResponse.fromJson(Map<String, dynamic> json) =>
      ChiefComplaintsResponse(
        success: json["success"],
        data: json["data"] == null
            ? []
            : List<ChiefData>.from(
                json["data"]!.map((x) => ChiefData.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "data": data == null
        ? []
        : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class ChiefData {
  int? id;
  int? mainCatalogId;
  String? chiefName;
  int? clinicId;
  int? deleteStatus;
  int? status;
  int? createdBy;
  int? updatedBy;
  DateTime? createdAt;
  DateTime? updatedAt;

  ChiefData({
    this.id,
    this.mainCatalogId,
    this.chiefName,
    this.clinicId,
    this.deleteStatus,
    this.status,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
  });

  factory ChiefData.fromJson(Map<String, dynamic> json) => ChiefData(
    id: json["id"],
    mainCatalogId: json["main_catalog_id"],
    chiefName: json["chief_name"],
    clinicId: json["clinic_id"],
    deleteStatus: json["delete_status"],
    status: json["status"],
    createdBy: json["created_by"],
    updatedBy: json["updated_by"],
    createdAt: json["created_at"] == null
        ? null
        : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null
        ? null
        : DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "main_catalog_id": mainCatalogId,
    "chief_name": chiefName,
    "clinic_id": clinicId,
    "delete_status": deleteStatus,
    "status": status,
    "created_by": createdBy,
    "updated_by": updatedBy,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };
}
