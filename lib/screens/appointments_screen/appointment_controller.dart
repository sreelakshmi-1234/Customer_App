import 'package:atidi_patient/models/appointments_model/add_appointment_response.dart';
import 'package:atidi_patient/models/appointments_model/all_appointments_response.dart';
import 'package:atidi_patient/models/appointments_model/cancel_appointment_response.dart';
import 'package:atidi_patient/models/appointments_model/chief_complaints_response.dart';
import 'package:atidi_patient/models/appointments_model/doctors_list_response.dart'
    as doctors_list;
import 'package:atidi_patient/models/appointments_model/edit_appointment_response.dart';
import 'package:atidi_patient/models/appointments_model/follow_up_response.dart';
import 'package:atidi_patient/models/appointments_model/reschedule_appointment_response.dart';
import 'package:atidi_patient/models/appointments_model/time_slots_response.dart';
import 'package:atidi_patient/models/appointments_model/clinic_slots_response.dart'
    as clinic_slots;
import 'package:atidi_patient/repo/appointment_repo.dart';
import 'package:atidi_patient/utils/base_controller.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:get/get.dart';

class AppointmentController extends BaseController {
  final RxList<AllData> appointments = <AllData>[].obs;
  final Rx<FollowUpResponse?> followUpResponse = Rx<FollowUpResponse?>(null);
  final RxBool isLoadingAppointments = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = true.obs;
  int currentOffset = 1;
  int? totalPageCount;
  String currentStatus = "";
  String currentSearch = "";
  final RxList<ChiefData> chiefComplaintsOptions = <ChiefData>[].obs;
  final RxList<clinic_slots.Schedule> clinicSlotsOptions =
      <clinic_slots.Schedule>[].obs;
  final RxBool isLoadingChiefComplaints = false.obs;
  final RxList<doctors_list.Doctor> doctorsList = <doctors_list.Doctor>[].obs;
  final RxBool isLoadingDoctors = false.obs;
  final Rx<TimeSlotsResponse?> timeSlotsResponse = Rx<TimeSlotsResponse?>(null);
  final Rx<doctors_list.DoctorsListResponse?> doctorsResponse =
      Rx<doctors_list.DoctorsListResponse?>(null);
  final RxBool isLoadingTimeSlots = false.obs;

  Future<AllAppointmentsResponse?> getAllAppointments({
    bool reset = false,
    String? status,
    String? search,
  }) async {
    if (status != null) {
      currentStatus = status;
    }
    if (search != null) {
      currentSearch = search;
    }
    if (reset) {
      if (!isLoadingAppointments.value) {
        appointments.clear();
        isLoadingAppointments.value = true;
      }

      currentOffset = 1;
      hasMore.value = true;
      totalPageCount = null;
      isLoadingMore.value = false;
    } else {
      if (isLoadingAppointments.value) {
        if (status != null && status != currentStatus) {
          currentStatus = status;
        }
        return null;
      }

      isLoadingAppointments.value = true;
    }
    AllAppointmentsResponse? response;

    var body = {
      "token": splashCtrl.token,
      "offset": currentOffset,
      if (currentStatus.isNotEmpty) "status": currentStatus,
      if (currentSearch.isNotEmpty) "search": currentSearch,
    };
    try {
      response = await AppointmentRepo().getAllAppointments(body);
      if (response != null) {
        appointments.value = response.data ?? [];
        totalPageCount = response.pageCount;
        final newData = response.data ?? [];
        if (newData.isNotEmpty) {
          currentOffset++;
          hasMore.value = true;
        } else {
          hasMore.value = false;
        }
      } else {
        hasMore.value = false;
      }
    } catch (e) {
      print(" Error fetching appointments: $e");
      hasMore.value = false;
      isLoadingAppointments.value = false;
      return null;
    } finally {
      isLoadingAppointments.value = false;
    }
    update();
    return response;
  }

  Future<void> loadMoreAppointments() async {
    if (isLoadingMore.value || isLoadingAppointments.value) {
      return;
    }

    if (!hasMore.value) {
      return;
    }

    isLoadingMore.value = true;
    try {
      var body = {
        "token": splashCtrl.token,
        "offset": currentOffset,
        if (currentStatus.isNotEmpty) "status": currentStatus,
        if (currentSearch.isNotEmpty) "search": currentSearch,
      };

      final response = await AppointmentRepo().getAllAppointments(body);

      if (response != null) {
        final newData = response.data ?? [];
        final dataLength = newData.length;
        if (response.pageCount != null) {
          totalPageCount = response.pageCount;
        }
        if (dataLength > 0) {
          appointments.addAll(newData);
          currentOffset++;
          hasMore.value = true;
        } else {
          hasMore.value = false;
          // print("Stopping pagination.");
        }
      } else {
        hasMore.value = false;
        // print("Stopping pagination.");
      }
    } catch (e) {
      print(" Error loading more appointments: $e");
      hasMore.value = false;
    } finally {
      isLoadingMore.value = false;
    }
    update();
  }

  Future<FollowUpResponse?> getFollowUpDetails({int? branchId}) async {
    isLoadingAppointments.value = true;
    FollowUpResponse? response;
    var body = {"token": splashCtrl.token, "branch_id": branchId};
    try {
      response = await AppointmentRepo().getFollowUpDetails(body);
      followUpResponse.value = response;
      isLoadingAppointments.value = false;
    } catch (e) {
      print(" Error fetching follow up details: $e");
      isLoadingAppointments.value = false;
      return null;
    } finally {
      isLoadingAppointments.value = false;
    }
    update();
    return response;
  }

  void resetPagination() {
    currentOffset = 1;
    hasMore.value = true;
    totalPageCount = null;
    appointments.clear();
  }

  void clearAppointmentsForTabChange(String status) {
    isLoadingAppointments.value = true;
    appointments.clear();
    currentStatus = status;
    currentOffset = 1;
    hasMore.value = true;
    totalPageCount = null;
    isLoadingMore.value = false;
  }

  void setSearchQuery(String search) {
    currentSearch = search.trim();
  }

  Future<void> getChiefComplaints({int? clinicId}) async {
    isLoadingChiefComplaints.value = true;
    Map<String, dynamic> body = <String, dynamic>{"token": splashCtrl.token};
    if (clinicId != null) {
      body["clinic_id"] = clinicId;
    }
    try {
      final response = await AppointmentRepo().getChiefComplaints(body);
      if (response != null && response.data != null) {
        chiefComplaintsOptions.value = response.data!;
      }
    } catch (e) {
      print(" Error fetching chief complaints: $e");
    } finally {
      isLoadingChiefComplaints.value = false;
    }
    update();
  }

  Future<void> getAllDoctors({int? branchId}) async {
    isLoadingDoctors.value = true;
    Map<String, dynamic> body = {"token": splashCtrl.token};
    if (branchId != null) {
      body["branch_id"] = branchId;
    }
    try {
      final response = await AppointmentRepo().getAllDoctors(body);
      if (response != null) {
        doctorsResponse.value = response;
        doctorsList.value = response.doctors ?? [];
      }
    } catch (e) {
      print(" Error fetching doctors: $e");
    } finally {
      isLoadingDoctors.value = false;
    }
    update();
  }

  Future<void> getTimeSlots({
    required int doctorId,
    required String date,
  }) async {
    isLoadingTimeSlots.value = true;
    Map<String, dynamic> body = {
      "token": splashCtrl.token,
      "doctor_id": doctorId,
      "date": date,
    };
    try {
      final response = await AppointmentRepo().getTimeSlots(body);
      timeSlotsResponse.value = response;
    } catch (e) {
      print(" Error fetching time slots: $e");
      timeSlotsResponse.value = null;
    } finally {
      isLoadingTimeSlots.value = false;
    }
    update();
  }

  Future<void> getClinicSlots({
    required int clinicId,
    required String date,
  }) async {
    isLoadingTimeSlots.value = true;
    Map<String, dynamic> body = {
      "token": splashCtrl.token,
      "clinic_id": clinicId,
      "date": date,
    };
    try {
      final response = await AppointmentRepo().getClinicSlots(body);
      clinicSlotsOptions.value =
          response?.schedule ?? <clinic_slots.Schedule>[];
    } catch (e) {
      print(" Error fetching clinic slots: $e");
      clinicSlotsOptions.value = <clinic_slots.Schedule>[];
    } finally {
      isLoadingTimeSlots.value = false;
    }
    update();
  }

  Future<AddAppointmentResponse?> addAppointment({
    required int userId,
    required int branchId,
    required int doctorId,
    required String appointmentDate,
    required String appointmentTimeSlot,
    required String appointmentType,
    int? followUpId,
    required List<int> chiefComplaintsIds,
    required List<int> medicalHistoryIds,
    required String phoneNumber,
    required String email,
    String otherChiefComplaints = '',
    String otherMedicalHistory = '',
    int? appointmentId,
  }) async {
    isLoadingAppointments.value = true;
    try {
      final chiefComplaintsIdString = chiefComplaintsIds.isEmpty
          ? '[]'
          : '[${chiefComplaintsIds.join(',')}]';
      final body = <String, dynamic>{
        "token": splashCtrl.token,
        "appointment_id": appointmentId,
        "user_id": userId,
        "branch_id": branchId,
        "doctor_id": doctorId,
        "appointment_date": appointmentDate,
        "appointment_time_slot": appointmentTimeSlot,
        "appointment_type": appointmentType,
        if (followUpId != null) "follow_up_id": followUpId,
        "chief_complaints_id": chiefComplaintsIdString,
        "medical_history": medicalHistoryIds,
        "reason_to_visit": "",
        "phone_number": phoneNumber,
        "email": email,
        "other_chief_complaints": otherChiefComplaints,
        "other_medical_history": otherMedicalHistory,
      };

      final response = await AppointmentRepo().addAppointment(body);
      isLoadingAppointments.value = false;
      return response;
    } catch (e) {
      print(" Error adding appointment: $e");
      isLoadingAppointments.value = false;
      return null;
    } finally {
      isLoadingAppointments.value = false;
    }
  }

  Future<RescheduleAppointmentResponse?> rescheduleAppointment({
    required int appointmentId,
    required String rescheduledDate,
    required String rescheduledTimeSlot,
  }) async {
    isLoadingAppointments.value = true;
    try {
      final body = <String, dynamic>{
        "token": splashCtrl.token,
        "appointment_id": appointmentId,
        "rescheduled_date": rescheduledDate,
        "rescheduled_time_slot": rescheduledTimeSlot,
        "status": 2,
      };
      final response = await AppointmentRepo().rescheduleAppointment(body);
      isLoadingAppointments.value = false;
      return response;
    } catch (e) {
      print(" Error rescheduling appointment: $e");
      isLoadingAppointments.value = false;
      return null;
    } finally {
      isLoadingAppointments.value = false;
    }
  }

  Future<CancelAppointmentResponse?> cancelAppointment({
    required int appointmentId,
  }) async {
    isLoadingAppointments.value = true;
    try {
      final body = <String, dynamic>{
        "token": splashCtrl.token,
        "appointment_id": appointmentId,
        "status": 5,
      };
      final response = await AppointmentRepo().cancelAppointment(body);
      isLoadingAppointments.value = false;
      return response;
    } catch (e) {
      print(" Error cancelling appointment: $e");
      isLoadingAppointments.value = false;
      return null;
    } finally {
      isLoadingAppointments.value = false;
    }
  }

  Future<EditBookAppointmentResponse?> getAppointment({
    int? appointmentId,
  }) async {
    isLoadingAppointments.value = true;
    try {
      final body = <String, dynamic>{
        "token": splashCtrl.token,
        "appointment_id": appointmentId,
      };
      final response = await AppointmentRepo().getAppointment(body);
      isLoadingAppointments.value = false;
      return response;
    } catch (e) {
      print(" Error fetching appointment: $e");
      isLoadingAppointments.value = false;
      return null;
    } finally {
      isLoadingAppointments.value = false;
    }
  }
}
