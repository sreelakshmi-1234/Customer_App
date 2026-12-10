import 'package:atidi_patient/screens/appointments_screen/appointment_details_controller.dart';
import 'package:atidi_patient/screens/appointments_screen/widgets/common_widgets.dart';
import 'package:atidi_patient/screens/appointments_screen/widgets/expandable_form_widget.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MedicalInfoSection extends StatelessWidget {
  final AppointmentDetailsController controller;
  final bool isReschedule;

  const MedicalInfoSection({
    super.key,
    required this.controller,
    required this.isReschedule,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormLabel('Chief Complaints (Reasons to Visit)'),
        const SizedBox(height: 8),
        _buildChiefComplaintsField(),
        const SizedBox(height: 16),
        FormLabel('Medical History'),
        const SizedBox(height: 8),
        _buildMedicalHistoryField(),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildChiefComplaintsField() {
    return Obx(() {
      if (controller.isLoadingChiefComplaints.value ||
          appointmentCtrl.isLoadingChiefComplaints.value) {
        return const LoadingContainer();
      }

      final optionsData = controller.buildChiefComplaintsOptions();
      if (optionsData['options'].isEmpty &&
          appointmentCtrl.chiefComplaintsOptions.isNotEmpty) {
        return const EmptyStateContainer(
          'No chief complaints options available',
        );
      }

      return ExpandableFormWidget(
        controller: controller,
        title: 'Chief Complaints',
        hint: 'Search reasons...',
        isExpanded: controller.isChiefComplaintsExpanded,
        searchController: controller.chiefComplaintsSearchController,
        options: optionsData['options'] as List<String>,
        selectedItems: controller.selectedChiefComplaints,
        complaintIdMap: optionsData['idMap'] as Map<int, int>?,
        isReadOnly: isReschedule,
        searchQuery: controller.chiefComplaintsSearchQuery,
      );
    });
  }

  Widget _buildMedicalHistoryField() {
    return Obx(() {
      if (controller.isLoadingMedicalHistoryOptions.value ||
          homeCtrl.isLoadingAppointments.value) {
        return const LoadingContainer();
      }

      final medicalHistoryOptions = controller.getMedicalHistoryOptions();
      if (medicalHistoryOptions.isEmpty && homeCtrl.medicalList.value != null) {
        return const EmptyStateContainer(
          'No medical history options available',
        );
      }

      return ExpandableFormWidget(
        controller: controller,
        title: 'Medical History',
        hint: 'Search History...',
        isExpanded: controller.isMedicalHistoryExpanded,
        searchController: controller.medicalHistorySearchController,
        options: medicalHistoryOptions,
        selectedItems: controller.selectedMedicalHistories,
        isReadOnly: isReschedule,
        searchQuery: controller.medicalHistorySearchQuery,
      );
    });
  }
}
