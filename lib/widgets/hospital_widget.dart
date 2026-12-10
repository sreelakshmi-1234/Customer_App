import 'package:atidi_patient/models/home_model/view_clinic_response.dart';
import 'package:atidi_patient/screens/appointments_screen/clinic_visit_slots_screen.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DoctorCard extends StatefulWidget {
  final String doctorName;
  final String specialization;
  final String description;
  final String? profileImage;
  final int branchId;
  final int? doctorId;
  final Clinics? clinics;
  const DoctorCard({
    super.key,
    required this.doctorName,
    required this.specialization,
    required this.description,
    this.profileImage,
    required this.branchId,
    this.doctorId,
    this.clinics,
  });

  @override
  State<DoctorCard> createState() => DoctorCardState();
}

class DoctorCardState extends State<DoctorCard> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          // Profile Image
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(8),
            ),
            child:
                widget.profileImage != null && widget.profileImage!.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      '${splashCtrl.s3BucketLink.value}${widget.profileImage}',
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: AppColors.border,
                          child: Icon(
                            Icons.person,
                            size: 30,
                            color: Colors.grey.shade400,
                          ),
                        );
                      },
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.person,
                      size: 30,
                      color: AppColors.primary,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          // Name and Specialization
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.doctorName,
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  widget.specialization.substring(0, 1).toUpperCase() +
                      widget.specialization.substring(1),
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Book Button
          SizedBox(
            height: 30,
            child: ElevatedButton(
              onPressed: () {
                appointmentCtrl.getFollowUpDetails(branchId: widget.branchId);
                Get.to(
                  () => ClinicVisitSlotsScreen(
                    branchId: widget.branchId,
                    doctorId: widget.doctorId,
                    clinics: widget.clinics,
                    doctorImage: widget.profileImage,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: Text(
                'Book',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.surface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
