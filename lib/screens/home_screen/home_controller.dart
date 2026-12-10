import 'package:atidi_patient/models/home_model/dash_board_respone.dart';
import 'package:atidi_patient/models/home_model/home_appointment_response.dart';
import 'package:atidi_patient/models/home_model/near_by_clinics_response.dart';
import 'package:atidi_patient/models/home_model/notification_reponse.dart';
import 'package:atidi_patient/models/home_model/recent_payment_response.dart';
import 'package:atidi_patient/models/home_model/view_clinic_response.dart';
import 'package:atidi_patient/models/profile_model/medical_list_response.dart';
import 'package:atidi_patient/repo/appointment_repo.dart';
import 'package:atidi_patient/repo/home_repo.dart';
import 'package:atidi_patient/utils/base_controller.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/toast_utils.dart';
import 'package:get/get.dart';

class HomeController extends BaseController {
  Rx<DashBoardResponse?> dashBoardResponse = Rx<DashBoardResponse?>(null);
  Rx<List<UpcomingAppointment>?> upcomingAppointments =
      Rx<List<UpcomingAppointment>?>(null);
  Rx<List<RecentlyCompletedAppointment>?> recentlyCompletedAppointments =
      Rx<List<RecentlyCompletedAppointment>?>(null);
  Rx<List<ActiveMedication>?> activeMedications = Rx<List<ActiveMedication>?>(
    null,
  );
  Rx<List<Payment>?> recentPayments = Rx<List<Payment>?>(null);
  Rx<List<Payment>?> billPayments = Rx<List<Payment>?>(null);
  Rx<List<Notification>?> notifications = Rx<List<Notification>?>(null);
  Rx<List<MedicalHistory>?> medicalList = Rx<List<MedicalHistory>?>(null);
  Rx<NotificationResponse?> notificationResponse = Rx<NotificationResponse?>(
    null,
  );
  bool _isFetchingAppointments = false;
  Rx<List<Clinic>?> clinicsResponse = Rx<List<Clinic>?>(null);
  Rx<ViewClinicsResponse?> viewClinicsResponse = Rx<ViewClinicsResponse?>(null);
  RxBool isLoadingClinics = false.obs;
  RxBool isLoadingMoreClinics = false.obs;
  RxInt currentClinicsOffset = 1.obs;
  RxBool hasMoreClinics = true.obs;
  RxBool isLoadingAppointments = false.obs;
  RxList<String> statesList = <String>[].obs;
  RxList<String> citiesList = <String>[].obs;
  RxBool isLoadingStates = false.obs;
  RxBool isLoadingCities = false.obs;
  RxBool isHelpSupportExpanded = false.obs;

  Future<DashBoardResponse?> getDashBoardStatus() async {
    isLoading.value = true;
    DashBoardResponse? response;
    var body = {"token": splashCtrl.token};
    try {
      response = await HomeRepo().getDashBoardStatus(body);
      dashBoardResponse.value = response;
      // print("response: ${response?.toJson()}");
    } catch (e) {
      isLoading.value = false;
      return null;
    } finally {
      isLoading.value = false;
    }
    update();
    return response;
  }

  Future<NearByClinicsResponse?> getClinicsbyLocation({
    String? search,
    bool loadMore = false,
    String? state,
    String? city,
  }) async {
    if (!splashCtrl.isLogin ||
        splashCtrl.token.isEmpty ||
        splashCtrl.token == "null") {
      return null;
    }

    if (loadMore) {
      if (isLoadingMoreClinics.value || !hasMoreClinics.value) {
        return null;
      }
      isLoadingMoreClinics.value = true;
    } else {
      clinicsResponse.value = null;
      isLoadingClinics.value = true;
      currentClinicsOffset.value = 1;
      hasMoreClinics.value = true;
    }

    final bool hasFilter = state != null || city != null;

    if (!hasFilter) {
      await locationCtrl.fetchCurrentLocation();
      if (locationCtrl.userLatitude == 0.0 ||
          locationCtrl.userLongitude == 0.0) {
        print(
          "Location not available yet - lat: ${locationCtrl.userLatitude}, lng: ${locationCtrl.userLongitude}",
        );
        isLoadingClinics.value = false;
        return null;
      }
    }

    NearByClinicsResponse? response;
    var body = {
      if (!hasFilter) "latitude": locationCtrl.userLatitude,
      if (!hasFilter) "longitude": locationCtrl.userLongitude,
      "token": splashCtrl.token,
      "search": search,
      "offset": currentClinicsOffset.value,
      if (state != null) "state": state,
      if (city != null) "city": city,
    };
    try {
      response = await HomeRepo().getClinicsbyLocation(body);

      if (loadMore) {
        final newClinics = response?.clinics ?? [];
        if (newClinics.isEmpty) {
          hasMoreClinics.value = false;
        } else {
          final currentClinics = clinicsResponse.value ?? [];
          clinicsResponse.value = [...currentClinics, ...newClinics];
          currentClinicsOffset.value++;
        }
      } else {
        clinicsResponse.value = response?.clinics;
        if (response?.clinics == null || response!.clinics!.isEmpty) {
          hasMoreClinics.value = false;
        } else {
          currentClinicsOffset.value = 2;
          hasMoreClinics.value = true;
        }
      }
    } catch (e) {
      print(" Error fetching clinics: $e");
      if (loadMore) {
        isLoadingMoreClinics.value = false;
      } else {
        isLoadingClinics.value = false;
      }
      return null;
    } finally {
      if (loadMore) {
        isLoadingMoreClinics.value = false;
      } else {
        isLoadingClinics.value = false;
      }
    }
    update();
    return response;
  }

  Future<void> loadMoreClinics({
    String? search,
    String? state,
    String? city,
  }) async {
    if (hasMoreClinics.value &&
        !isLoadingMoreClinics.value &&
        !isLoadingClinics.value) {
      await getClinicsbyLocation(
        search: search,
        loadMore: true,
        state: state,
        city: city,
      );
    }
  }

  Future<AppointmentsResponse?> getAppointments() async {
    if (!splashCtrl.isLogin ||
        splashCtrl.token.isEmpty ||
        splashCtrl.token == "null") {
      return null;
    }
    if (_isFetchingAppointments) {
      print("Already fetching appointments, skipping duplicate call");
      return null;
    }

    _isFetchingAppointments = true;
    isLoadingAppointments.value = true;
    AppointmentsResponse? response;
    var body = {"token": splashCtrl.token};
    try {
      response = await HomeRepo().getAppointments(body);
      upcomingAppointments.value = response?.upcomingAppointments;
      recentlyCompletedAppointments.value =
          response?.recentlyCompletedAppointments;
      activeMedications.value = response?.activeMedications;
    } catch (e) {
      print(" Error fetching appointments: $e");
      _isFetchingAppointments = false;
      isLoadingAppointments.value = false;
      return null;
    } finally {
      _isFetchingAppointments = false;
      isLoadingAppointments.value = false;
    }
    update();
    return response;
  }

  Future<RecentPaymentsResponse?> getRecentPayments({int? billId}) async {
    if (!splashCtrl.isLogin ||
        splashCtrl.token.isEmpty ||
        splashCtrl.token == "null") {
      return null;
    }
    isLoadingAppointments.value = true;
    RecentPaymentsResponse? response;
    var body = {"token": splashCtrl.token, "bill_id": billId};
    try {
      response = await HomeRepo().getRecentPayments(body);
      if (billId != null) {
        billPayments.value = response?.payments;
      } else {
        recentPayments.value = response?.payments;
      }
    } catch (e) {
      print(" Error fetching recent payments: $e");
      isLoadingAppointments.value = false;
      return null;
    } finally {
      isLoadingAppointments.value = false;
    }
    update();
    return response;
  }

  Future<NotificationResponse?> getNotifications() async {
    isLoadingAppointments.value = true;
    NotificationResponse? response;
    var body = {"token": splashCtrl.token};
    try {
      response = await HomeRepo().getNotifications(body);
      notifications.value = response?.notifications;
      notificationResponse.value = response;
    } catch (e) {
      print(" Error fetching notifications: $e");
      isLoadingAppointments.value = false;
      return null;
    } finally {
      isLoadingAppointments.value = false;
    }
    update();
    return response;
  }

  Future<bool> updateNotificationStatus(int notificationId) async {
    bool response;
    var body = {"id": notificationId, "token": splashCtrl.token};
    try {
      response = await HomeRepo().updateNotificationStatus(body);
    } catch (e) {
      // debugPrint(e.toString());
      return false;
    }
    update();
    return response;
  }

  Future<bool> deleteNotification({int? notificationId}) async {
    bool response;
    var body = {"id": notificationId, "token": splashCtrl.token};
    try {
      response = await HomeRepo().deleteNotification(body);
      if (response) {
        notifications.value = notifications.value
            ?.where((notification) => notification.id != notificationId)
            .toList();
        successToast(message: "Notification deleted successfully");
      }
    } catch (e) {
      // debugPrint(e.toString());
      return false;
    }
    update();
    return response;
  }

  Future<MedicalHistoryResponse?> getMedicalList() async {
    isLoadingAppointments.value = true;
    MedicalHistoryResponse? response;
    var body = {"token": splashCtrl.token};
    try {
      response = await HomeRepo().getMedicalList(body);
      medicalList.value = response?.data;
    } catch (e) {
      print(" Error fetching medical list: $e");
      isLoadingAppointments.value = false;
      return null;
    } finally {
      isLoadingAppointments.value = false;
    }
    update();
    return response;
  }

  Future<ViewClinicsResponse?> getViewClinics({int? branchId}) async {
    isLoadingAppointments.value = true;
    ViewClinicsResponse? response;
    var body = {
      "token": splashCtrl.token,
      "userType": "doctors",
      "branch_id": branchId,
    };
    try {
      response = await AppointmentRepo().getViewClinics(body);
      viewClinicsResponse.value = response;
      // print("viewClinicsResponse: ${response?.toJson()}");
      isLoadingAppointments.value = false;
    } catch (e) {
      print(" Error fetching view clinics: $e");
      isLoadingAppointments.value = false;
      return null;
    } finally {
      isLoadingAppointments.value = false;
    }
    update();
    return response;
  }

  Future<List<String>?> getClinicStates() async {
    if (!splashCtrl.isLogin ||
        splashCtrl.token.isEmpty ||
        splashCtrl.token == "null") {
      return null;
    }
    isLoadingStates.value = true;
    List<String>? response;
    var body = {"token": splashCtrl.token};
    try {
      response = await HomeRepo().getClinicStates(body);
      if (response != null) {
        statesList.value = response;
      }
    } catch (e) {
      print(" Error fetching clinic states: $e");
      isLoadingStates.value = false;
      return null;
    } finally {
      isLoadingStates.value = false;
    }
    update();
    return response;
  }

  Future<List<String>?> getCitiesByState(String state) async {
    if (!splashCtrl.isLogin ||
        splashCtrl.token.isEmpty ||
        splashCtrl.token == "null") {
      return null;
    }
    isLoadingCities.value = true;
    List<String>? response;
    var body = {"token": splashCtrl.token, "state": state};
    try {
      response = await HomeRepo().getCitiesByState(body);
      if (response != null) {
        citiesList.value = response;
      }
    } catch (e) {
      print(" Error fetching cities by state: $e");
      isLoadingCities.value = false;
      return null;
    } finally {
      isLoadingCities.value = false;
    }
    update();
    return response;
  }
}
