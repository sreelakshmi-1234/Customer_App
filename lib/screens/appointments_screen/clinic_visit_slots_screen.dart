import 'package:atidi_patient/models/home_model/view_clinic_response.dart';
import 'package:atidi_patient/screens/appointments_screen/appointment_details_screen.dart';
import 'package:atidi_patient/screens/appointments_screen/clinic_visit_slots_controller.dart';
import 'package:atidi_patient/utils/assets.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ClinicVisitSlotsScreen extends StatelessWidget {
  final int? branchId;
  final int? doctorId;
  final Clinics? clinics;
  final String? doctorImage;
  const ClinicVisitSlotsScreen({
    super.key,
    this.branchId,
    this.doctorId,
    this.clinics,
    this.doctorImage,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      ClinicVisitSlotsController(
        branchId: branchId,
        doctorId: doctorId,
        clinics: clinics,
        doctorImage: doctorImage,
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          Obx(() => _buildHeader(context, controller, clinics)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(() => _buildDoctorSelector(controller)),
                  const SizedBox(height: 20),
                  Obx(() => _buildDateTabs(context, controller)),
                  const SizedBox(height: 20),
                  // Obx(() {
                  //   return Text(
                  //     controller.getSelectedDateDisplay(),
                  //     style: AppTextStyles.roboto.copyWith(
                  //       fontSize: 16,
                  //       fontWeight: FontWeight.w600,
                  //       color: AppColors.textPrimary,
                  //     ),
                  //   );
                  // }),
                  // const SizedBox(height: 10),
                  Obx(() => _buildSlotsContent(controller)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty || imagePath == 'null') {
      return '';
    }
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return imagePath;
    }
    return '${splashCtrl.s3BucketLink.value}$imagePath';
  }

  Widget _buildHeader(
    BuildContext context,
    ClinicVisitSlotsController controller,
    Clinics? clinics,
  ) {
    final currentDoctorId = controller.getCurrentDoctorId();
    final doctor = currentDoctorId != null
        ? appointmentCtrl.doctorsList.firstWhereOrNull(
            (d) =>
                (d.doctorId != null && d.doctorId == currentDoctorId) ||
                (d.userId != null && d.userId == currentDoctorId),
          )
        : null;
    final showDoctor = doctor != null;

    String? doctorProfileImage;
    if (showDoctor) {
      final users = homeCtrl.viewClinicsResponse.value?.users;
      if (users != null && users.isNotEmpty) {
        final user = users.firstWhereOrNull(
          (u) =>
              (u.userId != null && u.userId == currentDoctorId) ||
              (doctor.doctorId != null && u.userId == doctor.doctorId) ||
              (doctor.userId != null && u.userId == doctor.userId),
        );
        if (user?.profile != null &&
            user!.profile!.isNotEmpty &&
            user.profile != 'null') {
          doctorProfileImage = user.profile;
        }
      }
      if (doctorProfileImage == null &&
          controller.doctorImage != null &&
          controller.doctorImage!.isNotEmpty &&
          controller.doctorImage != 'null') {
        doctorProfileImage = controller.doctorImage;
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top,
        bottom: 10,
        left: 10,
        right: 10,
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: AppColors.textPrimary,
                ),
                onPressed: () => Get.back(),
              ),
              if (showDoctor)
                (doctorProfileImage != null &&
                        doctorProfileImage.isNotEmpty &&
                        doctorProfileImage != 'null')
                    ? (() {
                        final imageUrl = _getImageUrl(doctorProfileImage);
                        return imageUrl.isNotEmpty
                            ? CircleAvatar(
                                radius: 20,
                                child: ClipOval(
                                  child: Image.network(
                                    imageUrl,
                                    width: 40,
                                    height: 40,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        width: 40,
                                        height: 40,
                                        color: Colors.grey.shade300,
                                        child: Center(
                                          child: Text(
                                            doctor.fullName?.isNotEmpty == true
                                                ? doctor.fullName![0]
                                                      .toUpperCase()
                                                : 'D',
                                            style: AppTextStyles.roboto
                                                .copyWith(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.primary,
                                                ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              )
                            : CircleAvatar(
                                radius: 20,
                                backgroundColor: Colors.grey.shade300,
                                child: Text(
                                  doctor.fullName?.isNotEmpty == true
                                      ? doctor.fullName![0].toUpperCase()
                                      : 'D',
                                  style: AppTextStyles.roboto.copyWith(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              );
                      })()
                    : CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.grey.shade300,
                        child: Text(
                          doctor.fullName?.isNotEmpty == true
                              ? doctor.fullName![0].toUpperCase()
                              : 'D',
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      )
              else if (clinics?.clinicLogo != null &&
                  clinics!.clinicLogo!.isNotEmpty &&
                  clinics.clinicLogo != 'null')
                CircleAvatar(
                  radius: 20,
                  child: ClipOval(
                    child: Image.network(
                      _getImageUrl(clinics.clinicLogo),
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 40,
                          height: 40,
                          color: Colors.grey.shade300,
                          child: Center(
                            child: Text(
                              clinics.clinicName?.isNotEmpty == true
                                  ? clinics.clinicName![0].toUpperCase()
                                  : 'C',
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                )
              else if (clinics?.clinicImages != null &&
                  clinics!.clinicImages!.isNotEmpty &&
                  clinics.clinicImages![0].clinicImages != null &&
                  clinics.clinicImages![0].clinicImages != 'null' &&
                  clinics.clinicImages![0].clinicImages!.isNotEmpty)
                CircleAvatar(
                  radius: 20,
                  child: ClipOval(
                    child: Image.network(
                      _getImageUrl(clinics.clinicImages![0].clinicImages),
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 40,
                          height: 40,
                          color: Colors.grey.shade300,
                          child: Center(
                            child: Text(
                              clinics.clinicName?.isNotEmpty == true
                                  ? clinics.clinicName![0].toUpperCase()
                                  : 'C',
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                )
              else
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.grey.shade300,
                  child: Text(
                    clinics?.clinicName?.isNotEmpty == true
                        ? clinics!.clinicName![0].toUpperCase()
                        : 'C',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      showDoctor
                          ? (doctor.fullName ?? 'Doctor')
                          : (clinics?.clinicName ?? 'Clinic'),
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (showDoctor && doctor.designation != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        doctor.designation!,
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 12,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ] else if (!showDoctor &&
                        clinics?.branchName != null &&
                        clinics!.branchName!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        clinics.branchName!,
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 12,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ] else if (!showDoctor &&
                        clinics?.clinicLocation != null &&
                        clinics!.clinicLocation!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        clinics.clinicLocation!,
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 12,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorSelector(ClinicVisitSlotsController controller) {
    final doctorsVisibleStatus = controller.getDoctorsVisibleStatus();
    if (doctorsVisibleStatus != 1) {
      return const SizedBox.shrink();
    }

    return Obx(() {
      if (appointmentCtrl.isLoadingDoctors.value) {
        return Skeletonizer(
          enabled: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(
                3,
                (index) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.border, width: 1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Loading...',
                    style: TextStyle(color: Colors.transparent),
                  ),
                ),
              ),
            ),
          ),
        );
      }

      final doctorsList = appointmentCtrl.doctorsList
          .where(
            (doctor) =>
                doctor.doctorId != null &&
                (doctor.fullName?.isNotEmpty ?? false),
          )
          .toList();

      if (doctorsList.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                AppImages.stethoscope,
                width: 18,
                height: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Select Doctor',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: doctorsList.map((doctor) {
              return Obx(() {
                final currentDoctorId = controller.getCurrentDoctorId();
                final isSelected =
                    currentDoctorId != null &&
                    (doctor.doctorId == currentDoctorId ||
                        doctor.userId == currentDoctorId);

                return GestureDetector(
                  onTap: () {
                    if (isSelected) {
                      controller.selectDoctor(null);
                    } else {
                      final idToSelect = doctor.doctorId ?? doctor.userId;
                      if (idToSelect != null) {
                        controller.selectDoctor(idToSelect);
                      }
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.transparent
                          : AppColors.surface,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.border,
                        width: 0.5,
                      ),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      doctor.fullName ?? 'Unknown',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                );
              });
            }).toList(),
          ),
        ],
      );
    });
  }

  Widget _buildDateTabs(
    BuildContext context,
    ClinicVisitSlotsController controller,
  ) {
    final dates = controller.getDateTabs();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 18,
              color: AppColors.primary,
            ),
            const SizedBox(width: 8),
            Text(
              'Select Date',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ...dates.asMap().entries.map((entry) {
                final index = entry.key;
                final date = entry.value;
                final isSelected =
                    index == controller.selectedDateIndex.value &&
                    controller.customSelectedDate.value == null;

                return GestureDetector(
                  onTap: () => controller.selectDate(index),
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.border,
                        width: isSelected ? 1 : 0.5,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          date['label'] ?? '',
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Obx(() {
                          if (index == controller.selectedDateIndex.value &&
                              controller.customSelectedDate.value == null) {
                            final allSlots = <String>[];
                            final currentDoctorId = controller
                                .getCurrentDoctorId();
                            if (currentDoctorId != null) {
                              final timeSlotsResponse =
                                  appointmentCtrl.timeSlotsResponse.value;
                              if (timeSlotsResponse?.schedule != null) {
                                for (var schedule
                                    in timeSlotsResponse!.schedule!) {
                                  if (schedule.slots != null &&
                                      schedule.slots!.isNotEmpty) {
                                    allSlots.addAll(schedule.slots!);
                                  }
                                }
                              }
                            } else {
                              final clinicSlots =
                                  appointmentCtrl.clinicSlotsOptions;
                              for (var schedule in clinicSlots) {
                                if (schedule.slots != null &&
                                    schedule.slots!.isNotEmpty) {
                                  allSlots.addAll(schedule.slots!);
                                }
                              }
                            }
                            final slotCount = allSlots.length;
                            return Text(
                              '$slotCount slots available',
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 10,
                                color: AppColors.success,
                              ),
                            );
                          }
                          return const Center(child: SizedBox(height: 14));
                        }),
                      ],
                    ),
                  ),
                );
              }).toList(),
              GestureDetector(
                onTap: () => _showDatePicker(context, controller),
                child: Obx(() {
                  final isCustomDateSelected =
                      controller.customSelectedDate.value != null;
                  return Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isCustomDateSelected
                          ? AppColors.surface
                          : AppColors.surface,
                      border: Border.all(
                        color: isCustomDateSelected
                            ? AppColors.primary
                            : AppColors.border,
                        width: isCustomDateSelected ? 1 : 0.5,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 16,
                              color: isCustomDateSelected
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Select Date',
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isCustomDateSelected
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        isCustomDateSelected
                            ? Obx(() {
                                final allSlots = <String>[];
                                final currentDoctorId = controller
                                    .getCurrentDoctorId();
                                if (currentDoctorId != null) {
                                  final timeSlotsResponse =
                                      appointmentCtrl.timeSlotsResponse.value;
                                  if (timeSlotsResponse?.schedule != null) {
                                    for (var schedule
                                        in timeSlotsResponse!.schedule!) {
                                      if (schedule.slots != null &&
                                          schedule.slots!.isNotEmpty) {
                                        allSlots.addAll(schedule.slots!);
                                      }
                                    }
                                  }
                                } else {
                                  final clinicSlots =
                                      appointmentCtrl.clinicSlotsOptions;
                                  for (var schedule in clinicSlots) {
                                    if (schedule.slots != null &&
                                        schedule.slots!.isNotEmpty) {
                                      allSlots.addAll(schedule.slots!);
                                    }
                                  }
                                }
                                final slotCount = allSlots.length;
                                return Text(
                                  '$slotCount slots available',
                                  style: AppTextStyles.roboto.copyWith(
                                    fontSize: 10,
                                    color: AppColors.success,
                                  ),
                                );
                              })
                            : const Center(child: SizedBox(height: 14)),
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showDatePicker(
    BuildContext context,
    ClinicVisitSlotsController controller,
  ) async {
    final now = DateTime.now();
    final firstDate = now;
    final lastDate = now.add(const Duration(days: 365));

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: controller.customSelectedDate.value ?? now,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      controller.selectCustomDate(pickedDate);
    }
  }

  Widget _buildTimeSlotsSection(
    String title,
    List<String> slots,
    ClinicVisitSlotsController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.wb_sunny, color: AppColors.warning, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: AppTextStyles.roboto.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Column(
          children: [
            for (int i = 0; i < slots.length; i += 2)
              Padding(
                padding: EdgeInsets.only(bottom: i + 2 < slots.length ? 10 : 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Obx(() {
                        final slot = slots[i];
                        final isSelected =
                            controller.selectedTimeSlot.value == slot;
                        return GestureDetector(
                          onTap: () {
                            controller.selectTimeSlot(slot);
                            if (controller.selectedTimeSlot.value == null ||
                                controller.selectedTimeSlot.value!.isEmpty) {
                              return;
                            }
                            appointmentCtrl.getFollowUpDetails(
                              branchId: branchId,
                            );
                            final selectedDoctorId = controller
                                .getCurrentDoctorId();
                            final selectedDate = controller
                                .getSelectedDateForBooking();
                            final selectedTimeSlot =
                                controller.selectedTimeSlot.value;
                            Get.to(
                              () => AppointmentDetailsScreen(
                                isBooking: true,
                                branchId: branchId,
                                clinicId: clinics?.clinicId,
                                preSelectedDoctorId: selectedDoctorId,
                                preSelectedDate: selectedDate,
                                preSelectedTimeSlot: selectedTimeSlot,
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.transparent
                                  : AppColors.surface,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.border,
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                slot,
                                style: AppTextStyles.roboto.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    if (i + 1 < slots.length) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: Obx(() {
                          final slot = slots[i + 1];
                          final isSelected =
                              controller.selectedTimeSlot.value == slot;
                          return GestureDetector(
                            onTap: () {
                              controller.selectTimeSlot(slot);
                              if (controller.selectedTimeSlot.value == null ||
                                  controller.selectedTimeSlot.value!.isEmpty) {
                                return;
                              }
                              appointmentCtrl.getFollowUpDetails(
                                branchId: branchId,
                              );
                              final selectedDoctorId = controller
                                  .getCurrentDoctorId();
                              final selectedDate = controller
                                  .getSelectedDateForBooking();
                              final selectedTimeSlot =
                                  controller.selectedTimeSlot.value;
                              Get.to(
                                () => AppointmentDetailsScreen(
                                  isBooking: true,
                                  branchId: branchId,
                                  clinicId: clinics?.clinicId,
                                  preSelectedDoctorId: selectedDoctorId,
                                  preSelectedDate: selectedDate,
                                  preSelectedTimeSlot: selectedTimeSlot,
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.transparent
                                    : AppColors.surface,
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.border,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  slot,
                                  style: AppTextStyles.roboto.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ] else
                      const Expanded(child: SizedBox()),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildSlotsContent(ClinicVisitSlotsController controller) {
    if (appointmentCtrl.isLoadingTimeSlots.value) {
      return Skeletonizer(
        enabled: true,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(width: 20, height: 20, color: Colors.grey),
                  const SizedBox(width: 8),
                  Container(width: 120, height: 16, color: Colors.grey),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(
                  6,
                  (index) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.border, width: 1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      '10:00 AM',
                      style: TextStyle(color: Colors.transparent),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(width: 20, height: 20, color: Colors.grey),
                  const SizedBox(width: 8),
                  Container(width: 120, height: 16, color: Colors.grey),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(
                  6,
                  (index) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.border, width: 1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      '2:00 PM',
                      style: TextStyle(color: Colors.transparent),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final allSlots = <String>[];
    final currentDoctorId = controller.getCurrentDoctorId();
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

    allSlots.sort((a, b) {
      try {
        final partsA = a.split(' ');
        final timePartA = partsA[0];
        final periodA = partsA.length > 1 ? partsA[1] : '';
        final hourMinuteA = timePartA.split(':');
        int hourA = int.parse(hourMinuteA[0]);
        final minuteA = int.parse(hourMinuteA[1]);
        if (periodA.toUpperCase() == 'PM' && hourA != 12) hourA += 12;
        if (periodA.toUpperCase() == 'AM' && hourA == 12) hourA = 0;
        final timeA = DateTime(2000, 1, 1, hourA, minuteA);

        final partsB = b.split(' ');
        final timePartB = partsB[0];
        final periodB = partsB.length > 1 ? partsB[1] : '';
        final hourMinuteB = timePartB.split(':');
        int hourB = int.parse(hourMinuteB[0]);
        final minuteB = int.parse(hourMinuteB[1]);
        if (periodB.toUpperCase() == 'PM' && hourB != 12) hourB += 12;
        if (periodB.toUpperCase() == 'AM' && hourB == 12) hourB = 0;
        final timeB = DateTime(2000, 1, 1, hourB, minuteB);

        return timeA.compareTo(timeB);
      } catch (e) {
        return 0;
      }
    });

    if (allSlots.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Text(
            'No slots available',
            style: AppTextStyles.roboto.copyWith(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    final morningSlots = controller.filterSlotsByPeriod(allSlots, 'morning');
    final afternoonSlots = controller.filterSlotsByPeriod(
      allSlots,
      'afternoon',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.access_time, color: AppColors.primary, size: 18),
            const SizedBox(width: 8),
            Text(
              'Available Slots',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        if (morningSlots.isNotEmpty) ...[
          _buildTimeSlotsSection('Morning', morningSlots, controller),
          const SizedBox(height: 10),
        ],
        if (afternoonSlots.isNotEmpty)
          _buildTimeSlotsSection('Afternoon', afternoonSlots, controller),
        const SizedBox(height: 30),
      ],
    );
  }
}
