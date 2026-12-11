import 'package:atidi_patient/models/home_model/view_clinic_response.dart';
import 'package:atidi_patient/models/appointments_model/slot_availability_response.dart';
import 'package:atidi_patient/repo/appointment_repo.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/toast_utils.dart';
import 'package:get/get.dart';

class ClinicVisitSlotsController extends GetxController {
  final int? branchId;
  final int? doctorId;
  final Clinics? clinics;
  final String? doctorImage;

  ClinicVisitSlotsController({
    this.branchId,
    this.doctorId,
    this.clinics,
    this.doctorImage,
  });

  final RxInt selectedDateIndex = 0.obs;
  final RxnString selectedTimeSlot = RxnString();
  final RxnInt selectedDoctorId = RxnInt();
  final Rxn<DateTime> customSelectedDate = Rxn<DateTime>();
  final RxMap<String, SlotDateAvailability> dateAvailability =
      <String, SlotDateAvailability>{}.obs;
  final RxBool isLoadingAvailability = false.obs;

  @override
  void onInit() {
    super.onInit();
    appointmentCtrl.timeSlotsResponse.value = null;
    appointmentCtrl.clinicSlotsOptions.clear();
    appointmentCtrl.isLoadingTimeSlots.value = true;
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    if (branchId != null) {
      await appointmentCtrl.getAllDoctors(branchId: branchId);
    }

    if (doctorId != null) {
      selectedDoctorId.value = doctorId;
    }

    final dates = _getDateTabs();
    if (dates.isNotEmpty) {
      await loadAvailabilityRange(
        dates.first['date'] as DateTime,
        dates.last['date'] as DateTime,
        clearExisting: true,
      );
    }
    _loadSlotsForSelectedDate();
  }

  Future<void> loadMonthAvailability(DateTime month) {
    final firstDate = DateTime(month.year, month.month);
    final lastDate = DateTime(month.year, month.month + 1, 0);
    return loadAvailabilityRange(firstDate, lastDate);
  }

  Future<void> refreshAvailability() async {
    final dates = _getDateTabs();
    if (dates.isNotEmpty) {
      await loadAvailabilityRange(
        dates.first['date'] as DateTime,
        dates.last['date'] as DateTime,
        clearExisting: true,
      );
    }
    if (customSelectedDate.value != null) {
      await loadMonthAvailability(customSelectedDate.value!);
    }
    _loadSlotsForSelectedDate();
  }

  Future<void> loadAvailabilityRange(
    DateTime startDate,
    DateTime endDate, {
    bool clearExisting = false,
  }) async {
    final clinicId = clinics?.clinicId ?? branchId;
    if (clinicId == null) {
      warningToast(message: 'Clinic is unavailable');
      return;
    }

    isLoadingAvailability.value = true;
    if (clearExisting) {
      dateAvailability.clear();
    }

    final doctorIdForApi = getDoctorIdForAPI();
    final response = await AppointmentRepo().getSlotAvailability({
      'clinic_id': clinicId,
      'doctor_id': doctorIdForApi,
      'start_date': _dateKey(startDate),
      'end_date': _dateKey(endDate),
      'token': splashCtrl.token,
    });

    if (response == null || response.success != true) {
      isLoadingAvailability.value = false;
      warningToast(message: 'Could not load date availability');
      return;
    }

    for (final item in response.availability) {
      dateAvailability[item.date] = item;
    }
    isLoadingAvailability.value = false;
  }

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  void _loadSlotsForSelectedDate() {
    DateTime? selectedDate;
    if (customSelectedDate.value != null) {
      selectedDate = customSelectedDate.value;
    } else {
      final dates = _getDateTabs();
      if (dates.isNotEmpty && selectedDateIndex.value < dates.length) {
        selectedDate = dates[selectedDateIndex.value]['date'] as DateTime;
      }
    }

    if (selectedDate != null) {
      final dateString =
          '${selectedDate.year.toString().padLeft(4, '0')}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';
      final doctorIdForAPI = getDoctorIdForAPI();
      if (doctorIdForAPI != null) {
        appointmentCtrl.getTimeSlots(
          doctorId: doctorIdForAPI,
          date: dateString,
        );
      } else if (clinics?.clinicId != null) {
        appointmentCtrl.getClinicSlots(
          clinicId: clinics!.clinicId!,
          date: dateString,
        );
      }
    }
  }

  Future<void> selectDoctor(int? doctorId) async {
    selectedDoctorId.value = doctorId;
    selectedDateIndex.value = 0;
    selectedTimeSlot.value = null;
    appointmentCtrl.timeSlotsResponse.value = null;
    appointmentCtrl.clinicSlotsOptions.clear();
    appointmentCtrl.isLoadingTimeSlots.value = true;
    final dates = _getDateTabs();
    if (dates.isNotEmpty) {
      await loadAvailabilityRange(
        dates.first['date'] as DateTime,
        dates.last['date'] as DateTime,
        clearExisting: true,
      );
    }
    _loadSlotsForSelectedDate();
  }

  int? getCurrentDoctorId() {
    return selectedDoctorId.value ?? doctorId;
  }

  int? getDoctorIdForAPI() {
    final currentId = getCurrentDoctorId();
    if (currentId == null) return null;
    final doctorsList = appointmentCtrl.doctorsList;
    if (doctorsList.isNotEmpty) {
      final doctorById = doctorsList.firstWhereOrNull(
        (d) => d.doctorId != null && d.doctorId == currentId,
      );
      if (doctorById?.doctorId != null) {
        return doctorById!.doctorId;
      }
      final doctorByUserId = doctorsList.firstWhereOrNull(
        (d) => d.userId != null && d.userId == currentId,
      );
      if (doctorByUserId?.doctorId != null) {
        return doctorByUserId!.doctorId;
      }
    }
    return currentId;
  }

  int? getDoctorsVisibleStatus() {
    if (appointmentCtrl.doctorsResponse.value?.doctorsVisibleStatus != null) {
      return appointmentCtrl.doctorsResponse.value!.doctorsVisibleStatus;
    }
    if (clinics?.doctorsVisibleStatus != null) {
      return clinics!.doctorsVisibleStatus;
    }
    return null;
  }

  void selectDate(int index) {
    selectedDateIndex.value = index;
    customSelectedDate.value = null;
    selectedTimeSlot.value = null;
    appointmentCtrl.timeSlotsResponse.value = null;
    appointmentCtrl.clinicSlotsOptions.clear();
    appointmentCtrl.isLoadingTimeSlots.value = true;
    _loadSlotsForSelectedDate();
  }

  void selectCustomDate(DateTime date) {
    customSelectedDate.value = date;
    selectedDateIndex.value = -1;
    selectedTimeSlot.value = null;
    appointmentCtrl.timeSlotsResponse.value = null;
    appointmentCtrl.clinicSlotsOptions.clear();
    appointmentCtrl.isLoadingTimeSlots.value = true;
    _loadSlotsForSelectedDate();
  }

  String getSelectedDateDisplay() {
    if (customSelectedDate.value != null) {
      final date = customSelectedDate.value!;
      return '${_formatDayOfWeek(date)}, ${_formatDate(date)}';
    }
    final dates = _getDateTabs();
    if (dates.isNotEmpty &&
        selectedDateIndex.value >= 0 &&
        selectedDateIndex.value < dates.length) {
      return dates[selectedDateIndex.value]['display'] ?? '';
    }
    return '';
  }

  String? getSelectedDateForBooking() {
    DateTime? selectedDate;
    if (customSelectedDate.value != null) {
      selectedDate = customSelectedDate.value;
    } else {
      final dates = _getDateTabs();
      if (dates.isNotEmpty &&
          selectedDateIndex.value >= 0 &&
          selectedDateIndex.value < dates.length) {
        selectedDate = dates[selectedDateIndex.value]['date'] as DateTime;
      }
    }
    if (selectedDate != null) {
      return '${selectedDate.day} / ${selectedDate.month} / ${selectedDate.year}';
    }
    return null;
  }

  void selectTimeSlot(String slot) {
    selectedTimeSlot.value = slot;
  }

  List<Map<String, dynamic>> _getDateTabs() {
    final now = DateTime.now();
    final dates = <Map<String, dynamic>>[];

    for (int i = 0; i < 3; i++) {
      final date = now.add(Duration(days: i));
      String label;
      if (i == 0) {
        label = 'Today, ${_formatDate(date)}';
      } else if (i == 1) {
        label = 'Tomorrow, ${_formatDate(date)}';
      } else {
        label = '${_formatDayOfWeek(date)}, ${_formatDate(date)}';
      }

      dates.add({'date': date, 'label': label, 'display': label});
    }

    return dates;
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]}';
  }

  String _formatDayOfWeek(DateTime date) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[date.weekday - 1];
  }

  int getSlotCountForDateTab(int index) {
    final dates = _getDateTabs();
    if (index < 0 || index >= dates.length) return 0;
    final date = dates[index]['date'] as DateTime;
    final count = dateAvailability[_dateKey(date)]?.availableSlots;
    if (count != null) return count;

    if (index == selectedDateIndex.value) {
      final allSlots = <String>[];

      final currentDoctorId = getCurrentDoctorId();
      if (currentDoctorId != null) {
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

      return allSlots.length;
    }

    return 0;
  }

  SlotDateAvailability? getAvailabilityForDate(DateTime date) {
    return dateAvailability[_dateKey(date)];
  }

  List<String> getAvailableSlots() {
    final allSlots = <String>[];

    final currentDoctorId = getCurrentDoctorId();
    if (currentDoctorId != null) {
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

    allSlots.sort((a, b) => _parseTime(a).compareTo(_parseTime(b)));

    return allSlots;
  }

  List<String> filterSlotsByPeriod(List<String> slots, String period) {
    final filtered = <String>[];
    for (var slot in slots) {
      final time = _parseTime(slot);
      if (period == 'morning' && time.hour < 12) {
        filtered.add(slot);
      } else if (period == 'afternoon' && time.hour >= 12) {
        filtered.add(slot);
      }
    }
    return filtered;
  }

  DateTime _parseTime(String timeString) {
    try {
      final parts = timeString.split(' ');
      final timePart = parts[0];
      final period = parts.length > 1 ? parts[1] : '';

      final hourMinute = timePart.split(':');
      int hour = int.parse(hourMinute[0]);
      final minute = int.parse(hourMinute[1]);

      if (period.toUpperCase() == 'PM' && hour != 12) {
        hour += 12;
      } else if (period.toUpperCase() == 'AM' && hour == 12) {
        hour = 0;
      }

      return DateTime(2000, 1, 1, hour, minute);
    } catch (e) {
      return DateTime(2000, 1, 1, 0, 0);
    }
  }

  List<Map<String, dynamic>> getDateTabs() {
    return _getDateTabs();
  }
}
