import 'package:atidi_patient/api_service/api_client.dart';
import 'package:atidi_patient/models/home_model/dash_board_respone.dart';
import 'package:atidi_patient/models/home_model/home_appointment_response.dart';
import 'package:atidi_patient/models/home_model/near_by_clinics_response.dart';
import 'package:atidi_patient/models/home_model/notification_reponse.dart';
import 'package:atidi_patient/models/home_model/recent_payment_response.dart';
import 'package:atidi_patient/models/profile_model/add_user_response.dart';
import 'package:atidi_patient/models/profile_model/medical_list_response.dart';
import 'package:atidi_patient/models/profile_model/profile_update.dart';
import 'package:atidi_patient/models/profile_model/relation_response.dart';
import 'package:atidi_patient/models/userData_model/userData_reponse.dart';
import 'package:atidi_patient/utils/index.dart';

class HomeRepo {
  Future<DashBoardResponse?> getDashBoardStatus(body) async {
    try {
      var response = await apiClient.get(
        '/api/patient/getuserstats',
        body: body,
      );
      // print("Body: ${body.toString()}");
      return DashBoardResponse.fromJson(response);
    } catch (e) {
      print('Register Error : $e');
      return null;
    }
  }

  Future<NearByClinicsResponse?> getClinicsbyLocation(body) async {
    try {
      var response = await apiClient.post(
        '/api/clinic/getclinicsbylocation',
        body,
      );
      print(body.toString());
      return NearByClinicsResponse.fromJson(response);
    } catch (e) {
      print('Register Error : $e');
      return null;
    }
  }

  Future<AppointmentsResponse?> getAppointments(body) async {
    try {
      var response = await apiClient.get(
        '/api/patient/getappointments',
        body: body,
      );
      return AppointmentsResponse.fromJson(response);
    } catch (e) {
      print('Register Error : $e');
      return null;
    }
  }

  Future<RecentPaymentsResponse?> getRecentPayments(body) async {
    try {
      var response = await apiClient.post(
        '/api/payments/bills/getbillpayments',
        body,
      );
      // print(body.toString());
      return RecentPaymentsResponse.fromJson(response);
    } catch (e, stackTrace) {
      print('Register Error : $e');
      print('Stack Trace : $stackTrace');
      return null;
    }
  }

  Future<NotificationResponse?> getNotifications(body) async {
    try {
      var response = await apiClient.get(
        '/api/user/getallnotification',
        body: body,
      );
      // print("body: ${body.toString()}");
      // print("response: ${response.toString()}");
      return NotificationResponse.fromJson(response);
    } catch (e) {
      print('Register Error : $e');
      return null;
    }
  }

  Future<bool> updateNotificationStatus(body) async {
    var response = await apiClient.post(
      '/api/user/changesinglenotificationstatus',
      body,
    );

    return response["success"].toString().toLowerCase() == "true"
        ? true
        : false;
  }

  Future<bool> deleteNotification(body) async {
    var response = await apiClient.post('/api/user/deletenotification', body);

    return response["success"].toString().toLowerCase() == "true"
        ? true
        : false;
  }

  Future<UserData?> getUserData(body) async {
    try {
      var response = await apiClient.post('/api/user/getuserbyid', body);
      // print("response: ${response.toString()}");
      return UserData.fromJson(response);
    } catch (e) {
      print('Register Error : $e');
      return null;
    }
  }

  Future<ProfileUpdateResponse?> updateUserData(dynamic body) async {
    try {
      final headers = {'Authorization': 'Bearer ${splashCtrl.token}'};
      var response = await apiClient.post(
        '/api/user/userupdate',
        body,
        headers: headers,
      );
      return ProfileUpdateResponse.fromJson(response);
    } catch (e) {
      print('Update User Data Error : $e');
      return null;
    }
  }

  Future<AddUserResponse?> addUserData(dynamic body) async {
    try {
      final headers = {'Authorization': 'Bearer ${splashCtrl.token}'};
      var response = await apiClient.post(
        '/api/user/addrelateduser',
        body,
        headers: headers,
      );
      return AddUserResponse.fromJson(response);
    } catch (e) {
      print('Update User Data Error : $e');
      return null;
    }
  }

  Future<MedicalHistoryResponse?> getMedicalList(body) async {
    try {
      var response = await apiClient.post('/api/medical_history_options', body);
      return MedicalHistoryResponse.fromJson(response);
    } catch (e) {
      print('Register Error : $e');
      return null;
    }
  }

  Future<RelationResponse?> getRelationData(body) async {
    try {
      var response = await apiClient.get(
        '/api/user/getbranchesforlogin',
        body: body,
      );
      return RelationResponse.fromJson(response);
    } catch (e) {
      print('Register Error : $e');
      return null;
    }
  }

  Future<List<String>?> getClinicStates(body) async {
    try {
      var response = await apiClient.get(
        '/api/patient/getclinicstates',
        body: body,
      );
      print('Get Clinic States Response : $response');
      print('Get Clinic States Body : $body');
      if (response['success'] == true && response['data'] != null) {
        return List<String>.from(response['data']);
      }
      return null;
    } catch (e) {
      print('Get Clinic States Error : $e');
      return null;
    }
  }

  Future<List<String>?> getCitiesByState(body) async {
    try {
      var response = await apiClient.post(
        '/api/patient/getcitiesBystate',
        body,
      );
      print('Get Cities By State Response : $response');
      print('Get Cities By State Body : $body');
      if (response['success'] == true && response['data'] != null) {
        return List<String>.from(response['data']);
      }
      return null;
    } catch (e) {
      print('Get Cities By State Error : $e');
      return null;
    }
  }

  Future<bool> sendOTPToUpdate(body) async {
    var response = await apiClient.post('/api/user/sendotptouser', body);
    // print(body.toString());
    // print(response.toString());
    return response["success"].toString().toLowerCase() == "true"
        ? true
        : false;
  }

  Future<Map<String, dynamic>> verifyOTPToUpdate(body) async {
    var response = await apiClient.post('/api/user/verify/updateotp', body);
    // print(response.toString());
    final isSuccess = response["success"].toString().toLowerCase() == "true";
    return {
      "success": isSuccess,
      "message": response["message"] ?? response["msg"] ?? "",
    };
  }

  Future<Map<String, dynamic>> verify(body) async {
    var response = await apiClient.post('/api/user/verify/check', body);
    // print(body.toString());
    // print(response.toString());
    return response;
  }

  Future<Map<String, dynamic>> deleteClinicImage(body) async {
    try {
      var response = await apiClient.post('/api/clinic/deleteclinicimage', body);
      return response is Map<String, dynamic>
          ? response
          : <String, dynamic>{'success': false, 'message': 'Invalid response'};
    } catch (e) {
      print('Delete Clinic Image Error : $e');
      return {'success': false, 'message': e.toString()};
    }
  }
}
