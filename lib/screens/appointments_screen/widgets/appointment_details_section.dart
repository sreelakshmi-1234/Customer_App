import 'package:atidi_patient/screens/appointments_screen/appointment_details_controller.dart';
import 'package:atidi_patient/screens/appointments_screen/widgets/common_widgets.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppointmentDetailsSection extends StatelessWidget {
  final AppointmentDetailsController controller;
  final bool isReschedule;

  const AppointmentDetailsSection({
    super.key,
    required this.controller,
    required this.isReschedule,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormLabel('Appointment Type *'),
        const SizedBox(height: 8),
        isReschedule ? _buildReadOnlyType() : _buildDropdown(),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildReadOnlyType() {
    return Obx(() {
      final appointmentType = controller.selectedAppointmentType.value ?? '';
      controller.appointmentTypeController.text = appointmentType;
      return FormTextField(
        controller: controller.appointmentTypeController,
        readOnly: true,
      );
    });
  }

  Widget _buildDropdown() {
    return Obx(() {
      final followUpResponse = appointmentCtrl.followUpResponse.value;
      final hasFollowUp = followUpResponse?.hasFollowUp;
      final shouldShowFollowUp = hasFollowUp == 1;

      final selectedType = controller.selectedAppointmentType.value;
      final appointmentTypeItems = <String>['New Appointment', 'Follow Up'];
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
        hint: 'Select Appointment Type',
        items: appointmentTypeItems,
        disabledItems: disabledItems,
        onChanged: (value) {
          if (value != null) {
            controller.selectedAppointmentType.value = value;
            controller.appointmentTypeController.text = value;
          }
        },
      );
    });
  }
}
