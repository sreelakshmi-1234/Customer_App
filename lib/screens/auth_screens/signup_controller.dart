import 'package:atidi_patient/models/login_model/login_response.dart';
import 'package:atidi_patient/models/login_model/otp_response.dart';
import 'package:atidi_patient/repo/auth_repo.dart';
import 'package:atidi_patient/utils/base_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignupController extends BaseController {
  final phoneController = TextEditingController();
  final phoneFieldKey = Rx<UniqueKey>(UniqueKey());
  final phoneNumberCountryCode = "+1".obs;
  final selectedOtpType = RxString("");
  RxBool isSignupLoading = false.obs;
  RxBool agreedToTerms = false.obs;
  OtpResponse? otpResponse;

  void setCountryCode(String code) {
    phoneNumberCountryCode.value = code;
  }

  void setOtpType(String type) {
    selectedOtpType.value = type;
  }

  void clearAllFields() {
    phoneController.clear();
    phoneNumberCountryCode.value = "+1";
    selectedOtpType.value = "";
    phoneFieldKey.value = UniqueKey();
    agreedToTerms.value = false;
  }

  // Future<bool?> verifyOtp(
  //   String phoneCountry,
  //   String phone,
  //   int otp, {
  //   String? email = "",
  // }) async {
  //   var body = {
  //     "phone": phone,
  //     "otp": otp,
  //     "phoneCountry": phoneCountry,
  //     "email": email,
  //   };
  //   bool isVerifiedOtp = false;
  //   try {
  //     isVerifiedOtp = await AuthRepo().verifyOtp(body);
  //   } catch (e) {
  //     return null;
  //   }
  //   update();
  //   return isVerifiedOtp;
  // }

  Future<LoginResponse?> register({
    required name,
    required email,
    required phoneNumber,
    required phoneCountry,
    required type,
  }) async {
    isLoading.value = true;
    LoginResponse? response;
    var body = {
      "full_name": name,
      "email": email,
      "phone_number": phoneNumber,
      "phone_country_code": phoneCountry,
      "type": type,
    };
    // print("body: ${body}");
    try {
      response = await AuthRepo().register(body);
      // print("response: ${response?.toJson()}");
      if (response?.success == true) {
        isLoading.value = false;
        update();
        return response;
      } else {
        isLoading.value = false;
        update();
        return response;
      }
    } catch (e) {
      isLoading.value = false;
      update();
      return null;
    }
  }

  Future<OtpResponse?> sendOtp({
    required name,
    required email,
    required phoneNumber,
    required phoneCountry,
    required type,
    required otp,
  }) async {
    isLoading.value = true;
    OtpResponse? response;
    var body = {
      "full_name": name,
      "email": email,
      "phone_number": phoneNumber,
      "phone_country_code": phoneCountry,
      "type": type,
      "otp": otp,
    };
    try {
      response = await AuthRepo().sendOtp(body);
      otpResponse = response;
    } catch (e) {
      // navigationCtrl.recordLogs(
      //   details: body,
      //   errorDetails: e.toString(),
      //   module: "Send otp issue",
      // );
      return null;
    }
    isLoading.value = false;
    update();
    return response;
  }

  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }
}
