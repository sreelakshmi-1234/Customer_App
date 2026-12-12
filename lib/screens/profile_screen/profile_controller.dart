import 'package:atidi_patient/api_service/dio_client.dart';
import 'package:atidi_patient/models/profile_model/add_user_response.dart';
import 'package:atidi_patient/models/profile_model/profile_update.dart';
import 'package:atidi_patient/models/profile_model/relation_response.dart';
import 'package:atidi_patient/models/userData_model/userData_reponse.dart';
import 'package:atidi_patient/repo/auth_repo.dart';
import 'package:atidi_patient/repo/home_repo.dart';
import 'package:atidi_patient/screens/auth_screens/splash_screen.dart';
import 'package:atidi_patient/utils/base_controller.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/toast_utils.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart' as dio;

class ProfileController extends BaseController {
  Rx<UserData?> userData = Rx<UserData?>(null);
  RxBool isRelationsExpanded = false.obs;
  Rx<ProfileUpdateResponse?> profileUpdateResponse = Rx<ProfileUpdateResponse?>(
    null,
  );
  Rx<List<Relation>?> relationData = Rx<List<Relation>?>(null);
  bool isSwitched = false;
  Future<UserData?> getUserData() async {
    isLoading.value = true;
    UserData? response;
    var body = {"token": splashCtrl.token};
    try {
      response = await HomeRepo().getUserData(body);
      userData.value = response;
      if (response != null) {
        splashCtrl.changeUser(response.toJson());
      }
    } catch (e) {
      print(" Error fetching user data: $e");
      isLoading.value = false;
      return null;
    } finally {
      isLoading.value = false;
    }
    update();
    return response;
  }

  Future<ProfileUpdateResponse?> saveOrUpdateProfile({
    required String fullName,
    required String dob,
    required String gender,
    required String phoneNumber,
    String? phoneCountryCode,
    String? alternatePhoneNumber,
    String? alternatePhoneCountryCode,
    required String email,
    String? bloodGroup,
    String? occupation,
    required String originCountry,
    required String country,
    String? permanentAddress,
    String? address,
    required int isNri,
    required List<int> medicalHistoryIds,
    String? profilePhotoPath,
  }) async {
    isLoading.value = true;
    ProfileUpdateResponse? response;
    try {
      final formData = dio.FormData();
      formData.fields.addAll([
        MapEntry('full_name', fullName),
        MapEntry('age', dob),
        MapEntry('gender', gender.toLowerCase()),
        MapEntry('phone_number', phoneNumber),
        MapEntry('email', email),
        MapEntry('origin_country', originCountry),
        MapEntry('country', country),
        MapEntry('is_nri', isNri.toString()),
      ]);
      if (phoneCountryCode != null && phoneCountryCode.isNotEmpty) {
        formData.fields.add(MapEntry('phone_country_code', phoneCountryCode));
      }
      if (alternatePhoneNumber != null && alternatePhoneNumber.isNotEmpty) {
        formData.fields.add(
          MapEntry('alternate_phone_number', alternatePhoneNumber),
        );
      }
      if (alternatePhoneCountryCode != null &&
          alternatePhoneCountryCode.isNotEmpty) {
        formData.fields.add(
          MapEntry(
            'alternate_phone_number_country_code',
            alternatePhoneCountryCode,
          ),
        );
      }
      if (bloodGroup != null && bloodGroup.isNotEmpty) {
        formData.fields.add(MapEntry('blood_group', bloodGroup));
      }
      if (occupation != null && occupation.isNotEmpty) {
        formData.fields.add(MapEntry('occupation', occupation));
      }
      if (permanentAddress != null && permanentAddress.isNotEmpty) {
        formData.fields.add(MapEntry('permenant_address', permanentAddress));
      }
      if (address != null && address.isNotEmpty) {
        formData.fields.add(MapEntry('address', address));
      }
      if (medicalHistoryIds.isNotEmpty) {
        for (var id in medicalHistoryIds) {
          formData.fields.add(MapEntry('medical_history[]', id.toString()));
        }
      }
      if (profilePhotoPath != null && profilePhotoPath.isNotEmpty) {
        formData.files.add(
          MapEntry(
            'profile_photo',
            await dio.MultipartFile.fromFile(
              profilePhotoPath,
              filename: profilePhotoPath.split('/').last,
            ),
          ),
        );
      }
      // print('formData: ${formData.fields.toString()}');
      response = await HomeRepo().updateUserData(formData);
      // print('response: ${response?.toJson()}');
      if (response?.success == true) {
        await getUserData();
      }
      profileUpdateResponse.value = response;
    } catch (e) {
      print(" Error saving/updating profile: $e");
      isLoading.value = false;
      return null;
    } finally {
      isLoading.value = false;
    }
    update();
    return response;
  }

  Future<AddUserResponse?> addProfile({
    required String fullName,
    required String dob,
    required String gender,
    required String phoneNumber,
    String? phoneCountryCode,
    required String relation,
    String? alternatePhoneNumber,
    String? alternatePhoneCountryCode,
    required String email,
    String? bloodGroup,
    String? occupation,
    required String originCountry,
    required String country,
    String? permanentAddress,
    String? currentAddress,
    required int isNri,
    String? profilePhotoPath,
  }) async {
    isLoading.value = true;
    AddUserResponse? response;
    try {
      final formData = dio.FormData();
      formData.fields.addAll([
        MapEntry('full_name', fullName),
        MapEntry('dob', dob), // Format: YYYY-MM-DD
        MapEntry('gender', gender.toLowerCase()),
        MapEntry('phone_number', phoneNumber),
        MapEntry('relation', relation.toLowerCase()),
        MapEntry('email', email),
        MapEntry('origin_country', originCountry),
        MapEntry('country', country),
        MapEntry('is_nri', isNri.toString()),
      ]);
      if (phoneCountryCode != null && phoneCountryCode.isNotEmpty) {
        formData.fields.add(MapEntry('phone_country_code', phoneCountryCode));
      }

      if (alternatePhoneNumber != null && alternatePhoneNumber.isNotEmpty) {
        formData.fields.add(
          MapEntry('alternate_phone_number', alternatePhoneNumber),
        );
      }
      if (alternatePhoneCountryCode != null &&
          alternatePhoneCountryCode.isNotEmpty) {
        formData.fields.add(
          MapEntry(
            'alternate_phone_number_country_code',
            alternatePhoneCountryCode,
          ),
        );
      }
      if (bloodGroup != null && bloodGroup.isNotEmpty) {
        formData.fields.add(MapEntry('blood_group', bloodGroup));
      }
      if (occupation != null && occupation.isNotEmpty) {
        formData.fields.add(MapEntry('occupation', occupation));
      }
      if (permanentAddress != null && permanentAddress.isNotEmpty) {
        formData.fields.add(MapEntry('permanentAddress', permanentAddress));
      }
      if (currentAddress != null && currentAddress.isNotEmpty) {
        formData.fields.add(MapEntry('currentAddress', currentAddress));
      }

      if (profilePhotoPath != null && profilePhotoPath.isNotEmpty) {
        formData.files.add(
          MapEntry(
            'profile_photo',
            await dio.MultipartFile.fromFile(
              profilePhotoPath,
              filename: profilePhotoPath.split('/').last,
            ),
          ),
        );
      }
      // print('formData: ${formData.fields.toString()}');
      response = await HomeRepo().addUserData(formData);
      // print('response: ${response?.toJson()}');
    } catch (e) {
      print(" Error adding profile: $e");
      isLoading.value = false;
      return null;
    } finally {
      isLoading.value = false;
    }
    update();
    return response;
  }

  Future<RelationResponse?> getRelationData() async {
    isLoading.value = true;
    RelationResponse? response;
    var body = {"token": splashCtrl.token};
    try {
      response = await HomeRepo().getRelationData(body);
      relationData.value = response?.relations;
    } catch (e) {
      print(" Error fetching relation data: $e");
      isLoading.value = false;
      return null;
    } finally {
      isLoading.value = false;
    }
    update();
    return response;
  }

  Future<bool> switchRelationUser(Relation relation) async {
    if (relation.id == null) {
      warningToast(message: 'Relation id not found.');
      return false;
    }

    if (userData.value?.id == relation.id) {
      warningToast(message: 'Selected user is already active.');
      return false;
    }
    final primaryId = splashCtrl.primaryUserId;
    final bool isPrimaryUser = primaryId != null && primaryId == relation.id;
    try {
      showLoader(barrierDismissible: false);
      final body = {'token': splashCtrl.token, 'selected_user_id': relation.id};
      final response = await AuthRepo().changeRelation(body);
      if (response != null) {
        final didSucceed =
            (response.success ?? false) ||
            response.success.toString().toLowerCase() == 'true';
        final newToken = (response.authToken ?? '').trim();
        if (didSucceed) {
          if (newToken.isNotEmpty) {
            splashCtrl.changeToken(newToken);
            if (isPrimaryUser) {
              splashCtrl.changePrimaryToken(newToken);
            }
            if (response.message != null && response.message!.isNotEmpty) {
              successToast(message: 'Switched successfully');
            }
            isSwitched = true;
          } else {
            final fallbackToken = splashCtrl.primaryToken.trim();
            if (fallbackToken.isNotEmpty) {
              splashCtrl.changeToken(fallbackToken);
              if (isPrimaryUser || splashCtrl.primaryUserId == null) {
                splashCtrl.changePrimaryUserId(relation.id);
              }
              if (response.message != null && response.message!.isNotEmpty) {
                successToast(message: 'Switched successfully');
              }
              isSwitched = true;
            } else {
              warningToast(
                message: response.message ?? 'Failed to restore user token',
              );
            }
          }
        } else {
          warningToast(message: response.message ?? 'Failed to switch user');
        }
      } else {
        warningToast(message: 'Failed to switch user');
      }
    } catch (e) {
      print(' Error switching relation: $e');
      warningToast(message: 'Something went wrong while switching user');
    } finally {
      stopLoader();
    }

    if (isSwitched) {
      await DioClient.instance.setAuthToken(splashCtrl.token);
      isRelationsExpanded.value = false;
      successToast(message: 'Switched successfully');
      Future.delayed(const Duration(milliseconds: 200), () {
        Get.offAll(() => const SplashScreen());
      });
    }

    return isSwitched;
  }

  Future<bool> sendOTPToUpdate({String? email, String? phone}) async {
    bool response;
    var body = {"token": splashCtrl.token};
    if (email != null) {
      body["email"] = email;
    }
    if (phone != null) {
      body["phone"] = phone;
    }
    try {
      isLoading.value = true;
      response = await HomeRepo().sendOTPToUpdate(body);
    } catch (e) {
      print(" Error sending OTP to update: $e");
      isLoading.value = false;
      return false;
    } finally {
      isLoading.value = false;
    }
    return response;
  }

  Future<Map<String, dynamic>> verifyOTPToUpdate(String otp) async {
    var body = {"token": splashCtrl.token, "otp": otp};
    try {
      isLoading.value = true;
      final response = await HomeRepo().verifyOTPToUpdate(body);
      return response;
    } catch (e) {
      print(" Error verifying OTP to update: $e");
      isLoading.value = false;
      return {
        "success": false,
        "message": "OTP verification failed. Please try again.",
      };
    } finally {
      isLoading.value = false;
    }
  }

  Future<Map<String, dynamic>> deleteProfileImage({
    required String imagePath,
    required int userId,
  }) async {
    var body = {
      'token': splashCtrl.token,
      'imagepath': imagePath,
      'type': 'profile',
      'user_id': userId,
    };
    try {
      isLoading.value = true;
      final response = await HomeRepo().deleteClinicImage(body);
      final isSuccess = response['success']?.toString().toLowerCase() == 'true';
      if (isSuccess) {
        await getUserData();
      }
      return {
        'success': isSuccess,
        'message': response['message'] ?? response['msg'] ?? '',
      };
    } catch (e) {
      print('Error deleting profile image: $e');
      return {'success': false, 'message': e.toString()};
    } finally {
      isLoading.value = false;
    }
  }

  Future<Map<String, dynamic>> verify(
    String type,
    String value, {
    String? phoneCountryCode,
  }) async {
    var body = {
      "token": splashCtrl.token,
      "type": type,
      "value": value,
      if (phoneCountryCode != null) "phone_country_code": phoneCountryCode,
    };
    try {
      isLoading.value = true;
      final response = await HomeRepo().verify(body);
      final isSuccess = response["success"].toString().toLowerCase() == "true";
      return {
        "success": isSuccess,
        "message": response["message"] ?? response["msg"] ?? "",
      };
    } catch (e) {
      print(" Error verifying: $e");
      isLoading.value = false;
      return {
        "success": false,
        "message": "Verification failed. Please try again.",
      };
    } finally {
      isLoading.value = false;
    }
  }
}
