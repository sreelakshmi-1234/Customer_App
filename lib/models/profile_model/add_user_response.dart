import 'dart:convert';

AddUserResponse addUserResponseFromJson(String str) =>
    AddUserResponse.fromJson(json.decode(str));

String addUserResponseToJson(AddUserResponse data) =>
    json.encode(data.toJson());

class AddUserResponse {
  bool? success;
  String? message;
  int? parentId;
  int? childId;
  String? relation;
  String? profile;

  AddUserResponse({
    this.success,
    this.message,
    this.parentId,
    this.childId,
    this.relation,
    this.profile,
  });

  factory AddUserResponse.fromJson(Map<String, dynamic> json) =>
      AddUserResponse(
        success: json["success"],
        message: json["message"],
        parentId: json["parent_id"],
        childId: json["child_id"],
        relation: json["relation"],
        profile: json["profile"],
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "parent_id": parentId,
    "child_id": childId,
    "relation": relation,
    "profile": profile,
  };
}
