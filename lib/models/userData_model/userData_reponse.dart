import 'package:hive/hive.dart';
import 'package:atidi_patient/models/home_model/dash_board_respone.dart';
part 'userData_reponse.g.dart';

@HiveType(typeId: 0)
class UserData extends HiveObject {
  @HiveField(0)
  bool? relationStatus;
  @HiveField(1)
  String? authToken;
  @HiveField(2)
  String? role;
  @HiveField(3)
  int? roleId;
  @HiveField(4)
  int? mainPatientId;
  @HiveField(5)
  int? loginStatus;
  @HiveField(6)
  int? id;
  @HiveField(7)
  String? fullName;
  @HiveField(8)
  String? email;
  @HiveField(9)
  String? dob;
  @HiveField(10)
  String? gender;
  @HiveField(11)
  String? phoneNumber;
  @HiveField(12)
  String? relation;
  @HiveField(13)
  String? alternatePhoneNumber;
  @HiveField(14)
  String? alternatePhoneNumberCountryCode;
  @HiveField(15)
  String? occupation;
  @HiveField(16)
  String? originCountry;
  @HiveField(17)
  String? country;
  @HiveField(18)
  String? state;
  @HiveField(19)
  String? address;
  @HiveField(20)
  String? permanentAddress;
  @HiveField(21)
  String? profile;
  @HiveField(22)
  String? bio;
  @HiveField(23)
  int? status;
  @HiveField(24)
  int? deleteStatus;
  @HiveField(25)
  int? isNri;
  @HiveField(26)
  String? bloodGroup;
  @HiveField(27)
  String? createdAt;
  @HiveField(28)
  String? updatedAt;
  @HiveField(29)
  int? age;
  @HiveField(30)
  List<MedicalHistory>? medicalHistory;
  @HiveField(31)
  String? phoneNumberCountryCode;

  UserData({
    this.relationStatus,
    this.authToken,
    this.role,
    this.roleId,
    this.mainPatientId,
    this.loginStatus,
    this.id,
    this.fullName,
    this.email,
    this.dob,
    this.gender,
    this.phoneNumber,
    this.relation,
    this.alternatePhoneNumber,
    this.alternatePhoneNumberCountryCode,
    this.occupation,
    this.originCountry,
    this.country,
    this.state,
    this.address,
    this.permanentAddress,
    this.profile,
    this.bio,
    this.status,
    this.deleteStatus,
    this.isNri,
    this.bloodGroup,
    this.createdAt,
    this.updatedAt,
    this.age,
    this.medicalHistory,
    this.phoneNumberCountryCode,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    final data = json["data"] ?? json;

    return UserData(
      relationStatus: json["relation_status"],
      authToken: json["auth_token"],
      role: json["role"],
      roleId: data["role_id"] ?? json["role_id"],
      mainPatientId: json["main_patient_id"],
      loginStatus: json["login_status"],
      id: data["id"],
      fullName: data["full_name"],
      email: data["email"],
      dob: data["dob"],
      gender: data["gender"],
      phoneNumber: data["phone_number"],
      relation: data["relation"],
      alternatePhoneNumber: data["alternate_phone_number"],
      alternatePhoneNumberCountryCode:
          data["alternate_phone_number_country_code"],
      occupation: data["occupation"],
      originCountry: data["origin_country"],
      country: data["country"],
      state: data["state"],
      address: data["address"],
      permanentAddress: data["permenant_address"],
      profile: data["profile"],
      bio: data["bio"],
      status: data["status"],
      deleteStatus: data["delete_status"],
      isNri: data["is_nri"],
      bloodGroup: data["blood_group"],
      createdAt: data["created_at"],
      updatedAt: data["updated_at"],
      age: data["age"],
      medicalHistory: data["medical_history"] == null
          ? null
          : List<MedicalHistory>.from(
              (data["medical_history"] as List).map(
                (x) => MedicalHistory.fromJson(x),
              ),
            ),
      phoneNumberCountryCode: data["phone_country_code"],
    );
  }

  Map<String, dynamic> toJson() => {
    "relation_status": relationStatus,
    "auth_token": authToken,
    "role": role,
    "role_id": roleId,
    "main_patient_id": mainPatientId,
    "login_status": loginStatus,
    "id": id,
    "full_name": fullName,
    "email": email,
    "dob": dob,
    "gender": gender,
    "phone_number": phoneNumber,
    "relation": relation,
    "alternate_phone_number": alternatePhoneNumber,
    "alternate_phone_number_country_code": alternatePhoneNumberCountryCode,
    "occupation": occupation,
    "origin_country": originCountry,
    "country": country,
    "state": state,
    "address": address,
    "permenant_address": permanentAddress,
    "profile": profile,
    "bio": bio,
    "status": status,
    "delete_status": deleteStatus,
    "is_nri": isNri,
    "blood_group": bloodGroup,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "age": age,
    "medical_history": medicalHistory == null
        ? null
        : List<dynamic>.from(medicalHistory!.map((x) => x.toJson())),
    "phone_country_code": phoneNumberCountryCode,
  };
}
