import 'package:atidi_patient/models/login_model/login_response.dart';
import 'package:atidi_patient/models/login_model/otp_response.dart';
import 'package:atidi_patient/models/login_model/password_response.dart';
import 'package:atidi_patient/models/userData_model/userData_reponse.dart';
import 'package:atidi_patient/repo/auth_repo.dart';
import 'package:atidi_patient/api_service/dio_client.dart';
import 'package:atidi_patient/screens/bottom_bar_screen/bottom_bar_screen.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/toast_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';

import '../../utils/base_controller.dart';

class LoginController extends BaseController {
  final phoneController = TextEditingController();
  final phoneNumberCountryCode = "US".obs;
  final isShowLogInError = "".obs;
  final obscurePassword = true.obs;
  final obscureConfirmPassword = true.obs;
  String appName = "";
  String packageName = "";
  String appVersion = "";
  String buildNumber = "";
  String myInvalidNumberMessage = "Invalid phone number";
  Rx<LoginResponse?> loginResponse = Rx<LoginResponse?>(null);

  void setCountryCode(String code) {
    phoneNumberCountryCode.value = code;
  }

  void setError(String error) {
    isShowLogInError.value = error;
  }

  void clearError() {
    isShowLogInError.value = '';
  }

  void setLoading(bool loading) {
    isLoading.value = loading;
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }

  // @override
  // void onReady() {
  //   super.onReady();

  //   isLoading.value = false;
  //   clearError();
  // }

  Future<void> login(String email, String password) async {
    LoginResponse? response;
    try {
      isLoading.value = true;
      loaderController.showLoader();
      var body = {"credential": email, "password": password};
      response = await AuthRepo().logIn(body);

      if (response?.success == true) {
        loginResponse.value = response;
        phoneController.clear();
        splashCtrl.changeLoginStatus(true);
        splashCtrl.changeUser(response?.data?.toJson() ?? UserData().toJson());
        final authToken = response?.data?.authToken ?? "";
        splashCtrl.changeToken(authToken);
        splashCtrl.changePrimaryToken(authToken);
        await DioClient.instance.setAuthToken(authToken);
        splashCtrl.changePrimaryUserId(response?.data?.id);
        splashCtrl.changeStatus(response?.data?.loginStatus ?? 0);
        splashCtrl.fetchS3BucketLink();
        loaderController.hideLoader();
        locationCtrl.fetchCurrentLocation();
        notificationCtrl.setDeviceToken();
        Get.offAll(() => const BottomBarScreen());
      } else {
        loaderController.hideLoader();
        isLoading.value = false;
        if (response == null) {
          showSnackBar('Login failed. Please try again.');
        }
      }
    } catch (e) {
      loaderController.hideLoader();
      isLoading.value = false;
      print('Login exception: $e');
      showSnackBar(
        e is String && e.isNotEmpty
            ? e
            : 'Could not connect to the server. Please try again.',
      );
    }
  }

  Future<PasswordResponse?> setPassword(String password) async {
    PasswordResponse? response;
    try {
      isLoading.value = true;
      var body = {"email": splashCtrl.email, "password": password};
      response = await AuthRepo().setPassword(body);
      if (response?.success == true) {
        final authToken = response?.authToken ?? "";
        splashCtrl.changeToken(authToken);
        await DioClient.instance.setAuthToken(authToken);
        splashCtrl.changeLoginStatus(true);
        successToast(message: 'Password set successfully!');
      } else {
        warningToast(message: response?.message ?? 'Failed to set password');
      }
    } catch (e) {
      print('Set Password Error : $e');
      return null;
    } finally {
      isLoading.value = false;
      update();
    }
    return response;
  }

  Future<OtpResponse?> sendEmailOtp(String email) async {
    OtpResponse? response;
    try {
      isLoading.value = true;
      var body = {"email": email};
      response = await AuthRepo().sendEmailOtp(body);
      if (response?.success == true) {
        successToast(message: response?.message ?? 'OTP sent to your email');
      } else {
        warningToast(message: response?.message ?? 'Failed to send OTP');
      }
    } catch (e) {
      print('Send Email OTP Error : $e');
      return null;
    } finally {
      isLoading.value = false;
      update();
    }
    return response;
  }

  Future<OtpResponse?> verifyEmailAndOtp(String email, String otp) async {
    OtpResponse? response;
    try {
      isLoading.value = true;
      var body = {"email": email, "otp": otp};
      response = await AuthRepo().verifyEmailAndOtp(body);
      if (response?.success == true) {
        successToast(message: response?.message ?? 'OTP verified successfully');
      } else {
        warningToast(message: response?.message ?? 'OTP verification failed');
      }
    } catch (e) {
      print('Verify Email and OTP Error : $e');
      return null;
    } finally {
      isLoading.value = false;
      update();
    }
    return response;
  }

  Future<PasswordResponse?> changePassword(
    String email,
    String password,
  ) async {
    PasswordResponse? response;
    try {
      isLoading.value = true;
      var body = {"email": email, "password": password};
      response = await AuthRepo().changePassword(body);
      if (response?.success == true) {
        successToast(
          message: response?.message ?? 'Password changed successfully',
        );
      } else {
        warningToast(message: response?.message ?? 'Failed to change password');
      }
    } catch (e) {
      print('Change Password Error : $e');
      return null;
    } finally {
      isLoading.value = false;
      update();
    }
    return response;
  }

  Future<PasswordResponse?> changePasswordWithCurrentPassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    PasswordResponse? response;
    try {
      isLoading.value = true;
      response = await AuthRepo().changePasswordWithCurrentPassword({
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      }, splashCtrl.token);
      if (response?.success == true) {
        final newToken = response?.authToken;
        if (newToken != null && newToken.isNotEmpty) {
          splashCtrl.changeToken(newToken);
          if (splashCtrl.primaryUserId == null ||
              splashCtrl.primaryUserId == profileCtrl.userData.value?.id) {
            splashCtrl.changePrimaryToken(newToken);
          }
          await DioClient.instance.setAuthToken(newToken);
        }
      }
    } finally {
      isLoading.value = false;
      update();
    }
    return response;
  }

  Future<bool> getPasswordStatus() {
    return AuthRepo().getPasswordStatus(splashCtrl.token);
  }

  Future<bool?> logout() async {
    bool isLoggedOut = false;
    try {
      isLoading.value = false;
      isLoggedOut = await AuthRepo().logout(
        splashCtrl.token,
        fcmToken: splashCtrl.fcmToken,
      );
      if (isLoggedOut) {
        logoutAndClearAll();
      }
    } catch (e) {
      isLoading.value = false;
      return false;
    }
    update();
    return isLoggedOut;
  }

  Future<void> logoutAndClearAll() async {
    await DioClient.instance.setAuthToken("");
    Hive.box('apicacheBox').clear();
    bottomCtrl.changeScreen(0);

    splashCtrl.changeLoginStatus(false);
    splashCtrl.changeEmail("");
    splashCtrl.changeUser(UserData().toJson());
    splashCtrl.changeName("");
    splashCtrl.changeToken("");
    splashCtrl.changeStatus(0);
    signupCtrl.clearAllFields();
    splashCtrl.localStorage.erase();
    splashCtrl.changePrimaryToken("");
    splashCtrl.changePrimaryUserId(null);

    isLoading.value = false;
    clearError();
  }
}
