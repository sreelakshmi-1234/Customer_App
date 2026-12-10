import 'dart:convert';

ProfileUpdateResponse profileUpdateResponseFromJson(String str) =>
    ProfileUpdateResponse.fromJson(json.decode(str));

String profileUpdateResponseToJson(ProfileUpdateResponse data) =>
    json.encode(data.toJson());

class ProfileUpdateResponse {
  bool? success;
  String? message;
  User? user;

  ProfileUpdateResponse({this.success, this.message, this.user});

  factory ProfileUpdateResponse.fromJson(Map<String, dynamic> json) =>
      ProfileUpdateResponse(
        success: json["success"],
        message: json["message"],
        user: json["user"] == null ? null : User.fromJson(json["user"]),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "user": user?.toJson(),
  };
}

class User {
  int? id;
  int? roleId;
  String? fullName;
  String? email;
  String? dob;
  String? gender;
  String? phoneNumber;
  String? phoneNumberCountryCode;
  String? alternatePhoneNumber;
  String? alternatePhoneNumberCountryCode;
  String? occupation;
  String? originCountry;
  String? country;
  String? state;
  String? currentAddress;
  String? permenantAddress;
  String? profile;
  int? status;
  int? isNri;
  DateTime? createdAt;
  DateTime? updatedAt;

  User({
    this.id,
    this.roleId,
    this.fullName,
    this.email,
    this.dob,
    this.gender,
    this.phoneNumber,
    this.phoneNumberCountryCode,
    this.alternatePhoneNumber,
    this.alternatePhoneNumberCountryCode,
    this.occupation,
    this.originCountry,
    this.country,
    this.state,
    this.currentAddress,
    this.permenantAddress,
    this.profile,
    this.status,
    this.isNri,
    this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json["id"],
    roleId: json["role_id"],
    fullName: json["full_name"],
    email: json["email"],
    dob: json["dob"],
    gender: json["gender"],
    phoneNumber: json["phone_number"],
    phoneNumberCountryCode: json["phone_country_code"],
    alternatePhoneNumber: json["alternate_phone_number"],
    alternatePhoneNumberCountryCode:
        json["alternate_phone_number_country_code"],
    occupation: json["occupation"],
    originCountry: json["origin_country"],
    country: json["country"],
    state: json["state"],
    currentAddress: json["current_Address"],
    permenantAddress: json["permenant_address"],
    profile: json["profile"],
    status: json["status"],
    isNri: json["is_nri"],
    createdAt: json["created_at"] == null
        ? null
        : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null
        ? null
        : DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "role_id": roleId,
    "full_name": fullName,
    "email": email,
    "dob": dob,
    "gender": gender,
    "phone_number": phoneNumber,
    "phone_country_code": phoneNumberCountryCode,
    "alternate_phone_number": alternatePhoneNumber,
    "alternate_phone_number_country_code": alternatePhoneNumberCountryCode,
    "occupation": occupation,
    "origin_country": originCountry,
    "country": country,
    "state": state,
    "current_Address": currentAddress,
    "permenant_address": permenantAddress,
    "profile": profile,
    "status": status,
    "is_nri": isNri,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };
}
