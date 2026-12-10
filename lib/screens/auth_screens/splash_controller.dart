import 'dart:async';

import 'package:atidi_patient/repo/auth_repo.dart';
import 'package:atidi_patient/screens/auth_screens/onboarding_screen.dart';
import 'package:atidi_patient/screens/bottom_bar_screen/bottom_bar_screen.dart';
import 'package:atidi_patient/screens/login_screen/login_screen.dart';
import 'package:atidi_patient/utils/base_controller.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class SplashController extends BaseController {
  final localStorage = GetStorage();

  bool get isLogin => localStorage.read('isLogin') ?? false;
  bool get isOnboardingCompleted =>
      localStorage.read('onboarding_completed') ?? false;
  String get email => localStorage.read('email') ?? '';
  String get token => localStorage.read('token') ?? '';
  int? get loginStatus => localStorage.read('login_status') ?? 0;
  String get primaryToken => localStorage.read('primary_token') ?? '';
  int? get primaryUserId {
    final value = localStorage.read('primary_user_id');
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  String get name => localStorage.read('name') ?? '';
  String get phone => localStorage.read('phone') ?? '';
  Map get data => localStorage.read('data') ?? {};
  Map<String, dynamic> settingsList = {};

  RxBool isInternet = false.obs;

  void changeName(String value) => localStorage.write('name', value);
  void changeToken(String value) => localStorage.write('token', value);
  void changeStatus(int value) => localStorage.write('login_status', value);
  void changePrimaryToken(String value) =>
      localStorage.write('primary_token', value);
  void changePrimaryUserId(int? value) {
    if (value == null) {
      localStorage.remove('primary_user_id');
    } else {
      localStorage.write('primary_user_id', value);
    }
  }

  void changeLoginStatus(bool value) => localStorage.write('isLogin', value);
  void changeEmail(String value) => localStorage.write('email', value);
  void changePhone(String value) => localStorage.write('phone', value);
  void changeUser(Map value) => localStorage.write('data', value);
  String? fcmToken = "";
  String googleApiKey = "";
  RxString s3BucketLink = ''.obs;
  @override
  void onInit() {
    super.onInit();
    _checkInitialConnection();
  }

  // @override
  // void onReady() async {
  //   super.onReady();
  //   Future.wait([fetchSettings()]);
  // }

  @override
  void onClose() {
    super.onClose();
  }

  Future<void> _checkInitialConnection() async {
    try {
      var connectivityResult = await Connectivity().checkConnectivity();
      isInternet.value =
          (connectivityResult.contains(ConnectivityResult.mobile) ||
          connectivityResult.contains(ConnectivityResult.wifi));
    } catch (e) {
      debugPrint('Error checking connectivity: $e');
      isInternet.value = false;
    }
  }

  Future<void> fetchS3BucketLink() async {
    if (token.isNotEmpty && token != "null") {
      settingsList = await AuthRepo().getAllAppSettings(token) ?? {};
      if (settingsList.isNotEmpty) {
        googleApiKey = settingsList["1"]?["description"] ?? "";
        s3BucketLink.value = settingsList["2"]?["description"] ?? "";
      }
    }
  }

  Future<void> fetchSettings({BuildContext? context}) async {
    if (isLogin && token.isNotEmpty && token != "null") {
      settingsList = await AuthRepo().getAllAppSettings(token) ?? {};
      notificationCtrl.setDeviceToken();
      if (settingsList.isNotEmpty) {
        googleApiKey = settingsList["1"]?["description"] ?? "";
        s3BucketLink.value = settingsList["2"]?["description"] ?? "";
      }
    }
    Future.delayed(const Duration(seconds: 2), () async {
      if (!isLogin || token.isEmpty || token == "null") {
        Navigator.of(Get.context!).pushReplacement(
          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
        );
        return;
      }
      if (!isOnboardingCompleted) {
        Navigator.of(Get.context!).pushReplacement(
          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
        );
        return;
      }
      if (isLogin && token != "") {
        Navigator.of(Get.context!).pushReplacement(
          MaterialPageRoute(builder: (_) => const BottomBarScreen()),
        );
      } else {
        Get.off(() => const LoginScreen());
      }
    });
  }

  /// Navigate after delay (kept for backward compatibility)
  Future<void> navigateAfterDelay(
    BuildContext context, {
    Duration? delay,
  }) async {
    await Future.delayed(delay ?? const Duration(seconds: 2));
    if (!context.mounted) return;
    if (!isLogin || token.isEmpty || token == "null") {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
      return;
    }
    if (!isOnboardingCompleted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
      return;
    }

    if (isLogin && token.isNotEmpty && token != 'null') {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const BottomBarScreen()),
      );
    } else {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  /// Clear all user data on logout
  Future<void> clearUserData() async {
    localStorage.remove('isLogin');
    localStorage.remove('token');
    localStorage.remove('primary_token');
    localStorage.remove('primary_user_id');
    localStorage.remove('email');
    localStorage.remove('name');
    localStorage.remove('phone');
    localStorage.remove('data');
    localStorage.remove('login_status');
  }

  /// Save user data after login
  void saveUserData({
    required String token,
    required String name,
    String? email,
    String? phone,
    Map<String, dynamic>? data,
  }) {
    changeToken(token);
    changePrimaryToken(token);
    if (data != null) {
      final dynamic idValue = data['id'];
      final int? parsedId = idValue is int
          ? idValue
          : int.tryParse('${idValue ?? ''}');
      if (parsedId != null) {
        changePrimaryUserId(parsedId);
      }
    }
    changeLoginStatus(true);
    changeName(name);
    if (email != null) changeEmail(email);
    if (phone != null) changePhone(phone);
    if (data != null) changeUser(data);
    if (loginStatus != null) changeStatus(loginStatus!);
  }
}
