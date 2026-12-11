import 'package:atidi_patient/models/appointments_model/edit_appointment_response.dart';
import 'package:atidi_patient/screens/appointments_screen/appointment_details_controller.dart';
import 'package:atidi_patient/screens/appointments_screen/widgets/common_widgets.dart';
import 'package:atidi_patient/screens/appointments_screen/widgets/reschedule_header_section.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppointmentDetailsScreen extends StatefulWidget {
  final bool isBooking;
  final bool isReschedule;
  final Data? appointmentData;
  final int? branchId;
  final int? clinicId;
  final int? preSelectedDoctorId;
  final String? preSelectedDoctorName;
  final String? preSelectedDate;
  final String? preSelectedTimeSlot;

  const AppointmentDetailsScreen({
    super.key,
    this.isBooking = false,
    this.isReschedule = false,
    this.appointmentData,
    this.branchId,
    this.clinicId,
    this.preSelectedDoctorId,
    this.preSelectedDoctorName,
    this.preSelectedDate,
    this.preSelectedTimeSlot,
  });

  @override
  State<AppointmentDetailsScreen> createState() =>
      _AppointmentDetailsScreenState();
}

class _AppointmentDetailsScreenState extends State<AppointmentDetailsScreen> {
  late final AppointmentDetailsController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(
      AppointmentDetailsController(
        isBooking: widget.isBooking,
        isReschedule: widget.isReschedule,
        appointmentData: widget.appointmentData,
        branchId: widget.branchId,
        clinicId: widget.clinicId,
        preSelectedDoctorId: widget.preSelectedDoctorId,
        preSelectedDoctorName: widget.preSelectedDoctorName,
        preSelectedDate: widget.preSelectedDate,
        preSelectedTimeSlot: widget.preSelectedTimeSlot,
      ),
      tag: 'appointment_details_${widget.appointmentData?.id ?? 'new'}',
    );
  }

  @override
  void dispose() {
    Get.delete<AppointmentDetailsController>(
      tag: 'appointment_details_${widget.appointmentData?.id ?? 'new'}',
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.isReschedule)
              RescheduleHeaderSection(controller: controller),
            //      PatientInfoSection(controller: controller),
            // AppointmentDetailsSection(
            //   controller: controller,
            //   isReschedule: widget.isReschedule,
            // ),
            // if (!widget.isBooking)
            //   DoctorTimeSection(
            //     controller: controller,
            //     isReschedule: widget.isReschedule,
            //   ),
            // MedicalInfoSection(
            //   controller: controller,
            //   isReschedule: widget.isReschedule,
            // ),
            _buildAppointmentSummaryCard(),
            const SizedBox(height: 16),
            _buildChiefComplaintsCard(),
            const SizedBox(height: 16),
            _buildMedicalHistoryCard(),
            const SizedBox(height: 16),
            _buildSubmitButton(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 3,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black87),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        widget.isReschedule
            ? 'Reschedule Appointment'
            : widget.isBooking
            ? 'Book Appointment'
            : 'Appointment Details',
        style: AppTextStyles.roboto.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
      iconTheme: const IconThemeData(color: Colors.black87),
    );
  }

  Widget _buildAppointmentSummaryCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.only(left: 12, right: 12, top: 15, bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.isReschedule
                    ? 'Reschedule Appointment Summary'
                    : 'Appointment Summary',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              // GestureDetector(
              //   onTap: () {
              //   },
              //   child: Container(
              //     padding: const EdgeInsets.symmetric(
              //       horizontal: 10,
              //       vertical: 6,
              //     ),
              //     child: Text(
              //       'Edit',
              //       style: AppTextStyles.roboto.copyWith(
              //         fontSize: 14,
              //         fontWeight: FontWeight.w600,
              //         color: AppColors.primary,
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary.withOpacity(0.1)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Obx(
                        () => _buildSummaryItem(
                          'Patient',
                          '${controller.patientName.value}${controller.patientType.value.isNotEmpty ? ' (${controller.patientType.value})' : ''}',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => _buildSummaryItem(
                          'Phone',
                          controller.phoneNumber.value.isNotEmpty
                              ? controller.phoneNumber.value
                              : '-',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => _buildSummaryItem(
                          'Date',
                          _formatDateForDisplay(
                            controller.appointmentDate.value.isNotEmpty
                                ? controller.appointmentDate.value
                                : widget.preSelectedDate ?? '-',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Obx(
                        () => _buildSummaryItem(
                          'Doctor',
                          controller.selectedDoctorName.value.isNotEmpty
                              ? controller.selectedDoctorName.value
                              : widget.preSelectedDoctorName ?? '-',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => _buildSummaryItem(
                          'Email',
                          controller.emailAddress.value.isNotEmpty
                              ? controller.emailAddress.value
                              : '-',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => _buildSummaryItem(
                          'Time Slot',
                          controller.selectedTimeSlotName.value.isNotEmpty
                              ? controller.selectedTimeSlotName.value
                              : widget.preSelectedTimeSlot ?? '-',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Appointment Type *',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 5),
              widget.isReschedule
                  ? Obx(() {
                      final appointmentType =
                          controller.selectedAppointmentType.value ?? '';
                      controller.appointmentTypeController.text =
                          appointmentType;
                      return FormTextField(
                        controller: controller.appointmentTypeController,
                        readOnly: true,
                      );
                    })
                  : Obx(() {
                      final followUpResponse =
                          appointmentCtrl.followUpResponse.value;
                      final hasFollowUp = followUpResponse?.hasFollowUp;
                      final shouldShowFollowUp = hasFollowUp == 1;

                      final selectedType =
                          controller.selectedAppointmentType.value;
                      final appointmentTypeItems = <String>[
                        'New Appointment',
                        'Follow Up',
                      ];
                      String? normalizedValue = selectedType;
                      if (normalizedValue == 'New') {
                        normalizedValue = 'New Appointment';
                      }
                      final isValidValue =
                          normalizedValue != null &&
                          appointmentTypeItems.contains(normalizedValue);
                      final disabledItems = shouldShowFollowUp
                          ? <String>[]
                          : <String>['Follow Up'];

                      return FormDropdown(
                        key: ValueKey('appointment_type_$shouldShowFollowUp'),
                        value: isValidValue ? normalizedValue : null,
                        hint: 'Select appointment type',
                        items: appointmentTypeItems,
                        disabledItems: disabledItems,
                        onChanged: (value) {
                          if (value != null) {
                            controller.selectedAppointmentType.value = value;
                            controller.appointmentTypeController.text = value;
                            controller.appointmentTypeError.value = '';
                          }
                        },
                        hasError:
                            controller.appointmentTypeError.value.isNotEmpty,
                      );
                    }),
              Obx(
                () => controller.appointmentTypeError.value.isEmpty
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          controller.appointmentTypeError.value,
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Colors.red,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label :',
          style: AppTextStyles.roboto.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.roboto.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  String _formatDateForDisplay(String dateString) {
    if (dateString.isEmpty || dateString == '-') {
      return dateString;
    }

    try {
      final parts = dateString.split(' / ');
      if (parts.length == 3) {
        final day = int.tryParse(parts[0].trim()) ?? 0;
        final month = int.tryParse(parts[1].trim()) ?? 0;
        final year = int.tryParse(parts[2].trim()) ?? 0;

        if (day > 0 && month > 0 && year > 0) {
          const monthNames = [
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

          if (month >= 1 && month <= 12) {
            return '$day ${monthNames[month - 1]} $year';
          }
        }
      }
    } catch (e) {
      return dateString;
    }
    return dateString;
  }

  static const int _chiefComplaintsInitialCount = 8;
  static const int _medicalHistoryInitialCount = 8;

  Widget _buildChiefComplaintsCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.only(left: 12, right: 12, top: 15, bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Chief Complaints',
            style: AppTextStyles.roboto.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          if (!widget.isReschedule)
            Obx(() {
              final hasSearchText =
                  controller.chiefComplaintsSearchQuery.value.isNotEmpty;
              return TextField(
                controller: controller.chiefComplaintsSearchController,
                onChanged: (value) =>
                    controller.chiefComplaintsSearchQuery.value = value,
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 14,
                  color: Colors.black87,
                ),
                decoration: InputDecoration(
                  hintText: 'Search complaints...',
                  hintStyle: AppTextStyles.roboto.copyWith(
                    color: Colors.grey.shade400,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    size: 20,
                    color: Colors.grey.shade400,
                  ),
                  suffix: hasSearchText
                      ? InkWell(
                          onTap: () {
                            controller.chiefComplaintsSearchController.clear();
                            controller.chiefComplaintsSearchQuery.value = '';
                          },
                          child: Icon(
                            Icons.close,
                            size: 20,
                            color: Colors.grey.shade400,
                          ),
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFFF4F4F6),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
              );
            }),
          if (!widget.isReschedule) const SizedBox(height: 10),
          Obx(() {
            if (controller.isLoadingChiefComplaints.value ||
                appointmentCtrl.isLoadingChiefComplaints.value) {
              return const Center(child: CircularProgressIndicator());
            }

            final Map<int, int>? complaintIdMap;
            List<MapEntry<String, int>> optionEntries;
            if (widget.isReschedule) {
              optionEntries = controller.selectedChiefComplaints
                  .asMap()
                  .entries
                  .map((e) => MapEntry(e.value, e.key))
                  .toList();
              complaintIdMap = null;
            } else {
              final optionsData = controller.buildChiefComplaintsOptions();
              final allOptions = optionsData['options'] as List<String>;
              complaintIdMap = optionsData['idMap'] as Map<int, int>?;
              optionEntries = controller.filterOptions(
                allOptions,
                controller.chiefComplaintsSearchQuery.value.toLowerCase(),
              );
            }

            if (optionEntries.isEmpty) {
              return const Text('No complaints available');
            }

            final showAll = controller.isChiefComplaintsShowAll.value;
            final initialCount = _chiefComplaintsInitialCount;
            final hasMore =
                !widget.isReschedule &&
                optionEntries.length > initialCount &&
                !showAll;
            final displayEntries = widget.isReschedule
                ? optionEntries
                : (hasMore
                      ? optionEntries.take(initialCount).toList()
                      : optionEntries);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: displayEntries.map((entry) {
                    final complaint = entry.key;
                    final originalIndex = entry.value;
                    final isSelected = controller.selectedChiefComplaints
                        .contains(complaint);
                    return GestureDetector(
                      onTap: widget.isReschedule
                          ? null
                          : () {
                              controller.handleChiefComplaintSelection(
                                option: complaint,
                                originalIndex: originalIndex,
                                complaintIdMap: complaintIdMap ?? {},
                                selectedItems:
                                    controller.selectedChiefComplaints,
                                isSelected: isSelected,
                              );
                            },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.background
                              : Colors.transparent,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : Colors.grey.shade300,
                            width: 0.7,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          complaint,
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (hasMore)
                  GestureDetector(
                    onTap: () =>
                        controller.isChiefComplaintsShowAll.value = true,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        'Show more (${optionEntries.length - initialCount} more)',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                if (!widget.isReschedule &&
                    showAll &&
                    optionEntries.length > initialCount)
                  GestureDetector(
                    onTap: () =>
                        controller.isChiefComplaintsShowAll.value = false,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        'Show less',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                Obx(() {
                  final isOthersSelected = controller.selectedChiefComplaints
                      .any((item) => item.toLowerCase() == 'others');
                  final hasOtherValue =
                      controller.othersChiefComplaintController.text.isNotEmpty;

                  if (isOthersSelected ||
                      (widget.isReschedule && hasOtherValue)) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: FormTextField(
                        controller: controller.othersChiefComplaintController,
                        hintText: 'Please specify...',
                        readOnly: widget.isReschedule,
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMedicalHistoryCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.only(left: 12, right: 12, top: 15, bottom: 15),
      child: Column(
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
          if (!widget.isReschedule)
            Obx(() {
              final hasSearchText =
                  controller.medicalHistorySearchQuery.value.isNotEmpty;
              return TextField(
                controller: controller.medicalHistorySearchController,
                onChanged: (value) =>
                    controller.medicalHistorySearchQuery.value = value,
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 14,
                  color: Colors.black87,
                ),
                decoration: InputDecoration(
                  hintText: 'Search history...',
                  hintStyle: AppTextStyles.roboto.copyWith(
                    color: Colors.grey.shade400,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    size: 20,
                    color: Colors.grey.shade400,
                  ),
                  suffix: hasSearchText
                      ? InkWell(
                          onTap: () {
                            controller.medicalHistorySearchController.clear();
                            controller.medicalHistorySearchQuery.value = '';
                          },
                          child: Icon(
                            Icons.close,
                            size: 20,
                            color: Colors.grey.shade400,
                          ),
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFFF4F4F6),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
              );
            }),
          if (!widget.isReschedule) const SizedBox(height: 10),
          Obx(() {
            if (controller.isLoadingMedicalHistoryOptions.value) {
              return const Center(child: CircularProgressIndicator());
            }

            List<MapEntry<String, int>> optionEntries;
            if (widget.isReschedule) {
              optionEntries = controller.selectedMedicalHistories
                  .asMap()
                  .entries
                  .map((e) => MapEntry(e.value, e.key))
                  .toList();
            } else {
              final allOptions = controller.getMedicalHistoryOptions();
              optionEntries = controller.filterOptions(
                allOptions,
                controller.medicalHistorySearchQuery.value.toLowerCase(),
              );
            }

            if (optionEntries.isEmpty) {
              return const Text('No medical history options available');
            }

            final showAll = controller.isMedicalHistoryShowAll.value;
            final initialCount = _medicalHistoryInitialCount;
            final hasMore =
                !widget.isReschedule &&
                optionEntries.length > initialCount &&
                !showAll;
            final displayEntries = widget.isReschedule
                ? optionEntries
                : (hasMore
                      ? optionEntries.take(initialCount).toList()
                      : optionEntries);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final itemWidth = (constraints.maxWidth - 10) / 2;
                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: displayEntries.map((entry) {
                        final history = entry.key;
                        return SizedBox(
                          width: itemWidth,
                          child: Obx(() {
                            final isSelected = controller
                                .selectedMedicalHistories
                                .contains(history);
                            return GestureDetector(
                              onTap: widget.isReschedule
                                  ? null
                                  : () {
                                      controller.toggleSimpleSelection(
                                        controller.selectedMedicalHistories,
                                        history,
                                        isSelected,
                                      );
                                    },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.background
                                      : AppColors.surface,
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.border,
                                    width: 0.7,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  history,
                                  style: AppTextStyles.roboto.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.textPrimary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            );
                          }),
                        );
                      }).toList(),
                    );
                  },
                ),
                if (hasMore)
                  GestureDetector(
                    onTap: () =>
                        controller.isMedicalHistoryShowAll.value = true,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        'Show more (${optionEntries.length - initialCount} more)',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                if (!widget.isReschedule &&
                    showAll &&
                    optionEntries.length > initialCount)
                  GestureDetector(
                    onTap: () =>
                        controller.isMedicalHistoryShowAll.value = false,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        'Show less',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                Obx(() {
                  final isOthersSelected = controller.selectedMedicalHistories
                      .any((item) => item.toLowerCase() == 'others');
                  final hasOtherValue =
                      controller.othersMedicalHistoryController.text.isNotEmpty;

                  if (isOthersSelected ||
                      (widget.isReschedule && hasOtherValue)) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: FormTextField(
                        controller: controller.othersMedicalHistoryController,
                        hintText: 'Please specify...',
                        readOnly: widget.isReschedule,
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: (widget.isBooking || widget.appointmentData != null)
            ? () => controller.submitAppointment()
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
        child: Text(
          widget.isReschedule
              ? 'Reschedule Appointment'
              : widget.isBooking
              ? 'Book appointment'
              : 'Update appointment',
          style: AppTextStyles.roboto.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.surface,
          ),
        ),
      ),
    );
  }
}
