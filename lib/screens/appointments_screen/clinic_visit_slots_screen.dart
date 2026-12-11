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
                          if (controller.isLoadingAvailability.value &&
                              controller.getAvailabilityForDate(
                                    date['date'] as DateTime,
                                  ) ==
                                  null) {
                            return const SizedBox(height: 14);
                          }
                          return Text(
                            '${controller.getSlotCountForDateTab(index)} slots available',
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 10,
                              color: AppColors.success,
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              }),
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
                              isCustomDateSelected
                                  ? controller.getSelectedDateDisplay()
                                  : 'Select Date',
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
    final initialDate = controller.customSelectedDate.value ?? now;
    var displayedMonth = DateTime(initialDate.year, initialDate.month);
    await controller.loadMonthAvailability(displayedMonth);
    if (!context.mounted) return;

    final pickedDate = await showDialog<DateTime>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final today = DateTime(now.year, now.month, now.day);
          final lastDate = today.add(const Duration(days: 365));
          final monthStart = DateTime(
            displayedMonth.year,
            displayedMonth.month,
          );
          final firstWeekday = monthStart.weekday % 7;
          final daysInMonth = DateUtils.getDaysInMonth(
            displayedMonth.year,
            displayedMonth.month,
          );
          final weekCount = (firstWeekday + daysInMonth + 6) ~/ 7;
          const monthNames = [
            'January',
            'February',
            'March',
            'April',
            'May',
            'June',
            'July',
            'August',
            'September',
            'October',
            'November',
            'December',
          ];
          final canGoBack = monthStart.isAfter(
            DateTime(today.year, today.month),
          );
          final canGoForward = monthStart.isBefore(
            DateTime(lastDate.year, lastDate.month),
          );

          Widget legendItem(Color color, String label) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(label, style: const TextStyle(fontSize: 10)),
              ],
            );
          }

          return AlertDialog(
            alignment: const Alignment(0, 0.12),
            titlePadding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
            contentPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    '${monthNames[displayedMonth.month - 1]} ${displayedMonth.year}',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  onPressed:
                      canGoBack && !controller.isLoadingAvailability.value
                      ? () async {
                          setDialogState(() {
                            displayedMonth = DateTime(
                              displayedMonth.year,
                              displayedMonth.month - 1,
                            );
                          });
                          final request = controller.loadMonthAvailability(
                            displayedMonth,
                          );
                          setDialogState(() {});
                          await request;
                          if (dialogContext.mounted) setDialogState(() {});
                        }
                      : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                IconButton(
                  onPressed:
                      canGoForward && !controller.isLoadingAvailability.value
                      ? () async {
                          setDialogState(() {
                            displayedMonth = DateTime(
                              displayedMonth.year,
                              displayedMonth.month + 1,
                            );
                          });
                          final request = controller.loadMonthAvailability(
                            displayedMonth,
                          );
                          setDialogState(() {});
                          await request;
                          if (dialogContext.mounted) setDialogState(() {});
                        }
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            content: SizedBox(
              width: 340,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (controller.isLoadingAvailability.value)
                    const LinearProgressIndicator(),
                  Row(
                    children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                        .map(
                          (day) => Expanded(
                            child: Center(
                              child: Text(
                                day,
                                style: AppTextStyles.roboto.copyWith(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: weekCount * 42,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: weekCount * 7,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            childAspectRatio: 1.15,
                          ),
                      itemBuilder: (context, index) {
                        final dayNumber = index - firstWeekday + 1;
                        if (dayNumber < 1 || dayNumber > daysInMonth) {
                          return const SizedBox.shrink();
                        }

                        final date = DateTime(
                          displayedMonth.year,
                          displayedMonth.month,
                          dayNumber,
                        );
                        final availability = controller.getAvailabilityForDate(
                          date,
                        );
                        final isInRange =
                            !date.isBefore(today) && !date.isAfter(lastDate);
                        final isAvailable =
                            availability == null ||
                            availability.status == 'available';
                        final isSelected =
                            controller.customSelectedDate.value?.year ==
                                date.year &&
                            controller.customSelectedDate.value?.month ==
                                date.month &&
                            controller.customSelectedDate.value?.day ==
                                date.day;
                        final backgroundColor = !isInRange
                            ? Colors.grey.shade200
                            : availability?.status == 'available'
                            ? Colors.green.shade100
                            : availability?.status == 'fully_booked'
                            ? Colors.grey.shade300
                            : availability?.status == 'closed'
                            ? Colors.red.shade100
                            : Colors.transparent;
                        final foregroundColor =
                            availability?.status == 'available'
                            ? Colors.green.shade800
                            : availability?.status == 'closed'
                            ? Colors.red.shade700
                            : AppColors.textPrimary;

                        return Center(
                          child: InkWell(
                            onTap: isInRange && isAvailable
                                ? () => Navigator.of(dialogContext).pop(date)
                                : null,
                            customBorder: const CircleBorder(),
                            child: Container(
                              width: 36,
                              height: 36,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: backgroundColor,
                                shape: BoxShape.circle,
                                border: isSelected
                                    ? Border.all(
                                        color: AppColors.primary,
                                        width: 2,
                                      )
                                    : null,
                              ),
                              child: Text(
                                '$dayNumber',
                                style: TextStyle(
                                  color: isInRange
                                      ? foregroundColor
                                      : Colors.grey.shade400,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 6,
                    children: [
                      legendItem(Colors.green.shade100, 'Available'),
                      legendItem(Colors.red.shade100, 'Closed'),
                      legendItem(Colors.grey.shade300, 'Fully booked'),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Cancel'),
              ),
            ],
          );
        },
      ),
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
                            )?.then((_) => controller.refreshAvailability());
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
                              )?.then((_) => controller.refreshAvailability());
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
