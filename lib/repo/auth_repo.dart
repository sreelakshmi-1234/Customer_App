import 'dart:convert';

import 'package:atidi_patient/api_service/api_client.dart';
import 'package:atidi_patient/models/login_model/otp_response.dart';
import 'package:atidi_patient/models/login_model/password_response.dart';
import 'package:atidi_patient/models/login_model/relation_change_response.dart';
import 'package:hive/hive.dart';

import '../models/login_model/login_response.dart';
import '../utils/toast_utils.dart';

class AuthRepo {
  late final Box apiCacheBox;

  AuthRepo() {
    _initializeApiCacheBox();
  }

  Future<void> _initializeApiCacheBox() async {
    if (!Hive.isBoxOpen('apicacheBox')) {
      apiCacheBox = await Hive.openBox('apicacheBox');
    } else {
      apiCacheBox = Hive.box('apicacheBox');
    }
  }

  Future<String> saveNotificationToken(body) async {
    var response = await apiClient.post("/api/user/addfcmtoken", body);
    // print("response456: $response");
    return response;
  }

  Future<LoginResponse?> logIn(body) async {
    final response = await apiClient.post(
      '/api/user/login',
      body,
      disableRetry: true,
      disableCacheFallback: true,
      connectTimeout: const Duration(seconds: 8),
      sendTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 15),
    );
    final isSuccess =
        response["success"] == true ||
        response["success"].toString().toLowerCase() == "true";

    if (isSuccess) {
      final loginResponse = LoginResponse.fromJson(response);

      if (loginResponse.data?.role?.toLowerCase() == "patient") {
        return loginResponse;
      } else {
        warningToast(message: "Invalid credentials");
        return null;
      }
    }

    warningToast(
      message: "${response["msg"] ?? response["message"] ?? "Login failed"}",
    );
    return LoginResponse.fromJson(response);
  }

  Future<bool> logout(String token, {String? fcmToken}) async {
    try {
      final headers = {'Authorization': 'Bearer $token'};
      final body = <String, dynamic>{};
      if (fcmToken != null && fcmToken.isNotEmpty) {
        body['fcm_token'] = fcmToken;
      }
      var response = await apiClient.post(
        '/api/user/logout',
        body,
        headers: headers,
      );
      // print("response: $body");
      return response.toString() == "true" ? true : false;
    } catch (e) {
      print('Error : $e');
      return false;
    }
  }

  Future<LoginResponse?> register(body) async {
    try {
      var response = await apiClient.post('/api/user/signup', body);
      return LoginResponse.fromJson(response);
    } catch (e) {
      print('Register Error : $e');
      return null;
    }
  }

  Future<OtpResponse?> sendOtp(body) async {
    try {
      var response = await apiClient.post('/api/user/verifyotp', body);
      return OtpResponse.fromJson(response);
    } catch (e) {
      print('Send OTP Error : $e');
      return null;
    }
  }

  Future<PasswordResponse?> setPassword(body) async {
    try {
      var response = await apiClient.post('/api/user/updatepassword', body);
      return PasswordResponse.fromJson(response);
    } catch (e) {
      print('Set Password Error : $e');
      return null;
    }
  }

  Future<OtpResponse?> sendEmailOtp(body) async {
    try {
      var response = await apiClient.post(
        '/api/user/verifyemailandsendotp',
        body,
      );
      return OtpResponse.fromJson(response);
    } catch (e) {
      print('Send OTP Error : $e');
      return null;
    }
  }

  Future<OtpResponse?> verifyEmailAndOtp(body) async {
    try {
      var response = await apiClient.post('/api/user/verifyemailandotp', body);
      return OtpResponse.fromJson(response);
    } catch (e) {
      print('Verify Email and OTP Error : $e');
      return null;
    }
  }

  Future<PasswordResponse?> changePassword(body) async {
    try {
      var response = await apiClient.post('/api/user/changepassword', body);
      return PasswordResponse.fromJson(response);
    } catch (e) {
      print('Change Password Error : $e');
      return null;
    }
  }

  Future<PasswordResponse?> changePasswordWithCurrentPassword(
    Map<String, dynamic> body,
    String token,
  ) async {
    final response = await apiClient.post(
      '/auth/change-password',
      body,
      headers: {'Authorization': 'Bearer $token'},
      disableRetry: true,
      disableCacheFallback: true,
      connectTimeout: const Duration(seconds: 8),
      sendTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 15),
    );
    return PasswordResponse.fromJson(response);
  }

  Future<bool> getPasswordStatus(String token) async {
    final response = await apiClient.get(
      '/auth/password-status',
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response is Map && response['hasPassword'] is bool) {
      return response['hasPassword'] as bool;
    }
    throw const FormatException('Invalid password status response');
  }

  Future<RelationChangeResponse?> changeRelation(body) async {
    try {
      var response = await apiClient.post('/api/clinic/branchselect', body);
      return RelationChangeResponse.fromJson(response);
    } catch (e) {
      print('Register Error : $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> getAllAppSettings(String token) async {
    try {
      var response = await apiClient.get(
        '/api/user/settings',
        body: {"token": token},
      );

      Map<String, dynamic>? responseMap;

      if (response is String) {
        try {
          responseMap = jsonDecode(response) as Map<String, dynamic>?;
        } catch (e) {
          print('Error decoding response: $e');
          responseMap = null;
        }
      } else if (response is Map) {
        responseMap = Map<String, dynamic>.from(response);
      }

      bool isValidResponse =
          responseMap != null &&
          responseMap.isNotEmpty &&
          responseMap.values.any(
            (entry) =>
                entry is Map &&
                entry.containsKey('type') &&
                entry.containsKey('description'),
          );

      if (isValidResponse) {
        await apiCacheBox.put('appSettingsCache', responseMap);
      } else {
        // print('Invalid response: $responseMap');
        if (apiCacheBox.containsKey('appSettingsCache')) {
          var cachedResponse = apiCacheBox.get('appSettingsCache');

          if (cachedResponse is String) {
            try {
              return jsonDecode(cachedResponse) as Map<String, dynamic>?;
            } catch (cacheError) {
              print('Error decoding cached response: $cacheError');
              return null;
            }
          } else if (cachedResponse is Map) {
            return Map<String, dynamic>.from(cachedResponse);
          }
        }
      }

      return responseMap;
    } catch (e) {
      print('Error fetching app settings: $e');

      if (apiCacheBox.containsKey('appSettingsCache')) {
        var cachedResponse = apiCacheBox.get('appSettingsCache');

        if (cachedResponse is String) {
          try {
            return jsonDecode(cachedResponse) as Map<String, dynamic>?;
          } catch (cacheError) {
            print('Error decoding cached response: $cacheError');
            return null;
          }
        } else if (cachedResponse is Map) {
          return Map<String, dynamic>.from(cachedResponse);
        }
      }
      return null;
    }
  }
}
