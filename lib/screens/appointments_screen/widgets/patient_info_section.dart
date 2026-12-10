import 'package:atidi_patient/screens/appointments_screen/appointment_details_controller.dart';
import 'package:atidi_patient/screens/appointments_screen/widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PatientInfoSection extends StatelessWidget {
  final AppointmentDetailsController controller;

  const PatientInfoSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormLabel('Name'),
        const SizedBox(height: 8),
        Obx(() {
          controller.nameController.text = controller.patientName.value;
          return FormTextField(
            controller: controller.nameController,
            readOnly: true,
          );
        }),
        const SizedBox(height: 16),
        FormLabel('Patient Type'),
        const SizedBox(height: 8),
        Obx(() {
          controller.patientTypeController.text = controller.patientType.value;
          return FormTextField(
            controller: controller.patientTypeController,
            readOnly: true,
          );
        }),
        const SizedBox(height: 16),
        FormLabel('Phone Number'),
        const SizedBox(height: 8),
        Obx(() {
          controller.phoneController.text = controller.phoneNumber.value;
          return FormTextField(
            controller: controller.phoneController,
            readOnly: true,
          );
        }),
        const SizedBox(height: 16),
        FormLabel('Email'),
        const SizedBox(height: 8),
        Obx(() {
          controller.emailController.text = controller.emailAddress.value;
          return FormTextField(
            controller: controller.emailController,
            readOnly: true,
          );
        }),
        const SizedBox(height: 16),
      ],
    );
  }
}
