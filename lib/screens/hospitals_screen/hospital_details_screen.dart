import 'package:atidi_patient/models/home_model/near_by_clinics_response.dart';
import 'package:atidi_patient/utils/assets.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:atidi_patient/widgets/hospital_widget.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../appointments_screen/clinic_visit_slots_screen.dart';

class HospitalDetailsScreen extends StatefulWidget {
  final Clinic clinic;
  final int? branchId;

  const HospitalDetailsScreen({super.key, required this.clinic, this.branchId});

  @override
  State<HospitalDetailsScreen> createState() => _HospitalDetailsScreenState();
}

class _HospitalDetailsScreenState extends State<HospitalDetailsScreen> {
  final CarouselSliderController _carouselController =
      CarouselSliderController();
  final RxInt _currentImageIndex = 0.obs;
  final RxBool _isDescriptionExpanded = false.obs;

  @override
  void initState() {
    super.initState();
    homeCtrl.viewClinicsResponse.value = null;
    if (widget.branchId != null) {
      homeCtrl.getViewClinics(branchId: widget.branchId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImageCarousel(),
                _buildHospitalInfoCard(),
                Obx(() {
                  final clinicData = homeCtrl.viewClinicsResponse.value;
                  final doctorsVisible =
                      clinicData?.clinics?.doctorsVisibleStatus == 1;
                  final doctors = clinicData?.users;
                  final hasDoctors = doctors != null && doctors.isNotEmpty;
                  if (doctorsVisible && hasDoctors) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildDoctorsSection(),
                        const SizedBox(height: 10),
                      ],
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Lottie.asset("assets/doctor.json", height: 300),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageCarousel() {
    return Obx(() {
      final isLoading = homeCtrl.isLoadingAppointments.value;
      final clinicData = homeCtrl.viewClinicsResponse.value?.clinics;
      final images = (isLoading || clinicData == null)
          ? []
          : (clinicData.clinicImages ?? []);
      final imageCount = images.isNotEmpty ? images.length : 1;
      final clinicName = (isLoading || clinicData == null)
          ? (widget.clinic.clinicName ?? 'H')
          : (clinicData.clinicName ?? widget.clinic.clinicName ?? 'H');
      final firstLetter = clinicName.isNotEmpty
          ? clinicName[0].toUpperCase()
          : 'H';
      final carouselHeight = 250.0;

      if (imageCount == 0) {
        return SizedBox(
          height: carouselHeight,
          width: double.infinity,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(color: Colors.grey.shade300),
                  child: Center(
                    child: Text(
                      firstLetter,
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 80,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.3),
                        Colors.black.withOpacity(0.5),
                      ],
                    ),
                  ),
                ),
              ),
              _buildBackButton(),
            ],
          ),
        );
      }

      return SizedBox(
        height: carouselHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CarouselSlider.builder(
                carouselController: _carouselController,
                itemCount: imageCount,
                itemBuilder: (context, index, realIndex) {
                  if (images.isNotEmpty && index < images.length) {
                    final imageUrl = images[index].clinicImages;
                    return Container(
                      width: double.infinity,
                      height: carouselHeight,
                      decoration: BoxDecoration(color: Colors.grey.shade300),
                      child: imageUrl != null && imageUrl.isNotEmpty
                          ? Image.network(
                              '${splashCtrl.s3BucketLink.value}$imageUrl',
                              width: double.infinity,
                              height: carouselHeight,
                              fit: BoxFit.cover,
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                    if (loadingProgress == null) {
                                      return child;
                                    }
                                    return Container(
                                      color: Colors.grey.shade300,
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          strokeWidth: 1,
                                          color: AppColors.primary,
                                          value:
                                              loadingProgress
                                                      .expectedTotalBytes !=
                                                  null
                                              ? loadingProgress
                                                        .cumulativeBytesLoaded /
                                                    loadingProgress
                                                        .expectedTotalBytes!
                                              : null,
                                        ),
                                      ),
                                    );
                                  },
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    color: Colors.grey.shade300,
                                    child: Center(
                                      child: Image.asset(
                                        AppImages.logo,
                                        width: double.infinity,
                                        height: carouselHeight,
                                      ),
                                    ),
                                  ),
                            )
                          : Container(
                              color: Colors.grey.shade300,
                              child: Center(
                                child: Image.asset(
                                  AppImages.logo,
                                  width: double.infinity,
                                  height: carouselHeight,
                                ),
                              ),
                            ),
                    );
                  }
                  return Image.asset(
                    AppImages.logo,
                    width: double.infinity,
                    height: carouselHeight,
                  );
                },
                options: CarouselOptions(
                  height: carouselHeight,
                  viewportFraction: 1.0,
                  autoPlay: imageCount > 1,
                  autoPlayInterval: const Duration(seconds: 3),
                  autoPlayAnimationDuration: const Duration(milliseconds: 800),
                  autoPlayCurve: Curves.fastOutSlowIn,
                  enlargeCenterPage: false,
                  enableInfiniteScroll: imageCount > 1,
                  onPageChanged: (index, reason) {
                    _currentImageIndex.value = index;
                  },
                ),
              ),
            ),
            // Blur overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.2),
                      Colors.black.withOpacity(0.4),
                    ],
                  ),
                ),
              ),
            ),
            _buildBackButton(),
            Positioned(
              bottom: 10,
              left: 0,
              right: 0,
              child: Obx(
                () => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    imageCount,
                    (index) => Container(
                      width: 5,
                      height: 5,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _currentImageIndex.value == index
                            ? AppColors.primary
                            : Colors.white.withOpacity(0.5),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildBackButton() {
    return Positioned(
      top: MediaQuery.of(context).padding.top,
      left: 20,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: IconButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          icon: const Icon(
            Icons.arrow_back_rounded,
            size: 20,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Get.back(),
        ),
      ),
    );
  }

  Widget _buildHospitalInfoCard() {
    return Obx(() {
      final isLoading = homeCtrl.isLoadingAppointments.value;
      final clinicData = homeCtrl.viewClinicsResponse.value?.clinics;
      final clinicName = (isLoading || clinicData == null)
          ? (widget.clinic.clinicName ?? 'Hospital')
          : (clinicData.clinicName ?? widget.clinic.clinicName ?? 'Hospital');
      final logoUrl = (isLoading || clinicData == null)
          ? widget.clinic.clinicLogo
          : (clinicData.clinicLogo ?? widget.clinic.clinicLogo);
      final clinicDescription = (isLoading || clinicData == null)
          ? (widget.clinic.brief ?? '')
          : (clinicData.clinicDescription ?? widget.clinic.brief ?? '');
      final rating = widget.clinic.rating ?? '0';
      final location = widget.clinic.clinicLocation ?? '';
      final timing = _getTodayTiming(widget.clinic);

      return Transform.translate(
        offset: const Offset(0, -80),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Clinic Logo
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border, width: 1),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: logoUrl != null && logoUrl.isNotEmpty
                          ? Image.network(
                              '${splashCtrl.s3BucketLink.value}$logoUrl',
                              width: 70,
                              height: 70,
                              fit: BoxFit.cover,
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Container(
                                      color: Colors.grey.shade300,
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.primary,
                                          value:
                                              loadingProgress
                                                      .expectedTotalBytes !=
                                                  null
                                              ? loadingProgress
                                                        .cumulativeBytesLoaded /
                                                    loadingProgress
                                                        .expectedTotalBytes!
                                              : null,
                                        ),
                                      ),
                                    );
                                  },
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    color: AppColors.primary,
                                    child: Center(
                                      child: Text(
                                        clinicName.isNotEmpty
                                            ? clinicName[0].toUpperCase()
                                            : 'H',
                                        style: AppTextStyles.roboto.copyWith(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.surface,
                                        ),
                                      ),
                                    ),
                                  ),
                            )
                          : Container(
                              color: AppColors.primary,
                              child: Center(
                                child: Text(
                                  clinicName.isNotEmpty
                                      ? clinicName[0].toUpperCase()
                                      : 'H',
                                  style: AppTextStyles.roboto.copyWith(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.surface,
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Name and Rating
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                _formatHospitalName(clinicName),
                                style: AppTextStyles.roboto.copyWith(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  size: 16,
                                  color: Colors.green.shade600,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  rating,
                                  style: AppTextStyles.roboto.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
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
                            if (timing != null) ...[
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.access_time_rounded,
                                      size: 14,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      timing,
                                      style: AppTextStyles.roboto.copyWith(
                                        fontSize: 11,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            // Text(
                            //   '$reviewsCount+ reviews',
                            //   style: AppTextStyles.roboto.copyWith(
                            //     fontSize: 12,
                            //     color: AppColors.textSecondary,
                            //   ),
                            // ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              // Description
              if (clinicDescription.isNotEmpty) ...[
                const SizedBox(height: 15),
                GestureDetector(
                  onTap: clinicDescription.length > 70
                      ? () {
                          _isDescriptionExpanded.value =
                              !_isDescriptionExpanded.value;
                        }
                      : null,
                  child: RichText(
                    textAlign: TextAlign.start,
                    text: TextSpan(
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                      children: [
                        TextSpan(
                          text:
                              _isDescriptionExpanded.value ||
                                  clinicDescription.length <= 100
                              ? clinicDescription
                              : '${clinicDescription.substring(0, 100)}...',
                        ),
                        if (clinicDescription.length > 100)
                          TextSpan(
                            text: _isDescriptionExpanded.value
                                ? ' show less'
                                : ' show more',
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 13,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 15),
              // Tags for timing and location
              if (location.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  width: double.infinity,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          location,
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                          maxLines: null,
                          overflow: TextOverflow.visible,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 15),
              // Book Appointment Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    appointmentCtrl.getFollowUpDetails(
                      branchId: widget.branchId,
                    );
                    Get.to(
                      () => ClinicVisitSlotsScreen(
                        branchId: widget.branchId,
                        clinics: homeCtrl.viewClinicsResponse.value?.clinics,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Book Appointment',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  String _formatHospitalName(String hospitalName) {
    if (hospitalName.isEmpty) return hospitalName;

    final commaIndex = hospitalName.indexOf(',');
    if (commaIndex != -1) {
      return hospitalName.substring(0, commaIndex).trim();
    }

    return hospitalName;
  }

  Widget _buildDoctorsSection() {
    return Transform.translate(
      offset: const Offset(0, -50),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Doctors Available',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Obx(() {
                  final isLoading = homeCtrl.isLoadingAppointments.value;
                  final clinicData = homeCtrl.viewClinicsResponse.value;
                  final doctorsCount = (isLoading || clinicData == null)
                      ? 0
                      : (clinicData.clinics?.doctorsVisibleStatus == 1
                            ? (clinicData.users?.length ?? 0)
                            : 0);
                  return Text(
                    '$doctorsCount Doctors',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  );
                }),
              ],
            ),
          ),
          Obx(() {
            final isLoading = homeCtrl.isLoadingAppointments.value;
            final clinicData = homeCtrl.viewClinicsResponse.value;

            if (isLoading || clinicData == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              );
            }
            final doctorsVisibleStatus =
                clinicData.clinics?.doctorsVisibleStatus;
            if (doctorsVisibleStatus == 1) {
              final doctors = clinicData.users ?? [];
              if (doctors.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'No doctors available',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              }
              return Column(
                children: doctors.map((doctor) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: DoctorCard(
                      doctorName: doctor.fullName ?? 'Unknown',
                      specialization: doctor.designation ?? 'Doctor',
                      description:
                          doctor.description ??
                          'Dr. ${doctor.fullName ?? "Doctor"}',
                      profileImage: doctor.profile,
                      branchId: widget.branchId ?? 0,
                      doctorId: doctor.userId,
                      clinics: clinicData.clinics,
                    ),
                  );
                }).toList(),
              );
            }
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'No doctors available',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  String? _getTodayTiming(Clinic clinic) {
    if (clinic.googleTimings == null || clinic.googleTimings!.isEmpty) {
      return null;
    }
    final now = DateTime.now();
    final dayOfWeek = now.weekday;
    final dayNames = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    final todayName = dayNames[dayOfWeek - 1];
    for (final timing in clinic.googleTimings!) {
      if (timing.startsWith(todayName)) {
        final colonIndex = timing.indexOf(':');
        if (colonIndex != -1 && colonIndex < timing.length - 1) {
          final timingString = timing.substring(colonIndex + 1).trim();
          if (timingString.toLowerCase().contains('closed')) {
            return 'Closed';
          }
          final timeRanges = timingString.split(',');
          if (timeRanges.isNotEmpty) {
            final processedRanges = <String>[];
            for (final range in timeRanges) {
              final trimmedRange = range.trim();
              final rangeParts = trimmedRange.split(RegExp(r'[–—-]'));
              if (rangeParts.length >= 2) {
                final startTime = rangeParts.first.trim();
                final endTime = rangeParts.last.trim();
                String finalStartTime = startTime;
                if (!startTime.toUpperCase().contains('AM') &&
                    !startTime.toUpperCase().contains('PM') &&
                    endTime.isNotEmpty) {
                  if (endTime.toUpperCase().contains('PM')) {
                    final startHour = int.tryParse(startTime.split(':').first);
                    if (startHour != null && startHour < 12) {
                      finalStartTime = '$startTime PM';
                    } else {
                      finalStartTime = startTime;
                    }
                  } else if (endTime.toUpperCase().contains('AM')) {
                    finalStartTime = '$startTime AM';
                  }
                }
                if (endTime.isNotEmpty) {
                  processedRanges.add('$finalStartTime – $endTime');
                } else {
                  processedRanges.add(trimmedRange);
                }
              } else {
                processedRanges.add(trimmedRange);
              }
            }
            return processedRanges.join(', ');
          }

          return timingString;
        }
        return timing;
      }
    }

    return null;
  }
}
