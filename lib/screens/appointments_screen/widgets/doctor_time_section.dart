import 'package:atidi_patient/screens/appointments_screen/appointment_details_controller.dart';
import 'package:atidi_patient/screens/appointments_screen/widgets/common_widgets.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DoctorTimeSection extends StatelessWidget {
  final AppointmentDetailsController controller;
  final bool isReschedule;

  const DoctorTimeSection({
    super.key,
    required this.controller,
    required this.isReschedule,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(() {
          final doctorsVisibleStatus =
              appointmentCtrl.doctorsResponse.value?.doctorsVisibleStatus;
          final shouldShowDoctor =
              doctorsVisibleStatus == 1 ||
              (isReschedule && controller.selectedDoctorId.value != null);
          if (shouldShowDoctor) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FormLabel('Doctor'),
                const SizedBox(height: 8),
                _buildDoctorField(),
                const SizedBox(height: 16),
              ],
            );
          }
          return const SizedBox.shrink();
        }),
        FormLabel(
          isReschedule ? 'Reschedule Date *' : 'Appointment Date *',
          isBlue: isReschedule,
        ),
        const SizedBox(height: 8),
        _buildDateField(context),
        const SizedBox(height: 16),
        FormLabel(
          isReschedule ? 'Reschedule Time Slot *' : 'Appointment Time *',
          isBlue: isReschedule,
        ),
        const SizedBox(height: 8),
        _buildTimeSlotField(),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildDoctorField() {
    return Obx(() {
      if (controller.isLoadingDoctors.value ||
          appointmentCtrl.isLoadingDoctors.value) {
        return const LoadingContainer();
      }

      final doctorsList = appointmentCtrl.doctorsList
          .where(
            (doctor) =>
                doctor.doctorId != null &&
                (doctor.fullName?.isNotEmpty ?? false),
          )
          .toList();

      if (doctorsList.isEmpty) {
        if (appointmentCtrl.doctorsList.isEmpty) {
          return const EmptyStateContainer('No doctors available');
        }
        return const EmptyStateContainer('No doctors available');
      }

      return _buildDoctorExpandableForm(doctorsList);
    });
  }

  Widget _buildDoctorExpandableForm(List doctorsList) {
    return Obx(() {
      final searchQuery = controller.doctorsSearchQuery.value.toLowerCase();
      final filteredDoctors = controller.filterDoctors(
        doctorsList,
        searchQuery,
      );

      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            _buildDoctorHeader(),
            if (controller.isDoctorsExpanded.value)
              _buildDoctorList(filteredDoctors),
          ],
        ),
      );
    });
  }

  Widget _buildDoctorHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Obx(
              () => Text(
                controller.selectedDoctorName.value.isNotEmpty
                    ? controller.selectedDoctorName.value
                    : 'Select Doctor',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 14,
                  color: controller.selectedDoctorName.value.isNotEmpty
                      ? Colors.black87
                      : Colors.grey.shade400,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              controller.isDoctorsExpanded.value =
                  !controller.isDoctorsExpanded.value;
            },
            child: Icon(
              controller.isDoctorsExpanded.value
                  ? Icons.keyboard_arrow_up
                  : Icons.keyboard_arrow_down,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorList(List filteredDoctors) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 300),
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = (constraints.maxWidth - 16) / 2;
            return Wrap(
              spacing: 16,
              runSpacing: 12,
              children: filteredDoctors.map((doctor) {
                return Obx(() {
                  final isSelected =
                      controller.selectedDoctorId.value != null &&
                      controller.selectedDoctorId.value == doctor.doctorId;

                  return SizedBox(
                    width: itemWidth,
                    child: GestureDetector(
                      onTap: () {
                        controller.handleDoctorSelection(
                          doctor: doctor,
                          isSelected: isSelected,
                        );
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CheckboxContainer(isSelected: isSelected),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              doctor.fullName ?? 'Unknown',
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                });
              }).toList(),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDateField(BuildContext context) {
    return Obx(() {
      controller.dateController.text = controller.appointmentDate.value;
      final isEditMode =
          !isReschedule &&
          !controller.isBooking &&
          controller.appointmentData != null;

      return FormTextField(
        controller: controller.dateController,
        readOnly: true,
        suffixIcon: isEditMode
            ? null
            : IconButton(
                icon: const Icon(Icons.calendar_today, color: Colors.black87),
                onPressed: () => controller.selectDate(context),
              ),
      );
    });
  }

  Widget _buildTimeSlotField() {
    return Obx(() {
      final isDateSelected = controller.appointmentDate.value.isNotEmpty;

      if (!isDateSelected) {
        return _buildDisabledTimeSlotField();
      }

      if ((controller.isLoadingTimeSlots.value ||
              appointmentCtrl.isLoadingTimeSlots.value) &&
          controller.selectedTimeSlot.value != null &&
          controller.selectedTimeSlot.value!.isNotEmpty) {
        return _buildTimeSlotsExpandableForm(
          timeSlots: [controller.selectedTimeSlot.value!],
        );
      }

      if (controller.isLoadingTimeSlots.value ||
          appointmentCtrl.isLoadingTimeSlots.value) {
        return const LoadingContainer();
      }

      final timeSlots = controller.getAvailableTimeSlots();
      if (timeSlots.isEmpty && controller.selectedTimeSlot.value != null) {
        return _buildTimeSlotsExpandableForm(
          timeSlots: [controller.selectedTimeSlot.value!],
        );
      }

      if (timeSlots.isEmpty) {
        return const EmptyStateContainer('No time slots available');
      }

      return _buildTimeSlotsExpandableForm(timeSlots: timeSlots);
    });
  }

  Widget _buildTimeSlotsExpandableForm({required List<String> timeSlots}) {
    return Obx(() {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            _buildTimeSlotHeader(),
            if (controller.isTimeSlotsExpanded.value)
              _buildTimeSlotList(timeSlots),
          ],
        ),
      );
    });
  }

  Widget _buildTimeSlotHeader() {
    return GestureDetector(
      onTap: () {
        controller.isTimeSlotsExpanded.value =
            !controller.isTimeSlotsExpanded.value;
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Obx(
                () => Text(
                  controller.selectedTimeSlotName.value.isNotEmpty
                      ? controller.selectedTimeSlotName.value
                      : 'Select time slot',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    color: controller.selectedTimeSlotName.value.isNotEmpty
                        ? Colors.black87
                        : Colors.grey.shade400,
                  ),
                ),
              ),
            ),
            Icon(
              controller.isTimeSlotsExpanded.value
                  ? Icons.keyboard_arrow_up
                  : Icons.keyboard_arrow_down,
              color: Colors.black87,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSlotList(List<String> timeSlots) {
    final isEditMode =
        !isReschedule &&
        !controller.isBooking &&
        controller.appointmentData != null;

    final isSingleSlot = timeSlots.length == 1;

    return Container(
      constraints: const BoxConstraints(maxHeight: 300),
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = isSingleSlot
                ? constraints.maxWidth
                : (constraints.maxWidth - 16) / 2;
            return Wrap(
              alignment: isSingleSlot
                  ? WrapAlignment.start
                  : WrapAlignment.start,
              spacing: 16,
              runSpacing: 12,
              children: timeSlots.map((slot) {
                return Obx(() {
                  final isSelected = controller.selectedTimeSlot.value == slot;
                  return SizedBox(
                    width: itemWidth,
                    child: isEditMode
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary.withOpacity(0.1)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: isSingleSlot
                                ? Alignment.centerLeft
                                : Alignment.center,
                            child: Text(
                              slot,
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.black87,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: isSingleSlot
                                  ? TextAlign.left
                                  : TextAlign.center,
                            ),
                          )
                        : GestureDetector(
                            onTap: () {
                              controller.handleTimeSlotSelection(
                                slot,
                                isSelected,
                              );
                            },
                            child: Row(
                              mainAxisSize: isSingleSlot
                                  ? MainAxisSize.max
                                  : MainAxisSize.min,
                              children: [
                                CheckboxContainer(isSelected: isSelected),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    slot,
                                    style: AppTextStyles.roboto.copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black87,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  );
                });
              }).toList(),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDisabledTimeSlotField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Select time slot',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 14,
                color: Colors.grey.shade400,
              ),
            ),
          ),
          Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade400),
        ],
      ),
    );
  }
}
