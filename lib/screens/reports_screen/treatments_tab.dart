import 'dart:convert';
import 'package:atidi_patient/models/reports_model/treatment_response.dart';
import 'package:atidi_patient/utils/assets.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TreatmentsTab extends StatefulWidget {
  const TreatmentsTab({super.key});

  @override
  State<TreatmentsTab> createState() => _TreatmentsTabState();
}

class _TreatmentsTabState extends State<TreatmentsTab> {
  bool _hasInitialized = false;
  final Rxn<String> _selectedHospital = Rxn<String>();
  final Rx<DateTime?> _selectedDate = Rx<DateTime?>(null);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasInitialized) {
        _hasInitialized = true;
        reportsCtrl.getAllTreatments();
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  List<String> _getUniqueHospitals(List<Treatment> treatments) {
    final hospitals = <String>{};
    for (var treatment in treatments) {
      if (treatment.branchData?.clinicName != null &&
          treatment.branchData!.clinicName!.isNotEmpty) {
        hospitals.add(treatment.branchData!.clinicName!);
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
      reportsCtrl.getAllTreatments(date: picked);
    }
  }

  void _clearDate() {
    _selectedDate.value = null;
    reportsCtrl.getAllTreatments();
  }

  List<Treatment> _filterTreatments(List<Treatment> treatments) {
    var filtered = treatments;

    if (_selectedHospital.value != null && _selectedHospital.value != 'All') {
      filtered = filtered
          .where(
            (treatment) =>
                treatment.branchData?.clinicName == _selectedHospital.value,
          )
          .toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLoading = reportsCtrl.isLoadingTreatments.value;
      final treatments = reportsCtrl.treatmentsResponse;

      if (isLoading && treatments.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      final uniqueHospitals = _getUniqueHospitals(treatments);

      return Obx(() {
        _selectedDate.value;
        final filteredTreatments = _filterTreatments(treatments);
        return Column(
          children: [
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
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

            if (filteredTreatments.isEmpty)
              Expanded(
                child: Center(
                  child: Text(
                    'No treatments found.',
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
                child: ListView.separated(
                  padding: const EdgeInsets.all(0),
                  itemCount: filteredTreatments.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final treatment = filteredTreatments[index];
                    return _TreatmentCard(treatment: treatment);
                  },
                ),
              ),
          ],
        );
      });
    });
  }
}

class _TreatmentCard extends StatelessWidget {
  final Treatment treatment;

  const _TreatmentCard({required this.treatment});

  Color _getStatusColor(String? status) {
    if (status == null) return Colors.grey.shade300;
    final statusLower = status.toLowerCase();
    if (statusLower.contains('progress') ||
        statusLower.contains('in progress') ||
        statusLower.contains('ongoing')) {
      return AppColors.bottombarfocused.withOpacity(0.1);
    } else if (statusLower.contains('planning') ||
        statusLower.contains('plan')) {
      return AppColors.primary.withOpacity(0.1);
    } else if (statusLower.contains('completed') ||
        statusLower.contains('complete')) {
      return AppColors.success.withOpacity(0.1);
    }
    return Colors.grey.shade300;
  }

  Color _getStatusTextColor(String? status) {
    if (status == null) return Colors.grey.shade700;
    final statusLower = status.toLowerCase();
    if (statusLower.contains('progress') ||
        statusLower.contains('in progress') ||
        statusLower.contains('ongoing')) {
      return AppColors.bottombarfocused;
    } else if (statusLower.contains('planning') ||
        statusLower.contains('plan')) {
      return AppColors.primary;
    } else if (statusLower.contains('completed') ||
        statusLower.contains('complete')) {
      return AppColors.success;
    }
    return Colors.grey.shade700;
  }

  String _getStatusDisplay(String? status) {
    if (status == null) return 'Unknown';
    final statusLower = status.toLowerCase();
    if (statusLower.contains('progress') ||
        statusLower.contains('in progress') ||
        statusLower.contains('ongoing')) {
      return 'Ongoing';
    } else if (statusLower.contains('planning') ||
        statusLower.contains('plan')) {
      return 'Planning';
    } else if (statusLower.contains('completed') ||
        statusLower.contains('complete')) {
      return 'Completed';
    }
    return status;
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

  String _formatAmount(String? amount) {
    if (amount == null || amount.isEmpty || amount == '-') {
      return '-';
    }

    final cleanAmount = amount.replaceAll(RegExp(r'[^\d.]'), '');
    if (cleanAmount.isEmpty) return '-';
    return '₹ $cleanAmount';
  }

  String _getValueOrDefault(String? value, {String defaultValue = '-'}) {
    if (value == null || value.trim().isEmpty) {
      return defaultValue;
    }
    return value;
  }

  List<String> _getToothNumbers() {
    final toothNumbers = <String>[];
    if (treatment.toothId != null && treatment.toothId!.isNotEmpty) {
      try {
        final trimmed = treatment.toothId!.trim();
        if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
          final parsed = jsonDecode(trimmed) as List;
          toothNumbers.addAll(parsed.map((e) => e.toString()).toList());
        } else {
          final toothIds = trimmed
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList();
          toothNumbers.addAll(toothIds);
        }
      } catch (e) {
        final toothIds = treatment.toothId!
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
        toothNumbers.addAll(toothIds);
      }
    }
    return toothNumbers;
  }

  @override
  Widget build(BuildContext context) {
    final treatmentName = treatment.treatmentName?.isNotEmpty == true
        ? treatment.treatmentName!
        : 'Treatment ${treatment.treatmentId ?? (treatment.id ?? 1)}';
    final treatmentId = _getValueOrDefault(treatment.treatmentId);
    final appointmentId = _getValueOrDefault(treatment.appointmentId);
    final formattedDate = _formatDateForDisplay(treatment.createdAt);
    final formattedAmount = _formatAmount(treatment.amount);
    final doctorName = _getValueOrDefault(treatment.doctorData?.fullName);
    final clinicName = _getValueOrDefault(treatment.branchData?.clinicName);
    final toothNumbers = _getToothNumbers();

    return Container(
      margin: const EdgeInsets.all(5),
      padding: const EdgeInsets.all(15),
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
                    Text(
                      treatmentName.substring(0, 1).toUpperCase() +
                          treatmentName.substring(1),
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),

                    Text(
                      '$treatmentId • $appointmentId',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _getStatusColor(treatment.status),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _getStatusDisplay(treatment.status),
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _getStatusTextColor(treatment.status),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),

          if (toothNumbers.isNotEmpty) ...[
            Row(
              children: [
                Icon(
                  Icons.description_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Diagnosis',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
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
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Tooth',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                ),
                ...toothNumbers.map(
                  (tooth) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      tooth,
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),
          ],

          treatment.chiefComplaints != null &&
                  treatment.chiefComplaints!.isNotEmpty &&
                  treatment.chiefComplaints!.any(
                    (complaint) =>
                        complaint.chiefName != null &&
                        complaint.chiefName!.trim().isNotEmpty,
                  )
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chief complaints',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: treatment.chiefComplaints!
                          .where(
                            (complaint) =>
                                complaint.chiefName != null &&
                                complaint.chiefName!.trim().isNotEmpty,
                          )
                          .map(
                            (complaint) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.error.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                complaint.chiefName!,
                                style: AppTextStyles.roboto.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                )
              : const SizedBox.shrink(),
          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    formattedDate,
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              if (formattedAmount != '-')
                Text(
                  formattedAmount,
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 14),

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
                  doctorName.substring(0, 1).toUpperCase() +
                      doctorName.substring(1),
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          if (doctorName.isNotEmpty && doctorName != '-')
            const SizedBox(height: 12),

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
