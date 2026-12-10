import 'package:atidi_patient/models/appointments_model/chief_complaints_response.dart';
import 'package:atidi_patient/models/appointments_model/doctors_list_response.dart'
    as doctors_list;
import 'package:atidi_patient/models/appointments_model/edit_appointment_response.dart';
import 'package:atidi_patient/models/home_model/dash_board_respone.dart'
    as dashboard;
import 'package:atidi_patient/screens/appointments_screen/widgets/common_widgets.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/toast_utils.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:atidi_patient/widgets/home_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NewAppointmentFormScreen extends StatefulWidget {
  final int? branchId;
  final int? clinicId;
  final int? preSelectedDoctorId;
  final String? preSelectedDoctorName;
  final Data? appointmentData;

  const NewAppointmentFormScreen({
    super.key,
    this.branchId,
    this.clinicId,
    this.preSelectedDoctorId,
    this.preSelectedDoctorName,
    this.appointmentData,
  });

  @override
  State<NewAppointmentFormScreen> createState() =>
      _NewAppointmentFormScreenState();
}

class _NewAppointmentFormScreenState extends State<NewAppointmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeSlotController = TextEditingController();
  final _chiefComplaintsSearchController = TextEditingController();
  final _medicalHistorySearchController = TextEditingController();
  final _othersChiefComplaintController = TextEditingController();
  final _othersMedicalHistoryController = TextEditingController();

  String? _appointmentType;
  int? _selectedDoctorId;
  String? _doctorName;

  // ignore: unused_field
  DateTime? _selectedDate;
  final RxList<int> _selectedChiefComplaintIds = <int>[].obs;
  final RxList<int> _selectedMedicalHistoryIds = <int>[].obs;
  final RxList<String> _selectedChiefComplaints = <String>[].obs;
  final RxList<String> _selectedMedicalHistories = <String>[].obs;
  final RxString _chiefComplaintsSearchQuery = ''.obs;
  final RxString _medicalHistorySearchQuery = ''.obs;
  final RxBool _isChiefComplaintsExpanded = false.obs;
  final RxBool _isMedicalHistoryExpanded = false.obs;

  final RxList<ChiefData> _chiefComplaintsList = <ChiefData>[].obs;
  final RxList<dashboard.MedicalHistory> _medicalHistoryList =
      <dashboard.MedicalHistory>[].obs;
  final RxList<doctors_list.Doctor> _doctorsList = <doctors_list.Doctor>[].obs;

  final RxBool _isLoadingChiefComplaints = false.obs;
  final RxBool _isLoadingMedicalHistory = false.obs;
  final RxBool _isLoadingDoctors = false.obs;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _chiefComplaintsSearchController.addListener(() {
      _chiefComplaintsSearchQuery.value = _chiefComplaintsSearchController.text;
    });
    _medicalHistorySearchController.addListener(() {
      _medicalHistorySearchQuery.value = _medicalHistorySearchController.text;
    });
  }

  String? _mapAppointmentTypeToDropdownValue(String? apiValue) {
    if (apiValue == null || apiValue.isEmpty) return null;

    final trimmedValue = apiValue.trim();
    final lowerValue = trimmedValue.toLowerCase();

    if (lowerValue == 'new' ||
        lowerValue == 'new appointment' ||
        lowerValue.startsWith('new')) {
      return 'New Appointment';
    } else if (lowerValue == 'follow-up' ||
        lowerValue == 'followup' ||
        lowerValue.contains('follow')) {
      return 'Follow-up';
    } else if (lowerValue.contains('consult')) {
      return 'Consultation';
    }

    const validValues = ['New Appointment', 'Follow-up', 'Consultation'];
    if (validValues.contains(trimmedValue)) {
      return trimmedValue;
    }

    return null;
  }

  Future<void> _loadInitialData() async {
    if (widget.appointmentData != null) {
      final data = widget.appointmentData!;

      _nameController.text =
          data.user?.fullName ?? profileCtrl.userData.value?.fullName ?? '';
      _phoneController.text =
          data.user?.phoneNumber ??
          profileCtrl.userData.value?.phoneNumber ??
          '';
      _emailController.text =
          data.user?.email ?? profileCtrl.userData.value?.email ?? '';

      _appointmentType = _mapAppointmentTypeToDropdownValue(
        data.appointmentType,
      );

      if (data.doctor != null) {
        _selectedDoctorId = data.doctor!.doctorId;
        _doctorName = data.doctor!.fullName;
      }

      if (data.appointmentDate != null) {
        _selectedDate = data.appointmentDate;
        _dateController.text =
            '${data.appointmentDate!.day.toString().padLeft(2, '0')}-${data.appointmentDate!.month.toString().padLeft(2, '0')}-${data.appointmentDate!.year}';
      }

      if (data.appointmentTimeSlot != null &&
          data.appointmentTimeSlot!.isNotEmpty) {
        _timeSlotController.text = data.appointmentTimeSlot!;
      }
    } else {
      if (profileCtrl.userData.value != null) {
        _nameController.text = profileCtrl.userData.value!.fullName ?? '';
        _phoneController.text = profileCtrl.userData.value!.phoneNumber ?? '';
        _emailController.text = profileCtrl.userData.value!.email ?? '';
      } else {}
    }

    await Future.wait([
      _loadChiefComplaints(),
      _loadMedicalHistory(),
      _loadDoctors(),
    ]);
    if (widget.appointmentData != null) {
      _loadSelectedItemsFromAppointment(widget.appointmentData!);
    }
  }

  void _loadSelectedItemsFromAppointment(Data appointment) {
    if (appointment.chiefComplaints != null &&
        appointment.chiefComplaints!.isNotEmpty) {
      final selectedComplaints = <String>[];
      final selectedIds = <int>[];

      for (var complaint in appointment.chiefComplaints!) {
        if (complaint is Map) {
          final name = complaint['chief_name'] ?? complaint['name'];
          final id = complaint['id'] ?? complaint['chief_complaint_id'];

          if (id != null) {
            final complaintId = id is int ? id : int.tryParse(id.toString());
            if (complaintId != null && !selectedIds.contains(complaintId)) {
              selectedIds.add(complaintId);
              _addComplaintName(
                complaintId,
                name,
                _chiefComplaintsList,
                selectedComplaints,
              );
            }
          } else if (name != null && name.toString().isNotEmpty) {
            final complaintName = name.toString();
            if (!selectedComplaints.contains(complaintName)) {
              selectedComplaints.add(complaintName);
            }
          }
        } else if (complaint is String) {
          if (!selectedComplaints.contains(complaint)) {
            selectedComplaints.add(complaint);
          }
        } else if (complaint is int) {
          if (!selectedIds.contains(complaint)) {
            selectedIds.add(complaint);
            _addComplaintName(
              complaint,
              null,
              _chiefComplaintsList,
              selectedComplaints,
            );
          }
        }
      }

      _selectedChiefComplaints.value = selectedComplaints;
      _selectedChiefComplaintIds.value = selectedIds;

      if (selectedComplaints.isNotEmpty) {
        _isChiefComplaintsExpanded.value = true;
      }
      if (appointment.otherChiefComplaints != null &&
          appointment.otherChiefComplaints.toString().isNotEmpty) {
        _othersChiefComplaintController.text = appointment.otherChiefComplaints
            .toString();
        if (!_selectedChiefComplaints.contains('Others')) {
          _selectedChiefComplaints.add('Others');
        }
      }
    }
    if (appointment.medicalHistory != null &&
        appointment.medicalHistory!.isNotEmpty) {
      final selectedHistory = appointment.medicalHistory!
          .map((history) => history.name ?? '')
          .where((name) => name.isNotEmpty)
          .toList();

      _selectedMedicalHistories.value = selectedHistory;

      for (var history in appointment.medicalHistory!) {
        if (history.id != null &&
            !_selectedMedicalHistoryIds.contains(history.id!)) {
          _selectedMedicalHistoryIds.add(history.id!);
        }
      }

      if (selectedHistory.isNotEmpty) {
        _isMedicalHistoryExpanded.value = true;
      }
    }
    if (appointment.otherMedicalHistory != null &&
        appointment.otherMedicalHistory.toString().isNotEmpty) {
      _othersMedicalHistoryController.text = appointment.otherMedicalHistory
          .toString();
      if (!_selectedMedicalHistories.contains('Others')) {
        _selectedMedicalHistories.add('Others');
      }
      if (!_isMedicalHistoryExpanded.value) {
        _isMedicalHistoryExpanded.value = true;
      }
    }
  }

  void _addComplaintName(
    int complaintId,
    dynamic name,
    List<ChiefData> availableComplaints,
    List<String> selectedComplaints,
  ) {
    try {
      final matchingComplaint = availableComplaints.firstWhere(
        (c) => c.id == complaintId,
      );

      if (matchingComplaint.chiefName != null &&
          matchingComplaint.chiefName!.isNotEmpty) {
        final complaintName = matchingComplaint.chiefName!;
        if (!selectedComplaints.contains(complaintName)) {
          selectedComplaints.add(complaintName);
        }
      } else if (name != null && name.toString().isNotEmpty) {
        final complaintName = name.toString();
        if (!selectedComplaints.contains(complaintName)) {
          selectedComplaints.add(complaintName);
        }
      }
    } catch (e) {
      if (name != null && name.toString().isNotEmpty) {
        final complaintName = name.toString();
        if (!selectedComplaints.contains(complaintName)) {
          selectedComplaints.add(complaintName);
        }
      }
    }
  }

  Future<void> _loadChiefComplaints() async {
    _isLoadingChiefComplaints.value = true;
    try {
      final clinicIdToUse = widget.branchId;

      await appointmentCtrl.getChiefComplaints(clinicId: clinicIdToUse);
      _chiefComplaintsList.value = appointmentCtrl.chiefComplaintsOptions;
    } catch (e) {
      warningToast(message: 'Failed to load chief complaints');
    } finally {
      _isLoadingChiefComplaints.value = false;
    }
  }

  Future<void> _loadMedicalHistory() async {
    _isLoadingMedicalHistory.value = true;
    try {
      await homeCtrl.getMedicalList();
      if (homeCtrl.medicalList.value != null) {
        _medicalHistoryList.value = homeCtrl.medicalList.value!;
      }
    } catch (e) {
      warningToast(message: 'Failed to load medical history');
    } finally {
      _isLoadingMedicalHistory.value = false;
    }
  }

  Future<void> _loadDoctors() async {
    _isLoadingDoctors.value = true;
    try {
      await appointmentCtrl.getAllDoctors(branchId: widget.branchId);
      _doctorsList.value = appointmentCtrl.doctorsList;
      if (widget.preSelectedDoctorId != null) {
        _selectedDoctorId = widget.preSelectedDoctorId;
      }
    } catch (e) {
      warningToast(message: 'Failed to load doctors');
    } finally {
      _isLoadingDoctors.value = false;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _dateController.dispose();
    _timeSlotController.dispose();
    _chiefComplaintsSearchController.dispose();
    _medicalHistorySearchController.dispose();
    _othersChiefComplaintController.dispose();
    _othersMedicalHistoryController.dispose();
    _selectedChiefComplaints.close();
    _selectedMedicalHistories.close();
    _isChiefComplaintsExpanded.close();
    _isMedicalHistoryExpanded.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Appointment Details',
          style: AppTextStyles.roboto.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 15, right: 14, top: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBasicInformationSection(),
              const SizedBox(height: 20),

              _buildChiefComplaintsSection(),
              const SizedBox(height: 20),

              _buildMedicalHistorySection(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBasicInformationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Personal Details',
          style: AppTextStyles.roboto.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.only(
            left: 10,
            right: 10,
            top: 10,
            bottom: 10,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildPlainTextField(
                      label: 'Name',
                      value: _nameController.text.isNotEmpty
                          ? _nameController.text
                          : 'Not provided',
                    ),
                  ),
                  Expanded(
                    child: _buildPlainTextField(
                      label: 'Appointment Type',
                      value: _appointmentType ?? 'Not provided',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: _buildPlainTextField(
                      label: 'Phone Number',
                      value: _phoneController.text.isNotEmpty
                          ? _phoneController.text
                          : 'Not provided',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildPlainTextField(
                      label: 'Email',
                      value: _emailController.text.isNotEmpty
                          ? _emailController.text
                          : 'Not provided',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildPlainTextField(
                      label: 'Doctor',
                      value: _getDoctorName(),
                    ),
                  ),
                  Expanded(
                    child: _buildPlainTextField(
                      label: 'Appointment Time Slot',
                      value: _timeSlotController.text.isNotEmpty
                          ? convertTimeSlotTo12Hour(_timeSlotController.text)
                          : 'Not provided',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildPlainTextField(
                      label: 'Appointment Date',
                      value: _dateController.text.isNotEmpty
                          ? _dateController.text
                          : 'Not provided',
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlainTextField({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.roboto.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: AppTextStyles.roboto.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  String _getDoctorName() {
    if (_doctorName != null && _doctorName!.isNotEmpty) {
      return _doctorName!;
    } else if (_selectedDoctorId != null) {
      final doctor = _doctorsList.firstWhereOrNull(
        (doc) => doc.doctorId == _selectedDoctorId,
      );
      return doctor?.fullName ?? 'No doctor selected';
    }
    return 'No doctor selected';
  }

  Widget _buildChiefComplaintsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Chief Complaints (Reasons to Visit)',
          style: AppTextStyles.roboto.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          padding: const EdgeInsets.only(
            left: 12,
            right: 12,
            top: 15,
            bottom: 15,
          ),
          child: Obx(() {
            if (_isLoadingChiefComplaints.value) {
              return const Center(child: CircularProgressIndicator());
            }

            if (_selectedChiefComplaints.isEmpty &&
                _othersChiefComplaintController.text.isEmpty) {
              return const Text('No complaints selected');
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _selectedChiefComplaints.map((complaint) {
                    if (complaint.toLowerCase() == 'others') {
                      return const SizedBox.shrink();
                    }
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        border: Border.all(
                          color: AppColors.primary,
                          width: 0.7,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        complaint,
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primary,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                Obx(() {
                  final isOthersSelected = _selectedChiefComplaints.any(
                    (item) => item.toLowerCase() == 'others',
                  );
                  final hasOtherValue =
                      _othersChiefComplaintController.text.isNotEmpty;

                  if (isOthersSelected || hasOtherValue) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: FormTextField(
                        controller: _othersChiefComplaintController,
                        hintText: 'Please specify...',
                        readOnly: true,
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),
              ],
            );
          }),
        ),
      ],
    );
  }

  Widget _buildMedicalHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Medical History',
          style: AppTextStyles.roboto.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          padding: const EdgeInsets.only(
            left: 12,
            right: 12,
            top: 15,
            bottom: 15,
          ),
          child: Obx(() {
            if (_isLoadingMedicalHistory.value) {
              return const Center(child: CircularProgressIndicator());
            }

            if (_selectedMedicalHistories.isEmpty &&
                _othersMedicalHistoryController.text.isEmpty) {
              return const Text('No medical history selected');
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final itemWidth = (constraints.maxWidth - 10) / 2;
                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _selectedMedicalHistories.map((history) {
                        if (history.toLowerCase() == 'others') {
                          return const SizedBox.shrink();
                        }
                        return SizedBox(
                          width: itemWidth,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              border: Border.all(
                                color: AppColors.primary,
                                width: 0.7,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              history,
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.primary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
                Obx(() {
                  final isOthersSelected = _selectedMedicalHistories.any(
                    (item) => item.toLowerCase() == 'others',
                  );
                  final hasOtherValue =
                      _othersMedicalHistoryController.text.isNotEmpty;

                  if (isOthersSelected || hasOtherValue) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: FormTextField(
                        controller: _othersMedicalHistoryController,
                        hintText: 'Please specify...',
                        readOnly: true,
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),
              ],
            );
          }),
        ),
      ],
    );
  }
}
