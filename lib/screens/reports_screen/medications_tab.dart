import 'package:atidi_patient/models/reports_model/medication_response.dart';
import 'package:atidi_patient/screens/reports_screen/complete_medication_screen.dart';
import 'package:atidi_patient/utils/assets.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/toast_utils.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MedicationsTab extends StatefulWidget {
  const MedicationsTab({super.key});

  @override
  State<MedicationsTab> createState() => _MedicationsTabState();
}

class _MedicationsTabState extends State<MedicationsTab> {
  bool _hasInitialized = false;
  final Rxn<String> _selectedHospital = Rxn<String>();
  final Rx<DateTime?> _selectedDate = Rx<DateTime?>(null);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasInitialized) {
        _hasInitialized = true;
        reportsCtrl.getAllMedications();
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  List<String> _getUniqueHospitals(List<MedicationData> medications) {
    final hospitals = <String>{};
    for (var medication in medications) {
      if (medication.clinicName != null && medication.clinicName!.isNotEmpty) {
        hospitals.add(medication.clinicName!);
      }
    }
    return hospitals.toList()..sort();
  }

  String _formatDateForDisplay(DateTime date) {
    final months = [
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
    return '${date.day.toString().padLeft(2, '0')}-${months[date.month - 1]}-${date.year}';
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime firstDate = DateTime(1900, 1, 1);
    final DateTime lastDate = DateTime(now.year, now.month, now.day);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.value ?? DateTime.now(),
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
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      _selectedDate.value = picked;
      reportsCtrl.getAllMedications(date: picked);
    }
  }

  void _clearDate() {
    _selectedDate.value = null;
    reportsCtrl.getAllMedications();
  }

  List<MedicationData> _filterMedications(List<MedicationData> medications) {
    final selectedHospital = _selectedHospital.value;

    var filtered = medications;
    if (selectedHospital != null && selectedHospital != 'All') {
      filtered = filtered
          .where((medication) => medication.clinicName == selectedHospital)
          .toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLoading = reportsCtrl.isLoadingMedications.value;
      final medications = reportsCtrl.medicationsResponse;

      if (isLoading && medications.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      final uniqueHospitals = _getUniqueHospitals(medications);

      return Obx(() {
        _selectedDate.value;
        final filteredMedications = _filterMedications(medications);
        return Column(
          children: [
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  // Hospitals Filter
                  Expanded(
                    child: Obx(() {
                      final hospitalOptions = ['All', ...uniqueHospitals];
                      final currentValue = _selectedHospital.value ?? 'All';
                      return PopupMenuButton<String>(
                        offset: const Offset(0, 50),
                        color: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF4F4F6),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.grey.shade300,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  currentValue.length > 15
                                      ? '${currentValue.substring(0, 15)}...'
                                      : currentValue,
                                  style: AppTextStyles.roboto.copyWith(
                                    fontSize: 14,
                                    color: Colors.black87,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Icon(
                                Icons.keyboard_arrow_down,
                                color: Colors.grey.shade600,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                        itemBuilder: (BuildContext context) {
                          return hospitalOptions.map((hospital) {
                            return PopupMenuItem<String>(
                              value: hospital,
                              child: Text(
                                hospital,
                                style: AppTextStyles.roboto.copyWith(
                                  fontSize: 13,
                                  color: Colors.black87,
                                ),
                              ),
                            );
                          }).toList();
                        },
                        onSelected: (String value) {
                          if (value == 'All') {
                            _selectedHospital.value = null;
                          } else {
                            _selectedHospital.value = value;
                          }
                        },
                      );
                    }),
                  ),
                  const SizedBox(width: 10),
                  // Date Picker
                  Expanded(
                    child: Obx(
                      () => GestureDetector(
                        onTap: () => _selectDate(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF4F4F6),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.grey.shade300,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                color: Colors.grey.shade400,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _selectedDate.value != null
                                      ? _formatDateForDisplay(
                                          _selectedDate.value!,
                                        )
                                      : 'Select Date',
                                  style: AppTextStyles.roboto.copyWith(
                                    fontSize: 13,
                                    color: _selectedDate.value != null
                                        ? Colors.black87
                                        : Colors.grey.shade400,
                                  ),
                                ),
                              ),
                              if (_selectedDate.value != null)
                                GestureDetector(
                                  onTap: _clearDate,
                                  child: Icon(
                                    Icons.clear,
                                    color: Colors.grey.shade400,
                                    size: 16,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (filteredMedications.isEmpty)
              Expanded(
                child: Center(
                  child: Text(
                    'No prescriptions found.',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Prescriptions',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(0),
                        itemCount: filteredMedications.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final medication = filteredMedications[index];
                          return _PrescriptionCard(medication: medication);
                        },
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      });
    });
  }
}

class _PrescriptionCard extends StatelessWidget {
  final MedicationData medication;

  const _PrescriptionCard({required this.medication});

  String _formatAppointmentId(String? appointmentId) {
    if (appointmentId == null || appointmentId.isEmpty) {
      return '-';
    }
    return appointmentId;
  }

  String _formatDateForDisplay(String? dateString) {
    if (dateString == null || dateString.isEmpty || dateString == '-') {
      return '-';
    }

    try {
      DateTime? date;
      if (dateString.contains('-')) {
        final parts = dateString.split('-');
        if (parts.length >= 3) {
          final year = int.tryParse(parts[0]);
          final month = int.tryParse(parts[1]);
          final day = int.tryParse(parts[2]);
          if (year != null && month != null && day != null) {
            date = DateTime(year, month, day);
          }
        }
      }
      date ??= DateTime.tryParse(dateString);
      if (date != null) {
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
        final day = date.day;
        final month = months[date.month - 1];
        final year = date.year;
        return '$day $month $year';
      }
    } catch (e) {
      return dateString;
    }

    return dateString;
  }

  void _handleDownload(BuildContext context, MedicationData medication) async {
    final success = await reportsCtrl.sendEmailMedications(
      appointmentId: medication.id ?? 0,
      treatmentId: medication.treatmentId,
      createdAt: (medication.created ?? '-'),
      billGeneratedStatus: (medication.billGenerated ?? false) ? 1 : 0,
      action: 'download',
    );

    if (success) {
      successToast(message: 'Prescription downloaded successfully');
    } else {
      warningToast(message: 'Failed to download prescription');
    }
  }

  void _showEmailDialog(BuildContext context, MedicationData medication) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _EmailDialog(medication: medication),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = _formatDateForDisplay(medication.createdAt);
    final appointmentId = _formatAppointmentId(medication.appointmentId);
    final treatmentName = medication.treatmentName ?? 'Prescription';
    final doctorName = medication.doctorName ?? '-';
    final clinicName = medication.clinicName ?? '-';

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Treatment Name
                    Text(
                      treatmentName,
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Appointment ID
                    Row(
                      children: [
                        Text(
                          'Appointment ID : ',
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          appointmentId,
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Date with Calendar Icon
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 16,
                    color: AppColors.textPrimary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    formattedDate,
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Obx(() {
                  final compositeKey =
                      '${medication.id ?? 0}_${medication.created ?? '-'}';
                  final isDownloading =
                      reportsCtrl.downloadingMedications[compositeKey] ?? false;
                  return OutlinedButton.icon(
                    onPressed: isDownloading
                        ? null
                        : () {
                            _handleDownload(context, medication);
                          },
                    icon: isDownloading
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.textPrimary,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.file_download_outlined,
                            size: 16,
                            color: AppColors.textPrimary,
                          ),
                    label: Text(
                      'Download',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.border, width: 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  );
                }),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Obx(() {
                  final compositeKey =
                      '${medication.id ?? 0}_${medication.created ?? '-'}';
                  final isSendingEmail =
                      reportsCtrl.sendingEmailMedications[compositeKey] ??
                      false;
                  return OutlinedButton.icon(
                    onPressed: isSendingEmail
                        ? null
                        : () {
                            _showEmailDialog(context, medication);
                          },
                    icon: isSendingEmail
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.textPrimary,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.email_outlined,
                            size: 16,
                            color: AppColors.textPrimary,
                          ),
                    label: Text(
                      'Email',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.border, width: 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  );
                }),
              ),
            ],
          ),
          // const SizedBox(height: 5),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Get.to(
                  () => CompleteMedicationScreen(medicationData: medication),
                );
              },
              icon: const Icon(
                Icons.visibility_outlined,
                color: Colors.white,
                size: 18,
              ),
              label: Text(
                'View Complete Prescription',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
          const SizedBox(height: 13),
          Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 13),
          if (doctorName.isNotEmpty && doctorName != '-')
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
                  doctorName,
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          if (doctorName.isNotEmpty && doctorName != '-')
            const SizedBox(height: 12),
          // Hospital Name with Hospital Icon
          if (clinicName.isNotEmpty && clinicName != '-')
            Row(
              children: [
                Image.asset(
                  AppImages.medicalHospital,
                  width: 18,
                  height: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    clinicName,
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _EmailDialog extends StatefulWidget {
  final MedicationData medication;

  const _EmailDialog({required this.medication});

  @override
  State<_EmailDialog> createState() => _EmailDialogState();
}

class _EmailDialogState extends State<_EmailDialog> {
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  // String _formatCreatedAt(DateTime? created) {
  //   if (created == null) {
  //     return DateTime.now().toIso8601String().split('T')[0];
  //   }
  //   return '${created.year.toString().padLeft(4, '0')}-${created.month.toString().padLeft(2, '0')}-${created.day.toString().padLeft(2, '0')}';
  // }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Enter Email Address',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                      color: Color(0xFF4B5563),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Text(
              'Enter your email address to receive a copy of your prescription.',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: 'Email address',
                hintStyle: AppTextStyles.roboto.copyWith(
                  fontSize: 14,
                  color: Colors.grey.shade400,
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppColors.primary, width: 2),
                ),
                // contentPadding: const EdgeInsets.symmetric(
                //   horizontal: 16,
                //   vertical: 14,
                // ),
              ),
            ),
            const SizedBox(height: 25),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      'Cancel',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final email = _emailController.text.trim();
                      if (email.isEmpty) {
                        warningToast(message: 'Please enter email address');
                        return;
                      }
                      if (!RegExp(
                        r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                      ).hasMatch(email)) {
                        warningToast(message: 'Please enter a valid email');
                        return;
                      }
                      Get.back();
                      await Future.delayed(const Duration(milliseconds: 100));
                      final success = await reportsCtrl.sendEmailMedications(
                        appointmentId: widget.medication.id ?? 0,
                        treatmentId: widget.medication.treatmentId,
                        createdAt: (widget.medication.created ?? '-'),
                        billGeneratedStatus:
                            (widget.medication.billGenerated ?? false) ? 1 : 0,
                        action: 'email',
                        email: email,
                      );

                      if (success) {
                        successToast(
                          message: 'Prescription sent to email successfully',
                        );
                      } else {
                        warningToast(
                          message: 'Failed to send prescription to email',
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                    ),
                    child: Text(
                      'Send',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
