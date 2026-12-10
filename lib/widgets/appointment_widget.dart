import 'package:atidi_patient/utils/assets.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';

class SkeletonAppointmentCard extends StatelessWidget {
  const SkeletonAppointmentCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Appointment ID Chip Skeleton
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'ID APT123456789',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 12,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              // Status Chip Skeleton
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF50),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Confirmed',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 12,
                    color: AppColors.surface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Doctor Name Skeleton
          Text(
            'Dr. John Doe',
            style: AppTextStyles.roboto.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.calendar_month_outlined,
                size: 18,
                color: Colors.black87,
              ),
              const SizedBox(width: 8),
              Text(
                '12 Jan 2026',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 24),
              Icon(Icons.access_alarm, size: 18, color: Colors.black87),
              const SizedBox(width: 8),
              Text(
                '10:00 AM - 10:20 AM',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.local_hospital_outlined,
                size: 18,
                color: Colors.black87,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Hospital Clinic Name Here',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Address with Location Icon Skeleton
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.location_on_outlined, size: 18, color: Colors.black87),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '123 Main Street, City, State, Zip Code',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    color: Colors.black87,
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

class AppointmentCard extends StatelessWidget {
  final String status;
  final Color statusColor;
  final Color statusTextColor;
  final String hospitalName;
  final String appointmentId;
  final String doctor;
  final String address;
  final String date;
  final String time;
  final bool showActions;
  final VoidCallback? onEdit;
  final VoidCallback? onReschedule;
  final VoidCallback? onCancel;
  final VoidCallback? onTap;

  const AppointmentCard({
    required this.status,
    required this.statusColor,
    required this.statusTextColor,
    required this.hospitalName,
    required this.appointmentId,
    required this.doctor,
    required this.address,
    required this.date,
    required this.time,
    this.showActions = false,
    this.onEdit,
    this.onReschedule,
    this.onCancel,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    String formattedDate = _formatDateForDisplay(date);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'ID: $appointmentId',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 12,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                // Status Chip with Edit Icon
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        status,
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 12,
                          color: statusTextColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (showActions) ...[
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: onEdit,
                        child: const Icon(
                          Icons.mode_edit_outline_outlined,
                          color: AppColors.textSecondary,
                          size: 18,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Doctor Name
            Text(
              doctor,
              style: AppTextStyles.roboto.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            // Date and Time Row
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  formattedDate,
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 30),
                Icon(
                  Icons.access_time_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 5),
                Text(
                  time,
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            // Action Buttons - Only show for Upcoming appointments
            if (showActions) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: onReschedule,
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Center(
                          child: Text(
                            'Reschedule',
                            style: AppTextStyles.roboto.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: onCancel,
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            'Cancel',
                            style: AppTextStyles.roboto.copyWith(
                              color: AppColors.surface,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 15),
            Divider(color: AppColors.border, height: 1),
            const SizedBox(height: 14),
            // Hospital Name with Icon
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
                    hospitalName,
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Address with Location Icon
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    address,
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateForDisplay(String dateString) {
    if (dateString.isEmpty || dateString == '-') return dateString;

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
}

class DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const DetailRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: AppTextStyles.roboto.copyWith(
          fontSize: 14,
          color: Colors.black87,
        ),
        children: [
          TextSpan(text: '$label '),
          TextSpan(
            text: value,
            style: AppTextStyles.roboto.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

int? normalizeStatus(dynamic status) {
  if (status == null) return null;
  if (status is int) return status;
  if (status is String) return int.tryParse(status);
  return int.tryParse(status.toString());
}

String statusLabel(int? status) {
  switch (status) {
    case 0:
    case 8:
      return 'Scheduled';
    case 1:
      return 'Checked In';
    case 2:
    case 4:
      return 'Engaged';
    case 3:
    case 7:
      return 'No Show';
    case 5:
      return 'Cancelled';
    case 6:
      return 'Completed';
    default:
      return 'Unknown';
  }
}

Color tabStatusColor(int? status) {
  switch (status) {
    case 0:
    case 8:
      return const Color(0xFF64B5F6);
    case 1:
      return const Color(0xFFFFB74D);
    case 2:
    case 4:
      return const Color(0xFF9575CD);
    case 3:
    case 7:
      return const Color(0xFFE57373);
    case 5:
      return const Color(0xFF90A4AE);
    case 6:
      return const Color(0xFF66BB6A);
    default:
      return const Color(0xFFBDBDBD);
  }
}

Color tabStatusTextColor(int? status) {
  switch (status) {
    case 0:
    case 8:
    case 1:
    case 2:
    case 4:
    case 3:
    case 7:
    case 6:
      return AppColors.surface;
    case 5:
      return AppColors.surface;
    default:
      return Colors.black87;
  }
}

String getStatusForTab(int tabIndex) {
  switch (tabIndex) {
    case 0: // Upcoming
      return "0";
    case 1: // Completed
      return "1";
    case 2: // No Show
      return "3";
    case 3: // Cancelled
      return "5";
    case 4: // All
      return "";
    default:
      return "";
  }
}

class AppointmentDetailsPopup extends StatelessWidget {
  final String appointmentId;
  final String status;
  final Color statusColor;
  final Color statusTextColor;
  final String doctorName;
  final String hospitalName;
  final String address;
  final String date;
  final String time;
  final String? patientName;
  final String? patientPhone;
  final String? patientEmail;
  final String? appointmentType;
  final String? patientType;
  final List<String>? chiefComplaints;
  final List<String>? medicalHistory;
  final String? otherChiefComplaints;
  final String? otherMedicalHistory;

  const AppointmentDetailsPopup({
    super.key,
    required this.appointmentId,
    required this.status,
    required this.statusColor,
    required this.statusTextColor,
    required this.doctorName,
    required this.hospitalName,
    required this.address,
    required this.date,
    required this.time,
    this.patientName,
    this.patientPhone,
    this.patientEmail,
    this.appointmentType,
    this.patientType,
    this.chiefComplaints,
    this.medicalHistory,
    this.otherChiefComplaints,
    this.otherMedicalHistory,
  });

  static Future<void> show({
    required BuildContext context,
    required String appointmentId,
    required String status,
    required Color statusColor,
    required Color statusTextColor,
    required String doctorName,
    required String hospitalName,
    required String address,
    required String date,
    required String time,
    String? patientName,
    String? patientPhone,
    String? patientEmail,
    String? appointmentType,
    String? patientType,
    List<String>? chiefComplaints,
    List<String>? medicalHistory,
    String? otherChiefComplaints,
    String? otherMedicalHistory,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AppointmentDetailsPopup(
        appointmentId: appointmentId,
        status: status,
        statusColor: statusColor,
        statusTextColor: statusTextColor,
        doctorName: doctorName,
        hospitalName: hospitalName,
        address: address,
        date: date,
        time: time,
        patientName: patientName,
        patientPhone: patientPhone,
        patientEmail: patientEmail,
        appointmentType: appointmentType,
        patientType: patientType,
        chiefComplaints: chiefComplaints,
        medicalHistory: medicalHistory,
        otherChiefComplaints: otherChiefComplaints,
        otherMedicalHistory: otherMedicalHistory,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.80,
        ),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with Appointment ID
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withOpacity(0.85),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      // const SizedBox(width: 10),
                      // Container(
                      //   padding: const EdgeInsets.symmetric(
                      //     horizontal: 12,
                      //     vertical: 6,
                      //   ),
                      //   decoration: BoxDecoration(
                      //     color: statusColor,
                      //     borderRadius: BorderRadius.circular(20),
                      //   ),
                      //   child: Text(
                      //     status,
                      //     style: AppTextStyles.roboto.copyWith(
                      //       fontSize: 12,
                      //       color: statusTextColor,
                      //       fontWeight: FontWeight.w600,
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Appointment Details',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Personal Details Section
                    _buildSectionHeader(
                      'Personal Details',
                      Icons.person_outline,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Name
                          Row(
                            children: [
                              Expanded(
                                child: _buildLabelValue(
                                  'Name',
                                  patientName ?? '-',
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'ID: $appointmentId',
                                      style: AppTextStyles.roboto.copyWith(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Patient Type & Appointment Type Row
                          Row(
                            children: [
                              // Expanded(
                              //   child: _buildLabelValue(
                              //     'Patient Type',
                              //     patientType ?? '-',
                              //   ),
                              // ),
                              // const SizedBox(width: 10),
                              Expanded(
                                child: _buildLabelValue(
                                  'Appointment Type',
                                  appointmentType ?? '-',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Phone & Email Row
                          Row(
                            children: [
                              Expanded(
                                child: _buildLabelValue(
                                  'Phone Number',
                                  patientPhone ?? '-',
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildLabelValue(
                                  'Email',
                                  patientEmail ?? '-',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Doctor
                          _buildLabelValue('Doctor', doctorName),
                          const SizedBox(height: 10),

                          // Date & Time Row
                          Row(
                            children: [
                              Expanded(
                                child: _buildLabelValueWithIcon(
                                  'Appointment Date',
                                  date,
                                  Icons.calendar_today_outlined,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildLabelValueWithIcon(
                                  'Time Slot',
                                  time,
                                  Icons.access_time_outlined,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Hospital Details Section
                    const SizedBox(height: 16),
                    _buildSectionHeader(
                      'Hospital Details',
                      Image.asset(
                        AppImages.medicalHospital,
                        width: 20,
                        height: 20,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabelValue('Hospital', hospitalName),
                          const SizedBox(height: 10),
                          _buildLabelValue('Address', address),
                        ],
                      ),
                    ),

                    // Chief Complaints Section
                    const SizedBox(height: 16),
                    _buildSectionHeader(
                      'Chief Complaints',
                      Icons.medical_information_outlined,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (chiefComplaints != null &&
                              chiefComplaints!.isNotEmpty)
                            Wrap(
                              spacing: 8,
                              runSpacing: 10,
                              children: chiefComplaints!.map((complaint) {
                                return _buildCheckboxItem(
                                  complaint,
                                  AppColors.primary,
                                );
                              }).toList(),
                            )
                          else if (otherChiefComplaints == null ||
                              otherChiefComplaints!.isEmpty)
                            _buildEmptyState('No chief complaints recorded'),
                          // Other Chief Complaints
                          if (otherChiefComplaints != null &&
                              otherChiefComplaints!.trim().isNotEmpty) ...[
                            if (chiefComplaints != null &&
                                chiefComplaints!.isNotEmpty)
                              const SizedBox(height: 14),
                            Text(
                              'Other Chief Complaints',
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              otherChiefComplaints!,
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Medical History Section
                    const SizedBox(height: 16),
                    _buildSectionHeader(
                      'Medical History',
                      Icons.history_outlined,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (medicalHistory != null &&
                              medicalHistory!.isNotEmpty)
                            Wrap(
                              spacing: 8,
                              runSpacing: 10,
                              children: medicalHistory!.map((history) {
                                return _buildCheckboxItem(
                                  history,
                                  AppColors.primary,
                                );
                              }).toList(),
                            )
                          else if (otherMedicalHistory == null ||
                              otherMedicalHistory!.isEmpty)
                            _buildEmptyState('No medical history recorded'),
                          // Other Medical History
                          if (otherMedicalHistory != null &&
                              otherMedicalHistory!.trim().isNotEmpty) ...[
                            if (medicalHistory != null &&
                                medicalHistory!.isNotEmpty)
                              const SizedBox(height: 14),
                            Text(
                              'Other Medical History',
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              otherMedicalHistory!,
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
            // Footer
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary,
                          AppColors.primary.withOpacity(0.85),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Close',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, dynamic icon) {
    return Row(
      children: [
        if (icon is IconData)
          Icon(icon, size: 18, color: AppColors.primary)
        else if (icon is Widget)
          icon,
        const SizedBox(width: 8),
        Text(
          title,
          style: AppTextStyles.roboto.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildCheckboxItem(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: AppTextStyles.roboto.copyWith(
          fontSize: 13,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.info_outline, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text(
          message,
          style: AppTextStyles.roboto.copyWith(
            fontSize: 13,
            color: AppColors.textSecondary,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _buildLabelValueWithIcon(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.roboto.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(icon, size: 14, color: AppColors.primary),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                value,
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLabelValue(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.roboto.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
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
