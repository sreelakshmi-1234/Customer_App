import 'dart:convert';

import 'package:atidi_patient/models/home_model/dash_board_respone.dart';

MedicalHistoryResponse medicalHistoryResponseFromJson(String str) =>
    MedicalHistoryResponse.fromJson(json.decode(str));

String medicalHistoryResponseToJson(MedicalHistoryResponse data) =>
    json.encode(data.toJson());

class MedicalHistoryResponse {
  bool? success;
  List<MedicalHistory>? data;

  MedicalHistoryResponse({this.success, this.data});

  factory MedicalHistoryResponse.fromJson(Map<String, dynamic> json) =>
      MedicalHistoryResponse(
        success: json["success"],
        data: json["data"] == null
            ? []
            : List<MedicalHistory>.from(
                json["data"]!.map((x) => MedicalHistory.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "data": data == null
        ? []
        : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}
