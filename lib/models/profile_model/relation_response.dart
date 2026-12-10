import 'dart:convert';

RelationResponse relationResponseFromJson(String str) =>
    RelationResponse.fromJson(json.decode(str));

String relationResponseToJson(RelationResponse data) =>
    json.encode(data.toJson());

class RelationResponse {
  bool? success;
  String? message;
  List<Relation>? relations;

  RelationResponse({this.success, this.message, this.relations});

  factory RelationResponse.fromJson(Map<String, dynamic> json) =>
      RelationResponse(
        success: json["success"],
        message: json["message"],
        relations: json["relations"] == null
            ? []
            : List<Relation>.from(
                json["relations"]!.map((x) => Relation.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "relations": relations == null
        ? []
        : List<dynamic>.from(relations!.map((x) => x.toJson())),
  };
}

class Relation {
  int? id;
  String? fullName;
  String? gender;
  String? dob;
  int? status;
  String? relation;
  String? profile;

  Relation({
    this.id,
    this.fullName,
    this.gender,
    this.dob,
    this.status,
    this.relation,
    this.profile,
  });

  factory Relation.fromJson(Map<String, dynamic> json) => Relation(
    id: json["id"],
    fullName: json["full_name"],
    gender: json["gender"],
    dob: json["dob"],
    status: json["status"],
    relation: json["relation"],
    profile: json["profile"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "full_name": fullName,
    "gender": gender,
    "dob": dob,
    "status": status,
    "relation": relation,
    "profile": profile,
  };
}
