import 'package:atidi_patient/models/reports_model/report_response.dart';
import 'package:atidi_patient/utils/assets.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ExaminationsTab extends StatefulWidget {
  const ExaminationsTab({super.key});

  @override
  State<ExaminationsTab> createState() => _ExaminationsTabState();
}

class _ExaminationsTabState extends State<ExaminationsTab> {
  bool _hasInitialized = false;
  final Rxn<String> _selectedHospital = Rxn<String>();
  final Rx<DateTime?> _selectedDate = Rx<DateTime?>(null);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasInitialized) {
        _hasInitialized = true;
        reportsCtrl.getAllExaminations();
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  List<String> _getUniqueHospitals(List<UserExamination> examinations) {
    final hospitals = <String>{};
    for (var exam in examinations) {
      if (exam.branchData?.clinicName != null &&
          exam.branchData!.clinicName!.isNotEmpty) {
        hospitals.add(exam.branchData!.clinicName!);
      }
    }
    return hospitals.toList()..sort();
  }

  List<UserExamination> _filterExaminations(
    List<UserExamination> examinations,
  ) {
    var filtered = examinations;

    if (_selectedHospital.value != null && _selectedHospital.value != 'All') {
      filtered = filtered
          .where(
            (exam) => exam.branchData?.clinicName == _selectedHospital.value,
          )
          .toList();
    }

    return filtered;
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
      reportsCtrl.getAllExaminations(date: picked);
    }
  }

  void _clearDate() {
    _selectedDate.value = null;
    reportsCtrl.getAllExaminations();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLoading = reportsCtrl.isLoadingReports.value;
      final examinations = reportsCtrl.examinationsResponse;

      if (isLoading && examinations.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      final uniqueHospitals = _getUniqueHospitals(examinations);

      return Obx(() {
        _selectedDate.value;
        final filteredExaminations = _filterExaminations(examinations);
        return Column(
          children: [
            // Filter Section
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
            // Examinations List
            if (filteredExaminations.isEmpty)
              Expanded(
                child: Center(
                  child: Text(
                    'No examinations found.',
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
                  itemCount: filteredExaminations.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final examination = filteredExaminations[index];
                    return _ExaminationCard(examination: examination);
                  },
                ),
              ),
          ],
        );
      });
    });
  }
}

class _ExaminationCard extends StatelessWidget {
  final UserExamination examination;

  const _ExaminationCard({required this.examination});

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
        return '$day-$month-$year';
      }
    } catch (e) {
      return dateString;
    }

    return dateString;
  }

  @override
  Widget build(BuildContext context) {
    final examinationId = _getValueOrDefault(examination.examinationId);
    final appointmentId = _getValueOrDefault(examination.aptId);
    final formattedDate = _formatDateForDisplay(examination.createdAt);
    final doctorName = _getValueOrDefault(examination.doctorData?.fullName);
    final clinicName = _getValueOrDefault(examination.branchData?.clinicName);
    final clinicLocation = examination.branchData?.clinicCity ?? '';
    final diagnosisInfo = _buildDiagnosisInfo();

    return Container(
      margin: const EdgeInsets.only(left: 5, right: 5, bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Examination Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.assignment_outlined,
                    size: 20,
                    color: AppColors.textPrimary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Examination',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              Text(
                examinationId,
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Appointment ID with Status Badge
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Text(
                      'ID : ',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      appointmentId,
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.calendar_today_outlined,
                size: 18,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                formattedDate,
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          // Chief Complaints
          if (examination.complaintData != null &&
              examination.complaintData!.isNotEmpty &&
              examination.complaintData!.any(
                (complaint) =>
                    complaint.chiefName != null &&
                    complaint.chiefName!.trim().isNotEmpty,
              )) ...[
            const SizedBox(height: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Complaints',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: examination.complaintData!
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
                            color: AppColors.error.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            complaint.chiefName!,
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ],
          if (diagnosisInfo.isNotEmpty) ...[
            const SizedBox(height: 15),
            // Diagnosis Section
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
                  'Diagnosis',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...diagnosisInfo,
          ],
          const SizedBox(height: 10),
          Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 12),
          // Hospital Information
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
                    clinicLocation.isNotEmpty
                        ? '$clinicName • $clinicLocation'
                        : clinicName,
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          if (clinicName.isNotEmpty && clinicName != '-')
            const SizedBox(height: 12),
          // Doctor Information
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
                Expanded(
                  child: Text(
                    doctorName,
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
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

  String _getValueOrDefault(String? value, {String defaultValue = '-'}) {
    if (value == null || value.trim().isEmpty) {
      return defaultValue;
    }
    return value;
  }

  List<Widget> _buildDiagnosisInfo() {
    final widgets = <Widget>[];

    if (examination.diagnosisData != null &&
        examination.diagnosisData!.isNotEmpty) {
      if (examination.selectionType == 'multi') {
        final allToothIds = <int>[];
        for (var diagnosisDatum in examination.diagnosisData!) {
          if (diagnosisDatum.toothId != null &&
              diagnosisDatum.toothId!.isNotEmpty) {
            allToothIds.addAll(diagnosisDatum.toothId!);
          }
        }
        final uniqueToothIds = allToothIds.toSet().toList()..sort();
        final firstDiagnosisDatum = examination.diagnosisData!.first;
        final diagnosisNames = <String>[];
        if (firstDiagnosisDatum.diagnosisData != null &&
            firstDiagnosisDatum.diagnosisData!.isNotEmpty) {
          for (var diagnosis in firstDiagnosisDatum.diagnosisData!) {
            if (diagnosis.diagnosisName != null &&
                diagnosis.diagnosisName!.trim().isNotEmpty) {
              diagnosisNames.add(diagnosis.diagnosisName!);
            }
          }
        }
        if (uniqueToothIds.isNotEmpty) {
          final toothIdsString = uniqueToothIds.join(',');
          widgets.add(
            Text(
              'Tooth $toothIdsString',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          );
          widgets.add(const SizedBox(height: 5));
        }

        for (var diagnosisName in diagnosisNames) {
          widgets.add(
            Row(
              children: [
                const Icon(
                  Icons.remove_circle_outline,
                  size: 14,
                  color: Colors.orange,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    diagnosisName,
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          );
          widgets.add(const SizedBox(height: 5));
        }
      } else {
        final Map<int, List<DiagnosisDatumDiagnosisDatum>> toothDiagnosisMap =
            {};

        for (var diagnosisDatum in examination.diagnosisData!) {
          if (diagnosisDatum.toothId != null &&
              diagnosisDatum.toothId!.isNotEmpty &&
              diagnosisDatum.diagnosisData != null &&
              diagnosisDatum.diagnosisData!.isNotEmpty) {
            for (var toothId in diagnosisDatum.toothId!) {
              if (!toothDiagnosisMap.containsKey(toothId)) {
                toothDiagnosisMap[toothId] = [];
              }
              toothDiagnosisMap[toothId]!.addAll(
                diagnosisDatum.diagnosisData!.where(
                  (diagnosis) =>
                      diagnosis.diagnosisName != null &&
                      diagnosis.diagnosisName!.trim().isNotEmpty,
                ),
              );
            }
          }
        }
        final sortedToothIds = toothDiagnosisMap.keys.toList()..sort();
        for (var toothId in sortedToothIds) {
          final diagnoses = toothDiagnosisMap[toothId]!;
          widgets.add(
            Text(
              'Tooth $toothId',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          );
          widgets.add(const SizedBox(height: 5));
          for (var diagnosis in diagnoses) {
            widgets.add(
              Row(
                children: [
                  const Icon(
                    Icons.remove_circle_outline,
                    size: 14,
                    color: Colors.orange,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      diagnosis.diagnosisName!,
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            );
            widgets.add(const SizedBox(height: 5));
          }
          if (toothId != sortedToothIds.last) {
            widgets.add(const SizedBox(height: 5));
          }
        }
      }
    }

    return widgets;
  }
}
