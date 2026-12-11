import 'package:atidi_patient/models/appointments_model/edit_appointment_response.dart';
import 'package:atidi_patient/models/home_model/dash_board_respone.dart'
    as dashboard;
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/toast_utils.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppointmentDetailsController extends GetxController {
  final bool isBooking;
  final bool isReschedule;
  final Data? appointmentData;
  final int? branchId;
  final int? clinicId;
  final int? preSelectedDoctorId;
  final String? preSelectedDoctorName;
  final String? preSelectedDate;
  final String? preSelectedTimeSlot;

  AppointmentDetailsController({
    required this.isBooking,
    required this.isReschedule,
    this.appointmentData,
    this.branchId,
    this.clinicId,
    this.preSelectedDoctorId,
    this.preSelectedDoctorName,
    this.preSelectedDate,
    this.preSelectedTimeSlot,
  });

  final RxString patientName = ''.obs;
  final RxString patientType = ''.obs;
  final RxString phoneNumber = ''.obs;
  final RxString emailAddress = ''.obs;

  final RxnString selectedAppointmentType = RxnString();
  final RxString appointmentTypeError = ''.obs;
  final RxString appointmentDate = ''.obs;
  final RxString originalAppointmentDate = ''.obs;
  final RxString originalAppointmentTime = ''.obs;

  final RxnInt selectedDoctorId = RxnInt();
  final RxString selectedDoctorName = ''.obs;
  final RxBool isDoctorsExpanded = false.obs;
  final RxString doctorsSearchQuery = ''.obs;
  final RxBool isLoadingDoctors = false.obs;

  final RxnString selectedTimeSlot = RxnString();
  final RxString selectedTimeSlotName = ''.obs;
  final RxBool isTimeSlotsExpanded = false.obs;
  final RxBool isLoadingTimeSlots = false.obs;

  final RxList<int> selectedChiefComplaintIds = <int>[].obs;
  final RxList<String> selectedChiefComplaints = <String>[].obs;
  final Map<int, String> complaintIdToNameMap = <int, String>{};
  final RxBool isChiefComplaintsExpanded = false.obs;
  final RxBool isChiefComplaintsShowAll = false.obs;
  final RxString chiefComplaintsSearchQuery = ''.obs;
  final RxBool isLoadingChiefComplaints = false.obs;
  final TextEditingController othersChiefComplaintController =
      TextEditingController();

  final RxList<String> selectedMedicalHistories = <String>[].obs;
  final RxBool isMedicalHistoryExpanded = false.obs;
  final RxBool isMedicalHistoryShowAll = false.obs;
  final RxString medicalHistorySearchQuery = ''.obs;
  final RxBool isLoadingMedicalHistoryOptions = false.obs;
  final TextEditingController othersMedicalHistoryController =
      TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController patientTypeController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController appointmentTypeController =
      TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController doctorController = TextEditingController();
  final TextEditingController doctorsSearchController = TextEditingController();
  final TextEditingController chiefComplaintsSearchController =
      TextEditingController();
  final TextEditingController medicalHistorySearchController =
      TextEditingController();

  @override
  void onInit() {
    super.onInit();
    _initializeDefaultDate();
    _loadInitialData();
  }

  @override
  void onClose() {
    nameController.dispose();
    patientTypeController.dispose();
    appointmentTypeController.dispose();
    phoneController.dispose();
    emailController.dispose();
    doctorController.dispose();
    dateController.dispose();
    chiefComplaintsSearchController.dispose();
    medicalHistorySearchController.dispose();
    othersChiefComplaintController.dispose();
    othersMedicalHistoryController.dispose();
    doctorsSearchController.dispose();

    patientName.close();
    patientType.close();
    phoneNumber.close();
    emailAddress.close();
    appointmentDate.close();
    isChiefComplaintsExpanded.close();
    isChiefComplaintsShowAll.close();
    isMedicalHistoryExpanded.close();
    isMedicalHistoryShowAll.close();
    selectedChiefComplaints.close();
    selectedMedicalHistories.close();
    chiefComplaintsSearchQuery.close();
    medicalHistorySearchQuery.close();
    isLoadingChiefComplaints.close();
    isDoctorsExpanded.close();
    doctorsSearchQuery.close();
    isLoadingDoctors.close();
    selectedDoctorName.close();
    selectedDoctorId.close();
    isTimeSlotsExpanded.close();
    selectedTimeSlot.close();
    selectedTimeSlotName.close();
    isLoadingTimeSlots.close();
    originalAppointmentTime.close();
    originalAppointmentDate.close();
    selectedAppointmentType.close();
    appointmentTypeError.close();
    super.onClose();
  }

  void _initializeDefaultDate() {
    final today = DateTime.now();
    final formattedDate = '${today.day} / ${today.month} / ${today.year}';
    appointmentDate.value = formattedDate;
    dateController.text = formattedDate;
  }

  void _loadInitialData() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (isBooking) {
        await loadDataForBooking();
      } else if (appointmentData != null) {
        await loadDataForEditing();
      }
    });
  }

  Future<void> loadDataForBooking() async {
    await loadUserData();
    await loadMedicalHistoryOptions();
    await loadChiefComplaints(
      clinicId: getClinicId(),
      useClinicIdFromAppointment: false,
    );
    await loadDoctors();
    await loadClinicSlots();
    final branchId = getBranchIdForBooking();
    if (branchId != null) {
      await appointmentCtrl.getFollowUpDetails(branchId: branchId);
    }

    if (preSelectedDate != null && preSelectedDate!.isNotEmpty) {
      appointmentDate.value = preSelectedDate!;
      dateController.text = preSelectedDate!;
    }
    if (preSelectedTimeSlot != null && preSelectedTimeSlot!.isNotEmpty) {
      selectedTimeSlot.value = preSelectedTimeSlot;
      selectedTimeSlotName.value = preSelectedTimeSlot!;
    }
  }

  Future<void> loadDataForEditing() async {
    await loadChiefComplaints(clinicId: null, useClinicIdFromAppointment: true);
    await loadMedicalHistoryOptions();
    await loadAppointmentData();
    await loadDoctors();
    final branchId = getBranchId();
    if (branchId != null) {
      await appointmentCtrl.getFollowUpDetails(branchId: branchId);
    }

    if (appointmentData != null) {
      await Future.delayed(const Duration(milliseconds: 200));

      if (appointmentCtrl.chiefComplaintsOptions.isNotEmpty) {
        loadChiefComplaintsFromAppointment(appointmentData!);
      } else {
        await Future.delayed(const Duration(milliseconds: 300));
        loadChiefComplaintsFromAppointment(appointmentData!);
      }

      loadMedicalHistoryFromAppointment(appointmentData!);

      if (appointmentData!.appointmentDate != null &&
          appointmentData!.appointmentTimeSlot != null &&
          appointmentData!.appointmentTimeSlot!.isNotEmpty) {
        final dateString = formatDateTimeForAPI(
          appointmentData!.appointmentDate!,
        );
        if (selectedDoctorId.value != null) {
          await appointmentCtrl.getTimeSlots(
            doctorId: selectedDoctorId.value!,
            date: dateString,
          );
        } else {
          final clinicId = getClinicId();
          if (clinicId != null) {
            await appointmentCtrl.getClinicSlots(
              clinicId: clinicId,
              date: dateString,
            );
          }
        }
      }
    }

    if (isReschedule) {
      if (selectedDoctorId.value == null) {
        await loadClinicSlots();
      } else {
        await loadTimeSlots();
      }
    }
  }

  Future<void> loadUserData() async {
    await profileCtrl.getUserData();
    final userData = profileCtrl.userData.value;

    if (userData != null) {
      patientName.value = userData.fullName ?? '';
      patientType.value = splashCtrl.loginStatus == 0 ? 'NEW' : '';
      phoneNumber.value = userData.phoneNumber ?? '';
      emailAddress.value = userData.email ?? '';
    }

    if (homeCtrl.medicalList.value?.isNotEmpty ?? false) {
      preSelectUserMedicalHistory();
    }
  }

  Future<void> loadAppointmentData() async {
    if (appointmentData == null) return;

    await profileCtrl.getUserData();
    final userData = profileCtrl.userData.value;

    if (userData != null) {
      patientName.value = userData.fullName ?? '';
      patientType.value = splashCtrl.loginStatus == 0 ? 'NEW' : '';
      phoneNumber.value = userData.phoneNumber ?? '';
      emailAddress.value = userData.email ?? '';
    }

    if (appointmentData!.appointmentType != null) {
      final apiType = appointmentData!.appointmentType!;
      if (apiType == 'New' || apiType == 'New Appointment') {
        selectedAppointmentType.value = 'New Appointment';
        appointmentTypeController.text = 'New Appointment';
      } else if (apiType == 'Follow Up') {
        selectedAppointmentType.value = 'Follow Up';
        appointmentTypeController.text = 'Follow Up';
      } else {
        selectedAppointmentType.value = apiType;
        appointmentTypeController.text = apiType;
      }
    } else {
      selectedAppointmentType.value = 'New Appointment';
      appointmentTypeController.text = 'New Appointment';
    }

    loadAppointmentDate(appointmentData!);
    await loadDoctorFromAppointment(appointmentData!);
    loadTimeSlotFromAppointment(appointmentData!);
  }

  void loadAppointmentDate(Data appointment) {
    if (appointment.appointmentDate == null) return;

    final date = appointment.appointmentDate!;
    final formattedDate = '${date.day} / ${date.month} / ${date.year}';

    if (isReschedule) {
      originalAppointmentDate.value = formattedDate;
      final today = DateTime.now();
      final todayFormatted = '${today.day} / ${today.month} / ${today.year}';
      appointmentDate.value = todayFormatted;
      dateController.text = todayFormatted;
    } else {
      appointmentDate.value = formattedDate;
      dateController.text = formattedDate;
    }
  }

  Future<void> loadDoctorFromAppointment(Data appointment) async {
    if (preSelectedDoctorId != null) {
      selectedDoctorId.value = preSelectedDoctorId;
      selectedDoctorName.value = preSelectedDoctorName ?? '';
      doctorController.text = preSelectedDoctorName ?? '';

      if (!isReschedule && appointment.appointmentDate != null) {
        final dateString = formatDateTimeForAPI(appointment.appointmentDate!);
        await appointmentCtrl.getTimeSlots(
          doctorId: preSelectedDoctorId!,
          date: dateString,
        );
      }
      return;
    }

    if (appointment.doctor == null || appointment.doctor!.doctorId == null) {
      if (isReschedule) {
        await loadClinicSlots();
      }
      return;
    }

    final doctor = appointment.doctor!;
    selectedDoctorId.value = doctor.doctorId;
    selectedDoctorName.value = doctor.fullName ?? '';
    doctorController.text = doctor.fullName ?? '';
    if (!isReschedule && appointment.appointmentDate != null) {
      final dateString = formatDateTimeForAPI(appointment.appointmentDate!);
      await appointmentCtrl.getTimeSlots(
        doctorId: doctor.doctorId!,
        date: dateString,
      );
    }
  }

  void loadTimeSlotFromAppointment(Data appointment) {
    if (appointment.appointmentTimeSlot == null ||
        appointment.appointmentTimeSlot!.isEmpty) {
      return;
    }

    if (isReschedule) {
      originalAppointmentTime.value = appointment.appointmentTimeSlot!;
      selectedTimeSlot.value = null;
      selectedTimeSlotName.value = '';
    } else {
      final timeSlot = appointment.appointmentTimeSlot!;
      selectedTimeSlot.value = timeSlot;
      selectedTimeSlotName.value = timeSlot;
      isTimeSlotsExpanded.value = true;

      if (appointment.appointmentDate != null &&
          appointmentDate.value.isNotEmpty) {
        if (selectedDoctorId.value != null) {
          final dateString = formatDateTimeForAPI(appointment.appointmentDate!);
          appointmentCtrl.getTimeSlots(
            doctorId: selectedDoctorId.value!,
            date: dateString,
          );
        } else {
          final clinicId = getClinicId();
          if (clinicId != null) {
            final dateString = formatDateTimeForAPI(
              appointment.appointmentDate!,
            );
            appointmentCtrl.getClinicSlots(
              clinicId: clinicId,
              date: dateString,
            );
          }
        }
      }
    }
  }

  void loadChiefComplaintsFromAppointment(Data appointment) {
    if (appointment.chiefComplaints == null ||
        appointment.chiefComplaints!.isEmpty) {
      if (appointment.otherChiefComplaints != null &&
          appointment.otherChiefComplaints.toString().isNotEmpty) {
        othersChiefComplaintController.text = appointment.otherChiefComplaints
            .toString();
        if (!selectedChiefComplaints.any(
          (item) => item.toLowerCase() == 'others',
        )) {
          selectedChiefComplaints.add('Others');
        }
        isChiefComplaintsExpanded.value = true;
      }
      return;
    }

    final selectedComplaints = <String>[];
    final selectedIds = <int>[];
    final availableComplaints = appointmentCtrl.chiefComplaintsOptions;

    for (var complaint in appointment.chiefComplaints!) {
      if (complaint is Map<String, dynamic> || complaint is Map) {
        final complaintMap = complaint as Map;
        final name = complaintMap['chief_name'] ?? complaintMap['name'];
        final id = complaintMap['id'] ?? complaintMap['chief_complaint_id'];

        if (id != null) {
          final complaintId = id is int ? id : int.tryParse(id.toString());
          if (complaintId != null && !selectedIds.contains(complaintId)) {
            selectedIds.add(complaintId);
            addComplaintName(
              complaintId,
              name,
              availableComplaints,
              selectedComplaints,
            );
          }
        } else if (name != null && name.toString().isNotEmpty) {
          final complaintName = name.toString().trim();
          try {
            final matchingComplaint = availableComplaints.firstWhere(
              (c) =>
                  c.chiefName != null &&
                  c.chiefName!.trim().toLowerCase() ==
                      complaintName.toLowerCase(),
            );
            final matchedName = matchingComplaint.chiefName!.trim();
            if (matchingComplaint.id != null) {
              if (!selectedIds.contains(matchingComplaint.id!)) {
                selectedIds.add(matchingComplaint.id!);
              }
              complaintIdToNameMap[matchingComplaint.id!] = matchedName;
            }
            if (!selectedComplaints.any(
              (item) => item.trim().toLowerCase() == matchedName.toLowerCase(),
            )) {
              selectedComplaints.add(matchedName);
            }
          } catch (e) {
            if (!selectedComplaints.any(
              (item) =>
                  item.trim().toLowerCase() == complaintName.toLowerCase(),
            )) {
              selectedComplaints.add(complaintName);
            }
          }
        }
      } else if (complaint is String) {
        final complaintName = complaint.toString().trim();
        if (!selectedComplaints.any(
          (item) => item.trim().toLowerCase() == complaintName.toLowerCase(),
        )) {
          selectedComplaints.add(complaintName);
        }
      }
    }

    selectedChiefComplaints.value = selectedComplaints;
    selectedChiefComplaintIds.value = selectedIds;

    if (selectedComplaints.isNotEmpty) {
      isChiefComplaintsExpanded.value = true;
    }

    if (appointment.otherChiefComplaints != null &&
        appointment.otherChiefComplaints.toString().isNotEmpty) {
      othersChiefComplaintController.text = appointment.otherChiefComplaints
          .toString();
      if (!selectedChiefComplaints.any(
        (item) => item.toLowerCase() == 'others',
      )) {
        selectedChiefComplaints.add('Others');
      }
    }
  }

  void addComplaintName(
    int complaintId,
    dynamic name,
    List availableComplaints,
    List<String> selectedComplaints,
  ) {
    try {
      final matchingComplaint = availableComplaints.firstWhere(
        (c) => c.id == complaintId,
      );

      if (matchingComplaint.chiefName != null &&
          matchingComplaint.chiefName!.isNotEmpty) {
        final complaintName = matchingComplaint.chiefName!.trim();
        if (!selectedComplaints.contains(complaintName)) {
          selectedComplaints.add(complaintName);
        }
        complaintIdToNameMap[complaintId] = complaintName;
        return;
      }
    } catch (e) {
      print(
        'Could not find complaint by ID $complaintId, trying name match: $e',
      );
    }

    if (name != null && name.toString().isNotEmpty) {
      final complaintNameFromApi = name.toString().trim();

      if (!selectedComplaints.contains(complaintNameFromApi)) {
        try {
          final matchingComplaint = availableComplaints.firstWhere(
            (c) =>
                c.chiefName != null &&
                c.chiefName!.trim().toLowerCase() ==
                    complaintNameFromApi.toLowerCase(),
          );
          final matchedName = matchingComplaint.chiefName!.trim();
          if (!selectedComplaints.contains(matchedName)) {
            selectedComplaints.add(matchedName);
          }
          if (matchingComplaint.id != null) {
            complaintIdToNameMap[matchingComplaint.id!] = matchedName;
          }
        } catch (e) {
          selectedComplaints.add(complaintNameFromApi);
          complaintIdToNameMap[complaintId] = complaintNameFromApi;
        }
      }
    }
  }

  void loadMedicalHistoryFromAppointment(Data appointment) {
    if (appointment.medicalHistory == null ||
        appointment.medicalHistory!.isEmpty) {
      if (appointment.otherMedicalHistory != null &&
          appointment.otherMedicalHistory.toString().isNotEmpty) {
        othersMedicalHistoryController.text = appointment.otherMedicalHistory
            .toString();
        if (!selectedMedicalHistories.any(
          (item) => item.toLowerCase() == 'others',
        )) {
          selectedMedicalHistories.add('Others');
        }
      }
      return;
    }

    final selectedHistory = <String>[];
    final availableMedicalHistory = homeCtrl.medicalList.value ?? [];

    for (var history in appointment.medicalHistory!) {
      final historyName = history.name?.trim();
      if (historyName != null && historyName.isNotEmpty) {
        try {
          final exactMatch = availableMedicalHistory.firstWhere(
            (mh) => mh.name?.trim() == historyName,
          );
          if (exactMatch.name != null) {
            final matchedName = exactMatch.name!.trim();
            if (!selectedHistory.any(
              (item) => item.trim().toLowerCase() == matchedName.toLowerCase(),
            )) {
              selectedHistory.add(matchedName);
            }
          }
        } catch (e) {
          try {
            final caseInsensitiveMatch = availableMedicalHistory.firstWhere(
              (mh) =>
                  mh.name?.trim().toLowerCase() == historyName.toLowerCase(),
            );
            if (caseInsensitiveMatch.name != null) {
              final matchedName = caseInsensitiveMatch.name!.trim();
              if (!selectedHistory.any(
                (item) =>
                    item.trim().toLowerCase() == matchedName.toLowerCase(),
              )) {
                selectedHistory.add(matchedName);
              }
            }
          } catch (e2) {
            if (!selectedHistory.any(
              (item) => item.trim().toLowerCase() == historyName.toLowerCase(),
            )) {
              selectedHistory.add(historyName);
            }
          }
        }
      }
    }

    selectedMedicalHistories.value = selectedHistory;

    if (appointment.otherMedicalHistory != null &&
        appointment.otherMedicalHistory.toString().isNotEmpty) {
      othersMedicalHistoryController.text = appointment.otherMedicalHistory
          .toString();
      if (!selectedMedicalHistories.any(
        (item) => item.toLowerCase() == 'others',
      )) {
        selectedMedicalHistories.add('Others');
      }
    }
  }

  Future<void> loadChiefComplaints({
    int? clinicId,
    bool useClinicIdFromAppointment = false,
  }) async {
    isLoadingChiefComplaints.value = true;

    try {
      int? finalClinicId = clinicId;

      if (useClinicIdFromAppointment &&
          finalClinicId == null &&
          appointmentData?.branch != null) {
        final branchClinicId = appointmentData!.branch!.id;
        if (branchClinicId != null) {
          finalClinicId = int.tryParse(branchClinicId.toString());
        }
      }

      await appointmentCtrl.getChiefComplaints(clinicId: finalClinicId);
    } catch (e) {
      print('Error loading chief complaints: $e');
    } finally {
      isLoadingChiefComplaints.value = false;
    }
  }

  Future<void> loadMedicalHistoryOptions() async {
    isLoadingMedicalHistoryOptions.value = true;

    try {
      await homeCtrl.getMedicalList();
      preSelectUserMedicalHistory();
    } catch (e) {
      print('Error loading medical history options: $e');
    } finally {
      isLoadingMedicalHistoryOptions.value = false;
    }
  }

  void preSelectUserMedicalHistory() {
    final userData = profileCtrl.userData.value;
    if (userData?.medicalHistory == null ||
        userData!.medicalHistory!.isEmpty ||
        (homeCtrl.medicalList.value?.isNotEmpty ?? false) == false) {
      return;
    }

    final userMedicalHistoryNames = userData.medicalHistory!
        .map((history) => history.name ?? '')
        .where((name) => name.isNotEmpty)
        .toList();

    final availableOptions = homeCtrl.medicalList.value
        ?.map((history) => history.name ?? '')
        .where((name) => name.isNotEmpty)
        .toList();

    final selectedNames = userMedicalHistoryNames
        .where((name) => availableOptions?.contains(name) ?? false)
        .toList();

    selectedMedicalHistories.value = selectedNames;
  }

  Future<void> loadDoctors() async {
    isLoadingDoctors.value = true;

    try {
      final branchId = getBranchId();
      await appointmentCtrl.getAllDoctors(branchId: branchId);
      if (preSelectedDoctorId != null && isBooking) {
        await preSelectDoctor();
      } else if (isReschedule && selectedDoctorId.value != null) {
        await _matchSelectedDoctor();
      }
    } catch (e) {
      print('Error loading doctors: $e');
    } finally {
      isLoadingDoctors.value = false;
    }
  }

  Future<void> _matchSelectedDoctor() async {
    if (selectedDoctorId.value == null) return;

    await Future.delayed(const Duration(milliseconds: 300));

    final doctorsList = appointmentCtrl.doctorsList
        .where(
          (doctor) =>
              doctor.doctorId != null && (doctor.fullName?.isNotEmpty ?? false),
        )
        .toList();

    try {
      final matchingDoctor = doctorsList.firstWhere(
        (doctor) =>
            (doctor.doctorId != null &&
                doctor.doctorId == selectedDoctorId.value) ||
            (doctor.userId != null && doctor.userId == selectedDoctorId.value),
      );

      if (matchingDoctor.doctorId != null) {
        selectedDoctorId.value = matchingDoctor.doctorId;
        selectedDoctorName.value =
            matchingDoctor.fullName ?? selectedDoctorName.value;
        doctorController.text =
            matchingDoctor.fullName ?? selectedDoctorName.value;
      }
    } catch (e) {
      print('Doctor not found in list: $e');
    }
  }

  int? getBranchId() {
    if (branchId != null) {
      return branchId;
    }
    if (appointmentData != null && appointmentData!.branch != null) {
      final branchIdStr = appointmentData!.branch!.branchId;
      if (branchIdStr != null && branchIdStr.isNotEmpty) {
        final parsed = int.tryParse(branchIdStr.toString());
        if (parsed != null) {
          return parsed;
        }
      }
      if (appointmentData!.branch!.id != null) {
        return appointmentData!.branch!.id;
      }
    }

    return null;
  }

  Future<void> preSelectDoctor() async {
    if (preSelectedDoctorId == null) return;

    await Future.delayed(const Duration(milliseconds: 300));

    final doctorsList = appointmentCtrl.doctorsList
        .where(
          (doctor) =>
              doctor.doctorId != null && (doctor.fullName?.isNotEmpty ?? false),
        )
        .toList();

    try {
      final matchingDoctor = doctorsList.firstWhere(
        (doctor) =>
            (doctor.userId != null && doctor.userId == preSelectedDoctorId) ||
            (doctor.doctorId != null && doctor.doctorId == preSelectedDoctorId),
      );

      if (matchingDoctor.doctorId != null) {
        selectedDoctorId.value = matchingDoctor.doctorId;
        selectedDoctorName.value =
            matchingDoctor.fullName ?? preSelectedDoctorName ?? '';
        doctorController.text =
            matchingDoctor.fullName ?? preSelectedDoctorName ?? '';

        await loadTimeSlots();
      }
    } catch (e) {
      if (preSelectedDoctorName != null) {
        selectedDoctorName.value = preSelectedDoctorName!;
        doctorController.text = preSelectedDoctorName!;

        try {
          final doctorByUserId = doctorsList.firstWhere(
            (doctor) => doctor.userId == preSelectedDoctorId,
          );
          if (doctorByUserId.doctorId != null) {
            selectedDoctorId.value = doctorByUserId.doctorId;
          }
        } catch (_) {
          print('Doctor not found by userId either');
        }
      }
      print('Doctor not found in list: $e');
    }
  }

  Future<void> loadTimeSlots() async {
    if (selectedDoctorId.value == null) return;

    isLoadingTimeSlots.value = true;

    try {
      final dateString = formatDateForAPI();
      await appointmentCtrl.getTimeSlots(
        doctorId: selectedDoctorId.value!,
        date: dateString,
      );
    } catch (e) {
      print('Error loading time slots: $e');
    } finally {
      isLoadingTimeSlots.value = false;
    }
  }

  Future<void> loadClinicSlots() async {
    isLoadingTimeSlots.value = true;

    try {
      final clinicId = getClinicId();
      if (clinicId != null) {
        final dateString = formatDateForAPI();
        await appointmentCtrl.getClinicSlots(
          clinicId: clinicId,
          date: dateString,
        );
      }
    } catch (e) {
      print('Error loading clinic slots: $e');
    } finally {
      isLoadingTimeSlots.value = false;
    }
  }

  int? getClinicId() {
    if (clinicId != null) {
      return clinicId;
    }
    if (appointmentData != null && appointmentData!.branch != null) {
      final branch = appointmentData!.branch!;
      if (branch.id != null) {
        return branch.id;
      }
    }
    final users = homeCtrl.viewClinicsResponse.value?.users;
    if (users != null && users.isNotEmpty) {
      return users.first.clinicId;
    }
    return null;
  }

  Future<void> selectDate(BuildContext context) async {
    DateTime initialDate = DateTime.now();
    if (appointmentDate.value.isNotEmpty) {
      try {
        final parts = appointmentDate.value.split(' / ');
        if (parts.length == 3) {
          final day = int.tryParse(parts[0].trim());
          final month = int.tryParse(parts[1].trim());
          final year = int.tryParse(parts[2].trim());
          if (day != null && month != null && year != null) {
            initialDate = DateTime(year, month, day);
            if (initialDate.isBefore(DateTime.now())) {
              initialDate = DateTime.now();
            }
          }
        }
      } catch (e) {
        initialDate = DateTime.now();
      }
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2027),
    );

    if (picked != null) {
      final formattedDate = '${picked.day} / ${picked.month} / ${picked.year}';
      final previousDate = appointmentDate.value;
      appointmentDate.value = formattedDate;
      dateController.text = formattedDate;

      if (previousDate != formattedDate) {
        selectedTimeSlot.value = null;
        selectedTimeSlotName.value = '';
      }

      if (selectedDoctorId.value != null) {
        await loadTimeSlots();
      } else {
        await loadClinicSlots();
      }
    }
  }

  String formatDateForAPI() {
    final dateParts = appointmentDate.value.split(' / ');
    if (dateParts.length == 3) {
      final day = int.tryParse(dateParts[0]) ?? 0;
      final month = int.tryParse(dateParts[1]) ?? 0;
      final year = int.tryParse(dateParts[2]) ?? 0;
      return '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
    }
    return DateTime.now().toString();
  }

  String formatDateTimeForAPI(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String convertTimeSlotTo24Hour(String timeSlot) {
    try {
      final parts = timeSlot.split(' - ');
      if (parts.length != 2) {
        return timeSlot;
      }

      final startTime = convertSingleTime(parts[0]);
      final endTime = convertSingleTime(parts[1]);

      return '$startTime - $endTime';
    } catch (e) {
      print('Error converting time slot: $e');
      return timeSlot;
    }
  }

  String convertSingleTime(String timeStr) {
    final cleanTime = timeStr.trim();
    final isPM = cleanTime.toUpperCase().contains('PM');
    final isAM = cleanTime.toUpperCase().contains('AM');

    String timeWithoutAmPm = cleanTime
        .replaceAll(RegExp(r'\s*(AM|PM|am|pm)\s*'), '')
        .trim();

    final timeParts = timeWithoutAmPm.split(':');
    if (timeParts.length != 2) {
      return timeWithoutAmPm;
    }

    int hours = int.tryParse(timeParts[0]) ?? 0;
    final minutes = timeParts[1].trim();

    if (isPM && hours != 12) {
      hours += 12;
    } else if (isAM && hours == 12) {
      hours = 0;
    }

    return '${hours.toString().padLeft(2, '0')}:$minutes';
  }

  Future<void> submitAppointment() async {
    if (!validateForm()) {
      return;
    }

    loaderController.showLoader();

    try {
      if (isReschedule && appointmentData?.id != null) {
        await handleReschedule();
      } else {
        await handleBookOrUpdate();
      }
    } catch (e, stackTrace) {
      loaderController.hideLoader();
      print('Error booking appointment: $e');
      print('Stack trace: $stackTrace');
    }
  }

  bool validateForm() {
    appointmentTypeError.value = '';

    if (selectedTimeSlot.value == null || selectedTimeSlot.value!.isEmpty) {
      warningToast(message: 'Please select a time slot');
      return false;
    }

    if (selectedAppointmentType.value == null ||
        selectedAppointmentType.value!.isEmpty) {
      appointmentTypeError.value = 'Please select an appointment type';
      return false;
    }

    final userData = profileCtrl.userData.value;
    if (userData == null) {
      warningToast(message: 'User data not available');
      return false;
    }

    final branchId = getBranchIdForBooking();
    if (branchId == null) {
      warningToast(message: 'Branch ID not available');
      return false;
    }

    return true;
  }

  int? getBranchIdForBooking() {
    if (branchId != null) {
      return branchId;
    }

    final users = homeCtrl.viewClinicsResponse.value?.users;
    if (users != null && users.isNotEmpty) {
      return users.first.branchId;
    }

    return null;
  }

  Future<void> handleReschedule() async {
    final rescheduleResponse = await appointmentCtrl.rescheduleAppointment(
      appointmentId: appointmentData?.id ?? 0,
      rescheduledDate: formatDateForAPI(),
      rescheduledTimeSlot: convertTimeSlotTo24Hour(selectedTimeSlot.value!),
    );

    loaderController.hideLoader();

    if (rescheduleResponse?.success == true) {
      appointmentCtrl.getAllAppointments(reset: true);

      Get.back();

      Future.delayed(const Duration(milliseconds: 300), () {
        showSuccessDialog(
          message:
              rescheduleResponse?.message ??
              'Appointment rescheduled successfully',
        );
      });
    } else {
      warningToast(
        message:
            rescheduleResponse?.message ?? 'Failed to reschedule appointment',
      );
    }
  }

  Future<void> handleCancel() async {
    if (appointmentData?.id == null) {
      warningToast(message: 'Appointment ID not available');
      return;
    }

    final cancelResponse = await appointmentCtrl.cancelAppointment(
      appointmentId: appointmentData!.id!,
    );

    loaderController.hideLoader();

    if (cancelResponse?.success == true) {
      appointmentCtrl.getAllAppointments(reset: true);

      Get.back();

      Future.delayed(const Duration(milliseconds: 300), () {
        showSuccessDialog(
          message:
              cancelResponse?.message ?? 'Appointment cancelled successfully',
        );
      });
    } else {
      warningToast(
        message: cancelResponse?.message ?? 'Failed to cancel appointment',
      );
    }
  }

  Future<void> handleBookOrUpdate() async {
    final userData = profileCtrl.userData.value!;
    final branchId = getBranchIdForBooking()!;

    final selectedChiefComplaintIds = buildChiefComplaintIds();
    final selectedMedicalHistoryIds = buildMedicalHistoryIds();
    final appointmentTypeData = getAppointmentTypeData();

    final response = await appointmentCtrl.addAppointment(
      userId: userData.id!,
      branchId: branchId,
      doctorId: selectedDoctorId.value ?? 0,
      appointmentDate: formatDateForAPI(),
      appointmentTimeSlot: convertTimeSlotTo24Hour(selectedTimeSlot.value!),
      appointmentType: appointmentTypeData['type'] as String,
      followUpId: appointmentTypeData['followUpId'] as int?,
      chiefComplaintsIds: selectedChiefComplaintIds,
      medicalHistoryIds: selectedMedicalHistoryIds,
      phoneNumber: phoneNumber.value,
      email: emailAddress.value,
      otherChiefComplaints: othersChiefComplaintController.text.trim(),
      otherMedicalHistory: othersMedicalHistoryController.text.trim(),
      appointmentId: appointmentData?.id,
    );

    loaderController.hideLoader();

    if (response?.success == true) {
      appointmentCtrl.getAllAppointments(reset: true);
      appointmentCtrl.getAppointment(appointmentId: response?.id ?? 0);
      Get.back();
      Get.back();

      if (isBooking) {
        Future.delayed(const Duration(milliseconds: 300), () {
          showSuccessDialog(
            message: response?.message ?? 'Appointment booked successfully',
          );
        });
      } else {
        successToast(
          message:
              response?.message ??
              (appointmentData != null
                  ? 'Appointment updated successfully'
                  : ''),
        );
      }
    } else {
      warningToast(message: response?.message ?? 'Failed to book appointment');
    }
  }

  List<int> buildChiefComplaintIds() {
    return List<int>.from(selectedChiefComplaintIds);
  }

  List<int> buildMedicalHistoryIds() {
    final selectedIds = <int>[];
    final medicalList = homeCtrl.medicalList.value;

    if (medicalList != null) {
      for (var selectedName in selectedMedicalHistories) {
        final history = medicalList.firstWhere(
          (h) => h.name == selectedName,
          orElse: () => dashboard.MedicalHistory(),
        );
        if (history.id != null) {
          selectedIds.add(history.id!);
        }
      }
    }

    return selectedIds;
  }

  Map<String, dynamic> getAppointmentTypeData() {
    String appointmentType = 'New';
    int? followUpId;

    if (selectedAppointmentType.value == 'Follow Up') {
      appointmentType = 'Follow Up';
      final followUpResponse = appointmentCtrl.followUpResponse.value;
      if (followUpResponse?.data != null) {
        followUpId = followUpResponse!.data!.followUpId;
      }
    } else if (selectedAppointmentType.value == 'New Appointment') {
      appointmentType = 'New';
    }

    return {'type': appointmentType, 'followUpId': followUpId};
  }

  void showSuccessDialog({String? message}) {
    Future.delayed(const Duration(milliseconds: 300), () {
      final context = Get.context;
      if (context != null && context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext dialogContext) {
            Future.delayed(const Duration(seconds: 2), () {
              if (dialogContext.mounted &&
                  Navigator.of(dialogContext).canPop()) {
                Navigator.of(dialogContext).pop();
              }
            });

            return _buildSuccessDialog(message: message);
          },
        );
      }
    });
  }

  Widget _buildSuccessDialog({String? message}) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 50,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              message ?? 'Appointment booked successfully',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  List<String> getAvailableTimeSlots() {
    final allSlots = <String>[];

    if (selectedDoctorId.value != null) {
      final timeSlotsResponse = appointmentCtrl.timeSlotsResponse.value;
      if (timeSlotsResponse?.schedule != null) {
        for (var schedule in timeSlotsResponse!.schedule!) {
          if (schedule.slots != null && schedule.slots!.isNotEmpty) {
            allSlots.addAll(schedule.slots!);
          }
        }
      }
    } else {
      final clinicSlots = appointmentCtrl.clinicSlotsOptions;
      for (var schedule in clinicSlots) {
        if (schedule.slots != null && schedule.slots!.isNotEmpty) {
          allSlots.addAll(schedule.slots!);
        }
      }
    }

    if (selectedTimeSlot.value != null &&
        selectedTimeSlot.value!.isNotEmpty &&
        !allSlots.contains(selectedTimeSlot.value)) {
      allSlots.insert(0, selectedTimeSlot.value!);
    }

    return allSlots;
  }

  void handleDoctorSelection({
    required dynamic doctor,
    required bool isSelected,
  }) {
    if (isSelected) {
      selectedDoctorId.value = null;
      selectedDoctorName.value = '';
      doctorController.clear();
      selectedTimeSlot.value = null;
      selectedTimeSlotName.value = '';

      if (appointmentDate.value.isNotEmpty) {
        loadClinicSlots();
      }
    } else {
      final previousDoctorId = selectedDoctorId.value;
      selectedDoctorId.value = doctor.doctorId;
      selectedDoctorName.value = doctor.fullName ?? '';
      doctorController.text = doctor.fullName ?? '';

      if (previousDoctorId != doctor.doctorId) {
        selectedTimeSlot.value = null;
        selectedTimeSlotName.value = '';
      }

      if (appointmentDate.value.isNotEmpty) {
        loadTimeSlots();
      }
    }
  }

  void handleTimeSlotSelection(String slot, bool isSelected) {
    if (isSelected) {
      selectedTimeSlot.value = null;
      selectedTimeSlotName.value = '';
    } else {
      selectedTimeSlot.value = slot;
      selectedTimeSlotName.value = slot;
    }
  }

  void handleOptionSelection({
    required String title,
    required String option,
    required int originalIndex,
    Map<int, int>? complaintIdMap,
    required RxList<String> selectedItems,
    required bool isSelected,
  }) {
    if (title == 'Chief Complaints' && option.toLowerCase() == 'others') {
      if (isSelected) {
        selectedItems.remove(option);
        othersChiefComplaintController.clear();
      } else {
        selectedItems.add(option);
      }
    } else if (title == 'Medical History' && option.toLowerCase() == 'others') {
      if (isSelected) {
        selectedItems.remove(option);
        othersMedicalHistoryController.clear();
      } else {
        selectedItems.add(option);
      }
    } else if (title == 'Chief Complaints' && complaintIdMap != null) {
      handleChiefComplaintSelection(
        option: option,
        originalIndex: originalIndex,
        complaintIdMap: complaintIdMap,
        selectedItems: selectedItems,
        isSelected: isSelected,
      );
    } else {
      if (isSelected) {
        selectedItems.remove(option);
      } else {
        selectedItems.add(option);
      }
    }
  }

  void handleChiefComplaintSelection({
    required String option,
    required int originalIndex,
    required Map<int, int> complaintIdMap,
    required RxList<String> selectedItems,
    required bool isSelected,
  }) {
    if (complaintIdMap.containsKey(originalIndex)) {
      final complaintId = complaintIdMap[originalIndex];
      if (complaintId != null) {
        if (isSelected) {
          selectedChiefComplaintIds.remove(complaintId);
          final nameForId = complaintIdToNameMap[complaintId];
          if (nameForId != null) {
            selectedItems.remove(nameForId);
          }
        } else {
          if (!selectedChiefComplaintIds.contains(complaintId)) {
            selectedChiefComplaintIds.add(complaintId);
            final nameForId = complaintIdToNameMap[complaintId];
            if (nameForId != null && !selectedItems.contains(nameForId)) {
              selectedItems.add(nameForId);
            }
          }
        }
      } else {
        toggleSimpleSelection(selectedItems, option, isSelected);
      }
    } else {
      toggleSimpleSelection(selectedItems, option, isSelected);
    }
  }

  void toggleSimpleSelection(
    RxList<String> selectedItems,
    String option,
    bool isSelected,
  ) {
    if (isSelected) {
      selectedItems.remove(option);
    } else {
      selectedItems.add(option);
    }
  }

  bool isOptionSelected({
    required String title,
    required String option,
    required int originalIndex,
    Map<int, int>? complaintIdMap,
    required RxList<String> selectedItems,
  }) {
    if (title == 'Chief Complaints' &&
        option.toLowerCase() != 'others' &&
        complaintIdMap != null &&
        complaintIdMap.containsKey(originalIndex)) {
      final complaintId = complaintIdMap[originalIndex];
      if (complaintId != null) {
        return selectedChiefComplaintIds.contains(complaintId);
      }
    }
    final exactMatch = selectedItems.contains(option);
    final caseInsensitiveMatch = selectedItems.any(
      (item) => item.trim().toLowerCase() == option.trim().toLowerCase(),
    );
    return exactMatch || caseInsensitiveMatch;
  }

  Map<String, dynamic> buildChiefComplaintsOptions() {
    final optionsList = <String>[];
    final complaintIdMap = <int, int>{};

    int optionIndex = 0;
    for (var complaint in appointmentCtrl.chiefComplaintsOptions) {
      if (complaint.id != null && (complaint.chiefName?.isNotEmpty ?? false)) {
        final name = complaint.chiefName ?? '';
        final complaintId = complaint.id!;
        optionsList.add(name);
        complaintIdMap[optionIndex] = complaintId;
        complaintIdToNameMap[complaintId] = name;
        optionIndex++;
      }
    }
    optionsList.add('Others');

    return {'options': optionsList, 'idMap': complaintIdMap};
  }

  List<String> getMedicalHistoryOptions() {
    final options =
        homeCtrl.medicalList.value
            ?.where(
              (history) =>
                  history.id != null && (history.name?.isNotEmpty ?? false),
            )
            .map((history) => history.name ?? '')
            .toList() ??
        [];

    options.add('Others');
    return options;
  }

  List filterDoctors(List doctorsList, String searchQuery) {
    if (searchQuery.isEmpty) {
      return doctorsList;
    }

    return doctorsList
        .where(
          (doctor) =>
              (doctor.fullName?.toLowerCase().contains(searchQuery) ?? false) ||
              (doctor.designation?.toLowerCase().contains(searchQuery) ??
                  false),
        )
        .toList();
  }

  List<MapEntry<String, int>> filterOptions(
    List<String> options,
    String searchQuery,
  ) {
    final filtered = <MapEntry<String, int>>[];
    for (int i = 0; i < options.length; i++) {
      final option = options[i];
      if (searchQuery.isEmpty || option.toLowerCase().contains(searchQuery)) {
        filtered.add(MapEntry(option, i));
      }
    }
    return filtered;
  }
}
