import 'package:atidi_patient/models/reports_model/medication_response.dart';
import 'package:atidi_patient/utils/assets.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CompleteMedicationScreen extends StatelessWidget {
  final MedicationData medicationData;

  const CompleteMedicationScreen({super.key, required this.medicationData});

  String _formatAppointmentId(String? appointmentId) {
    if (appointmentId == null || appointmentId.isEmpty) {
      return '-';
    }
    return appointmentId;
  }

  String _formatFrequency(String? frequency) {
    if (frequency == null || frequency.isEmpty) {
      return '-';
    }
    return frequency;
  }

  String _formatDosage(String? dosage) {
    if (dosage == null || dosage.isEmpty) {
      return '-';
    }
    return dosage;
  }

  String _formatDuration(int? days) {
    if (days == null || days == 0) {
      return '-';
    }
    return '$days ${days == 1 ? 'day' : 'days'}';
  }

  String _formatIntakeTimings(List<String>? timings) {
    if (timings != null && timings.isNotEmpty) {
      return timings.join(', ');
    }
    return '-';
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

  String _formatPrice(String? price) {
    if (price == null || price.isEmpty || price == '0') {
      return '₹ 0';
    }
    final cleanPrice = price.replaceAll(RegExp(r'[^\d.]'), '');
    if (cleanPrice.isEmpty) return '₹ 0';
    return '₹ ${double.parse(cleanPrice).toStringAsFixed(1)}';
  }

  @override
  Widget build(BuildContext context) {
    final appointmentId = _formatAppointmentId(medicationData.appointmentId);
    final dateString =
        medicationData.appointmentDate ?? medicationData.createdAt ?? '-';
    final formattedDate = _formatDateForDisplay(dateString);
    final doctorName = medicationData.doctorName ?? '-';
    final clinicName = medicationData.clinicName ?? '-';
    final branchName = medicationData.branchName ?? '';
    final treatmentName = medicationData.treatmentName ?? '-';

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Medication',
          style: AppTextStyles.roboto.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              'Prescription',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            RepaintBoundary(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Doctor Info Container
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Color.fromARGB(255, 240, 243, 251),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Doctor Name
                          Text(
                            doctorName,
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            branchName.isNotEmpty
                                ? '$clinicName · $branchName'
                                : clinicName,
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          // Appointment ID and Date Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            spacing: 10,
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 5,
                                    horizontal: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Appointment ID',
                                        style: AppTextStyles.roboto.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        appointmentId,
                                        style: AppTextStyles.roboto.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                    ],
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 5,
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Date',
                                        style: AppTextStyles.roboto.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.calendar_today_outlined,
                                            size: 16,
                                            color: AppColors.textPrimary,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            formattedDate,
                                            style: AppTextStyles.roboto
                                                .copyWith(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.textPrimary,
                                                ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 5),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Divider(color: AppColors.border, thickness: 1),
                    const SizedBox(height: 10),
                    // Treatment Card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Color.fromARGB(255, 240, 243, 251),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.description_outlined,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            treatmentName,
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Prescribed Medicines Section
                    if (medicationData.medications != null &&
                        medicationData.medications!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Divider(color: AppColors.border, thickness: 1),
                      const SizedBox(height: 10),
                      Text(
                        'Prescribed Medicines',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ...medicationData.medications!.map((medication) {
                        return RepaintBoundary(
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.border,
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Medicine Name with Pill Icon
                                Row(
                                  children: [
                                    Image.asset(
                                      AppImages.pill,
                                      width: 18,
                                      height: 18,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        medication.medicationName ?? '-',
                                        style: AppTextStyles.roboto.copyWith(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.visible,
                                      ),
                                    ),
                                    Text(
                                      _formatPrice(medication.price),
                                      style: AppTextStyles.roboto.copyWith(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 13),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _MedicineDetailItem(
                                        label: 'Dosage :',
                                        value: _formatDosage(
                                          medication.dosageQuantity,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: _MedicineDetailItem(
                                        label: 'Duration :',
                                        value: _formatDuration(medication.days),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _MedicineDetailItem(
                                        label: 'Total :',
                                        value: medication.days.toString(),
                                      ),
                                    ),
                                    Expanded(
                                      child: _MedicineDetailItem(
                                        label: 'Frequency :',
                                        value: _formatFrequency(
                                          medication.frequency,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Intake :',
                                  style: AppTextStyles.roboto.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  _formatIntakeTimings(
                                    medication.dosageIntakeTiming,
                                  ),
                                  style: AppTextStyles.roboto.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MedicineDetailItem extends StatelessWidget {
  final String label;
  final String value;

  const _MedicineDetailItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.roboto.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: 4),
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
}
