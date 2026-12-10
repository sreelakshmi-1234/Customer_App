import 'dart:convert';

RelationChangeResponse relationChangeResponseFromJson(String str) =>
    RelationChangeResponse.fromJson(json.decode(str));

String relationChangeResponseToJson(RelationChangeResponse data) =>
    json.encode(data.toJson());

class RelationChangeResponse {
  bool? success;
  String? message;
  String? authToken;
  String? role;
  int? roleId;

  RelationChangeResponse({
    this.success,
    this.message,
    this.authToken,
    this.role,
    this.roleId,
  });

  factory RelationChangeResponse.fromJson(Map<String, dynamic> json) =>
      RelationChangeResponse(
        success: json["success"],
        message: json["message"],
        authToken: json["auth_token"],
        role: json["role"],
        roleId: json["role_id"],
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "auth_token": authToken,
    "role": role,
    "role_id": roleId,
  };
}
