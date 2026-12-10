import 'package:atidi_patient/models/home_model/near_by_clinics_response.dart';
import 'package:atidi_patient/screens/hospitals_screen/hospital_details_screen.dart';
import 'package:atidi_patient/utils/assets.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final Color textColor;
  final IconData icon;
  final List<Color>? gradientColors;
  final bool isAmount;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle = '',
    required this.color,
    required this.textColor,
    required this.icon,
    this.gradientColors,
    this.isAmount = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = gradientColors ?? [color, color];

    return Expanded(
      child: Container(
        height: 100,
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: colors[0].withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                ),
                Icon(icon, size: 16, color: Colors.white),
              ],
            ),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value,
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.0,
                    ),
                  ),
                  // if (subtitle.isNotEmpty) ...[
                  //   const SizedBox(height: 2),
                  //   Text(
                  //     subtitle,
                  //     style: AppTextStyles.roboto.copyWith(
                  //       fontSize: 10,
                  //       fontWeight: FontWeight.w500,
                  //       color: Colors.white.withOpacity(0.9),
                  //     ),
                  //     maxLines: 1,
                  //     overflow: TextOverflow.ellipsis,
                  //   ),
                  // ],
                ],
              ),
            ),
            const SizedBox(height: 0),
          ],
        ),
      ),
    );
  }
}

class Section extends StatelessWidget {
  final String title;
  final String actionText;
  final IconData? actionIcon;
  final Widget child;
  final VoidCallback? onActionTap;
  const Section({
    super.key,
    required this.title,
    required this.actionText,
    this.actionIcon,
    required this.child,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.2),
      ),
      padding: const EdgeInsets.only(left: 10, right: 10, top: 15, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => onActionTap?.call(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                actionIcon != null
                    ? Icon(actionIcon, size: 20, color: AppColors.primary)
                    : SizedBox.shrink(),
                SizedBox(width: 8),
                Text(
                  title,
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Spacer(),
                Text(
                  actionText,
                  style: AppTextStyles.roboto.copyWith(
                    color: Color(0xFF3C3CCF),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          child,
        ],
      ),
    );
  }
}

class HospitalTileSkeleton extends StatelessWidget {
  const HospitalTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                height: 16,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 150,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 5),
              Container(
                width: 70,
                height: 25,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class HospitalTile extends StatelessWidget {
  final Clinic clinic;

  const HospitalTile({super.key, required this.clinic});

  String _formatHospitalName(String hospitalName) {
    if (hospitalName.isEmpty) return hospitalName;

    final commaIndex = hospitalName.indexOf(',');
    if (commaIndex != -1) {
      return hospitalName.substring(0, commaIndex).trim();
    }

    return hospitalName;
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        int? branchIdInt;
        if (clinic.branchId != null && clinic.branchId!.isNotEmpty) {
          branchIdInt = int.tryParse(clinic.branchId!);
        }
        final finalBranchId = branchIdInt ?? clinic.id;
        homeCtrl.viewClinicsResponse.value = null;
        Get.to(
          () => HospitalDetailsScreen(clinic: clinic, branchId: finalBranchId),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(8),
              ),
              child: clinic.clinicLogo != null && clinic.clinicLogo!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        splashCtrl.s3BucketLink.value + clinic.clinicLogo!,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey.shade300,
                            child: const Icon(
                              Icons.local_hospital_outlined,
                              size: 40,
                              color: Colors.grey,
                            ),
                          );
                        },
                      ),
                    )
                  : Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          (clinic.clinicName?.isNotEmpty ?? false)
                              ? clinic.clinicName![0].toUpperCase()
                              : '',
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: AppColors.surface,
                          ),
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatHospitalName(clinic.clinicName ?? ''),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatAddress(clinic.clinicLocation ?? ''),
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  // GestureDetector(
                  //   onTap: () async {
                  //     int? branchIdInt;
                  //     if (clinic.branchId != null &&
                  //         clinic.branchId!.isNotEmpty) {
                  //       branchIdInt = int.tryParse(clinic.branchId!);
                  //     }
                  //     final finalBranchId = branchIdInt ?? clinic.id;
                  //     homeCtrl.viewClinicsResponse.value = null;
                  //     Get.to(
                  //       () => HospitalDetailsScreen(
                  //         clinic: clinic,
                  //         branchId: finalBranchId,
                  //       ),
                  //     );
                  //   },
                  //   child: Container(
                  //     width: 70,
                  //     height: 25,
                  //     padding: const EdgeInsets.symmetric(
                  //       horizontal: 5,
                  //       vertical: 3,
                  //     ),
                  //     decoration: BoxDecoration(
                  //       borderRadius: BorderRadius.circular(5),
                  //       border: Border.all(color: AppColors.primary),
                  //     ),
                  //     child: Row(
                  //       mainAxisAlignment: MainAxisAlignment.center,
                  //       children: [
                  //         Icon(
                  //           Icons.remove_red_eye_outlined,
                  //           size: 16,
                  //           color: AppColors.primary,
                  //         ),
                  //         const SizedBox(width: 5),
                  //         Text(
                  //           'View',
                  //           style: AppTextStyles.roboto.copyWith(
                  //             fontSize: 12,
                  //             fontWeight: FontWeight.w600,
                  //             color: AppColors.primary,
                  //           ),
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, size: 24, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  String _formatAddress(String address) {
    if (address.isEmpty || address == '-') return address;
    try {
      final parts = address.split(',').map((e) => e.trim()).toList();

      if (parts.length <= 4) {
        return address;
      }
      final lastParts = parts.sublist(parts.length - 4);
      return lastParts.join(', ');
    } catch (e) {
      return address;
    }
  }
}

class AppointmentRow extends StatelessWidget {
  final IconData? icon;
  final String? imageAsset;
  final String text;
  const AppointmentRow({
    super.key,
    this.icon,
    this.imageAsset,
    required this.text,
  }) : assert(
         icon != null || imageAsset != null,
         'Either icon or imageAsset must be provided',
       );

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (imageAsset != null)
          Image.asset(
            imageAsset!,
            width: 24,
            height: 24,
            color: AppColors.textSecondary,
          )
        else if (icon != null)
          Icon(icon, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.roboto.copyWith(color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}

class RecentAppointmentTile extends StatelessWidget {
  final String day;
  final String month;
  final String year;
  final String hospitalName;
  final String location;
  final String time;
  final String status;
  final String designation;

  const RecentAppointmentTile({
    super.key,
    required this.day,
    required this.month,
    required this.year,
    required this.hospitalName,
    required this.location,
    required this.time,
    required this.status,
    required this.designation,
  });

  String _formatDate() {
    const monthAbbr = {
      'January': 'Jan',
      'February': 'Feb',
      'March': 'Mar',
      'April': 'Apr',
      'May': 'May',
      'June': 'Jun',
      'July': 'Jul',
      'August': 'Aug',
      'September': 'Sep',
      'October': 'Oct',
      'November': 'Nov',
      'December': 'Dec',
    };
    final monthAbbrText = monthAbbr[month] ?? month.substring(0, 3);
    return '$day $monthAbbrText $year';
  }

  Color _getStatusColor() {
    final lowerStatus = status.toLowerCase();
    if (lowerStatus == 'completed') {
      return AppColors.success;
    } else if (lowerStatus == 'upcoming' || lowerStatus.contains('upcoming')) {
      return AppColors.primary;
    }
    return AppColors.textSecondary;
  }

  Color _getStatusBgColor() {
    final lowerStatus = status.toLowerCase();
    if (lowerStatus == 'completed') {
      return AppColors.success.withOpacity(0.1);
    } else if (lowerStatus == 'upcoming' || lowerStatus.contains('upcoming')) {
      return AppColors.primary.withOpacity(0.1);
    }
    return AppColors.textSecondary.withOpacity(0.1);
  }

  bool _isDoctor() {
    return designation.isNotEmpty;
  }

  String _formatLocation(String location) {
    if (location.isEmpty) return location;
    final parts = location
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.length <= 4) {
      return parts.join(', ');
    }
    return parts.sublist(parts.length - 4).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _formatDate(),
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Icon(
                      Icons.circle,
                      size: 4,
                      color: const Color.fromRGBO(0, 0, 0, 0.541),
                    ),
                    // const SizedBox(width: 4),
                    // Icon(
                    //   Icons.access_time_outlined,
                    //   size: 16,
                    //   color: AppColors.textSecondary,
                    // ),
                    const SizedBox(width: 5),
                    Text(
                      time,
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _getStatusBgColor(),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _getStatusColor(), width: 0.5),
                ),
                child: Text(
                  status,
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _getStatusColor(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Image.asset(
                _isDoctor() ? AppImages.stethoscope : AppImages.medicalHospital,
                width: 18,
                height: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${hospitalName.substring(0, 1).toUpperCase()}${hospitalName.substring(1)}',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Location with icon
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _formatLocation(location),
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
        ],
      ),
    );
  }
}

class UpcomingAppointmentTile extends StatelessWidget {
  final String day;
  final String month;
  final String year;
  final String hospitalName;
  final String location;
  final String time;
  final String? doctorName;
  final String? designation;
  final String? appointmentId;
  final String? status;
  final VoidCallback? onReschedule;
  final VoidCallback? onCancel;
  final VoidCallback? onEdit;

  const UpcomingAppointmentTile({
    super.key,
    required this.day,
    required this.month,
    required this.year,
    required this.hospitalName,
    required this.location,
    required this.time,
    this.doctorName,
    this.designation,
    this.appointmentId,
    this.status,
    this.onReschedule,
    this.onCancel,
    this.onEdit,
  });

  String _formatDate() {
    const monthAbbr = {
      'January': 'Jan',
      'February': 'Feb',
      'March': 'Mar',
      'April': 'Apr',
      'May': 'May',
      'June': 'Jun',
      'July': 'Jul',
      'August': 'Aug',
      'September': 'Sep',
      'October': 'Oct',
      'November': 'Nov',
      'December': 'Dec',
      'Jan': 'Jan',
      'Feb': 'Feb',
      'Mar': 'Mar',
      'Apr': 'Apr',
      'Jun': 'Jun',
      'Jul': 'Jul',
      'Sep': 'Sep',
      'Oct': 'Oct',
      'Nov': 'Nov',
      'Dec': 'Dec',
    };
    final monthAbbrText = monthAbbr[month] ?? month.substring(0, 3);
    return '$day $monthAbbrText $year';
  }

  Color _getStatusColor() {
    final lowerStatus = (status ?? 'upcoming').toLowerCase();
    if (lowerStatus == 'confirmed' || lowerStatus == 'completed') {
      return AppColors.success;
    } else if (lowerStatus == 'pending') {
      return AppColors.warning;
    }
    return AppColors.primary;
  }

  Color _getStatusBgColor() {
    final lowerStatus = (status ?? 'upcoming').toLowerCase();
    if (lowerStatus == 'confirmed' || lowerStatus == 'completed') {
      return AppColors.success.withOpacity(0.1);
    } else if (lowerStatus == 'pending') {
      return AppColors.warning.withOpacity(0.1);
    }
    return AppColors.primary.withOpacity(0.1);
  }

  String _getStatusText() {
    final lowerStatus = (status ?? 'upcoming').toLowerCase();
    if (lowerStatus == 'confirmed') return 'Confirmed';
    if (lowerStatus == 'pending') return 'Pending';
    if (lowerStatus == 'completed') return 'Completed';
    return 'Upcoming';
  }

  String _formatLocation(String location) {
    if (location.isEmpty) return location;
    final parts = location
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.length <= 4) {
      return parts.join(', ');
    }
    return parts.sublist(parts.length - 4).join(', ');
  }

  bool _isDoctor() {
    return doctorName != null && doctorName!.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (appointmentId != null && appointmentId!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'ID $appointmentId',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                )
              else
                const SizedBox.shrink(),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusBgColor(),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _getStatusText(),
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _getStatusColor(),
                      ),
                    ),
                  ),
                  if (onEdit != null) ...[
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: onEdit,
                      child: Icon(
                        Icons.edit_outlined,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Doctor name
          if (_isDoctor() && doctorName != null)
            Text(
              doctorName!,
              style: AppTextStyles.roboto.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            )
          else
            const SizedBox.shrink(),
          if (_isDoctor() && doctorName != null) const SizedBox(height: 10),

          // Date and Time row
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                _formatDate(),
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                Icons.access_time_outlined,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  time,
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Action buttons
          if (onReschedule != null || onCancel != null)
            Row(
              children: [
                if (onReschedule != null)
                  Expanded(
                    child: GestureDetector(
                      onTap: onReschedule,
                      child: Container(
                        height: 36,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border, width: 1),
                        ),
                        child: Center(
                          child: Text(
                            'Reschedule',
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 13,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (onReschedule != null && onCancel != null)
                  const SizedBox(width: 10),
                if (onCancel != null)
                  Expanded(
                    child: GestureDetector(
                      onTap: onCancel,
                      child: Container(
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            'Cancel',
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 13,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 10),
          Divider(color: AppColors.border, thickness: 1),
          const SizedBox(height: 10),

          // Hospital name with icon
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
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Location with icon
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _formatLocation(location),
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 13,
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

class MedicationTile extends StatelessWidget {
  final String name;
  final String instruction;
  final String count;

  const MedicationTile({
    super.key,
    required this.name,
    required this.instruction,
    required this.count,
  });

  IconData _getInstructionIcon() {
    final lowerInstruction = instruction.toLowerCase();
    if (lowerInstruction.contains('sleep') ||
        lowerInstruction.contains('night')) {
      return Icons.bedtime_outlined;
    }
    return Icons.restaurant_outlined;
  }

  String _getQuantityText() {
    final countNum = int.tryParse(count) ?? 0;
    final lowerName = name.toLowerCase();
    if (lowerName.contains('capsule')) {
      return '$countNum ${countNum == 1 ? 'day' : 'days'}';
    }
    return '$countNum ${countNum == 1 ? 'day' : 'days'}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Circular pill icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Image.asset(
                AppImages.pill,
                width: 24,
                height: 24,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Medication details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(
                      _getInstructionIcon(),
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      instruction,
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 3,
                      height: 3,
                      decoration: BoxDecoration(
                        color: AppColors.textSecondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _getQuantityText(),
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PaymentRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  const PaymentRow({
    super.key,
    required this.label,
    required this.value,
    this.color = AppColors.textQuaternary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.roboto.copyWith(
            fontSize: 14,
            color: AppColors.textTertiary,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.roboto.copyWith(
            fontSize: 14,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

String convertTimeSlotTo12Hour(String timeSlot) {
  if (timeSlot.isEmpty) return timeSlot;

  if (timeSlot.contains(' - ')) {
    final parts = timeSlot.split(' - ');
    if (parts.length == 2) {
      final startTime = convertSingleTimeTo12Hour(parts[0].trim());
      final endTime = convertSingleTimeTo12Hour(parts[1].trim());
      return '$startTime - $endTime';
    }
  }

  return convertSingleTimeTo12Hour(timeSlot);
}

String convertSingleTimeTo12Hour(String time) {
  if (time.isEmpty) return time;

  try {
    final timeParts = time.split(':');
    if (timeParts.length >= 2) {
      final hour = int.tryParse(timeParts[0]);
      final minute = int.tryParse(timeParts[1]);

      if (hour != null && minute != null) {
        String period = 'AM';
        int displayHour = hour;
        if (hour == 0) {
          displayHour = 12;
        } else if (hour == 12) {
          period = 'PM';
        } else if (hour > 12) {
          displayHour = hour - 12;
          period = 'PM';
        }

        final minuteStr = minute.toString().padLeft(2, '0');
        return '$displayHour:$minuteStr $period';
      }
    }
  } catch (e) {
    return time;
  }

  return time;
}
