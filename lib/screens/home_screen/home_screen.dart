import 'package:atidi_patient/models/home_model/home_appointment_response.dart';
import 'package:atidi_patient/models/home_model/recent_payment_response.dart';
import 'package:atidi_patient/models/profile_model/relation_response.dart';
import 'package:atidi_patient/screens/appointments_screen/appointment_details_screen.dart';
import 'package:atidi_patient/screens/bills_screen/payment_transaction_screen.dart';
import 'package:atidi_patient/screens/home_screen/notification_screen.dart';
import 'package:atidi_patient/screens/auth_screens/splash_screen.dart';
import 'package:atidi_patient/screens/profile_screen/profile_screen.dart';
import 'package:atidi_patient/screens/profile_screen/privacy_settings_screen.dart';
import 'package:atidi_patient/utils/contact_us_screen.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/privacy_policy_screen.dart';
import 'package:atidi_patient/utils/terms&conditions.dart';
import 'package:atidi_patient/utils/toast_utils.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:atidi_patient/widgets/confirmation_dialog.dart';
import 'package:atidi_patient/widgets/home_widgets.dart';
import 'package:atidi_patient/widgets/loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && profileCtrl.relationData.value == null) {
        profileCtrl.getRelationData();
      }

      _checkLocationPermission();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.resumed) {
      _checkLocationPermission();
      homeCtrl.getNotifications();
    }
  }

  Future<void> _checkLocationPermission() async {
    if (!mounted) return;

    locationCtrl.hasCheckedPermission.value = true;

    LocationPermission permission = await Geolocator.checkPermission();
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (serviceEnabled &&
        (permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always)) {
      locationCtrl.isLocationAllowed.value = true;

      if (locationCtrl.userLatitude == 0.0 &&
          locationCtrl.userLongitude == 0.0) {
        await locationCtrl.fetchCurrentLocation();
        await homeCtrl.getClinicsbyLocation();
      }
    } else {
      locationCtrl.isLocationAllowed.value = false;
    }
  }

  Future<void> _handleProfileSettings() async {
    final userDataRequest = profileCtrl.getUserData();
    homeCtrl.getMedicalList();
    final userData = await userDataRequest;
    if (!mounted) return;
    Get.to(() => ProfileScreen(userData: userData));
  }

  void _handleLogout() {
    ConfirmationDialog.show(
      context: context,
      title: 'Logout',
      message: 'Are you sure you want to logout?',
      confirmText: 'Logout',
      confirmButtonColor: AppColors.error,
      onConfirm: () async {
        try {
          bool? isLogout = await loginCtrl.logout();
          if (isLogout ?? false) {
            successToast(message: "Logout Successful");
          }

          splashCtrl.localStorage.erase();
          if (mounted) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const SplashScreen()),
              (route) => false,
            );
          }
        } catch (e) {
          splashCtrl.localStorage.erase();
          if (mounted) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const SplashScreen()),
              (route) => false,
            );
          }
        }
      },
    );
  }

  void _handleRelationSelection(
    BuildContext menuContext,
    Relation relation,
    String displayName,
  ) {
    if (profileCtrl.userData.value?.id == relation.id) {
      warningToast(message: 'Selected user is already active.');
      return;
    }

    if (Navigator.of(menuContext).canPop()) {
      Navigator.of(menuContext).pop();
    }

    Future.delayed(const Duration(milliseconds: 100), () {
      if (!mounted) return;
      ConfirmationDialog.show(
        context: context,
        title: 'Switch User',
        message: 'Switch to $displayName\'s profile?',
        confirmText: 'Switch',
        confirmButtonColor: AppColors.primary,
        onConfirm: () {
          profileCtrl.switchRelationUser(relation);
        },
      );
    });
  }

  Widget _buildHelpSupportItem(
    BuildContext menuContext, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (Navigator.of(menuContext).canPop()) {
          Navigator.of(menuContext).pop();
        }
        onTap();
      },
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.primary.withOpacity(0.15),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.roboto.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRelationItem(BuildContext menuContext, Relation relation) {
    final name = relation.fullName?.trim();
    final relationLabel = relation.relation?.trim();
    final displayName = (name != null && name.isNotEmpty)
        ? name
        : (relationLabel ?? 'Unknown');
    final initialSource = (name != null && name.isNotEmpty)
        ? name
        : (relationLabel ?? 'U');
    final initial = initialSource.substring(0, 1).toUpperCase();
    final profilePath = relation.profile;
    final imageUrl = (profilePath != null && profilePath.isNotEmpty)
        ? '${splashCtrl.s3BucketLink.value}$profilePath'
        : null;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _handleRelationSelection(menuContext, relation, displayName),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: imageUrl != null
                ? Colors.transparent
                : AppColors.primary,
            backgroundImage: imageUrl != null ? NetworkImage(imageUrl) : null,
            child: imageUrl != null
                ? null
                : Text(
                    initial,
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      color: AppColors.surface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  relationLabel ?? '',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Welcome ${splashCtrl.loginStatus == 1 ? 'back' : ''}, ${profileCtrl.userData.value?.fullName ?? ''}!',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                formatDate(DateTime.now()),
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          Obx(() {
            final unreadCount =
                (homeCtrl.notifications.value
                    ?.where((notification) => notification.viewStatus == 0)
                    .length ??
                0);
            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: GestureDetector(
                onTap: () async {
                  await Get.to(() => const NotificationScreen());
                  homeCtrl.getNotifications();
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Center(
                      child: Icon(
                        Icons.notifications_none_rounded,
                        color: AppColors.textPrimary,
                        size: 25,
                      ),
                    ),
                    if (unreadCount > 0)
                      Positioned(
                        right: -6,
                        top: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          child: Center(
                            child: Text(
                              unreadCount > 99 ? '99+' : unreadCount.toString(),
                              style: AppTextStyles.roboto.copyWith(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          }),
          SizedBox(width: 10),
          PopupMenuButton<String>(
            onOpened: () {
              profileCtrl.isRelationsExpanded.value = false;
              homeCtrl.isHelpSupportExpanded.value = false;
              if (profileCtrl.relationData.value == null) {
                profileCtrl.getRelationData();
              }
            },
            offset: const Offset(-20, 50),
            color: AppColors.surface,
            constraints: const BoxConstraints(minWidth: 220),
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    Icon(Icons.person_outline, size: 22, color: Colors.black87),
                    const SizedBox(width: 14),
                    Text(
                      'Profile Settings',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                enabled: false,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Obx(() {
                  final relations = profileCtrl.relationData.value;
                  final isLoadingRelations =
                      relations == null && profileCtrl.isLoading.value;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () {
                          profileCtrl.isRelationsExpanded.toggle();
                        },
                        child: Row(
                          children: [
                            const Icon(
                              Icons.group_outlined,
                              size: 22,
                              color: Colors.black87,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                'Family',
                                style: AppTextStyles.roboto.copyWith(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                            Icon(
                              profileCtrl.isRelationsExpanded.value
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              size: 20,
                              color: Colors.black87,
                            ),
                          ],
                        ),
                      ),

                      if (profileCtrl.isRelationsExpanded.value) ...[
                        const SizedBox(height: 10),
                        if (isLoadingRelations)
                          const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else if (relations == null)
                          Text(
                            'Loading relations...',
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          )
                        else if (relations.isEmpty)
                          Text(
                            'No relations found',
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          )
                        else
                          ...relations.map(
                            (relation) => Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: _buildRelationItem(context, relation),
                            ),
                          ),
                      ],
                    ],
                  );
                }),
              ),
              PopupMenuItem(
                value: 'privacy_settings',
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      size: 22,
                      color: Colors.black87,
                    ),
                    const SizedBox(width: 14),
                    Text(
                      'Privacy & Security',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                enabled: false,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Obx(() {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () {
                          homeCtrl.isHelpSupportExpanded.toggle();
                        },
                        child: Row(
                          children: [
                            const Icon(
                              Icons.help_outline,
                              size: 22,
                              color: Colors.black87,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                'Help & Support',
                                style: AppTextStyles.roboto.copyWith(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                            Icon(
                              homeCtrl.isHelpSupportExpanded.value
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              size: 20,
                              color: Colors.black87,
                            ),
                          ],
                        ),
                      ),
                      if (homeCtrl.isHelpSupportExpanded.value) ...[
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: _buildHelpSupportItem(
                            context,
                            icon: Icons.description_outlined,
                            title: 'Terms & Conditions',
                            onTap: () =>
                                Get.to(() => const TermsOfServiceScreen()),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: _buildHelpSupportItem(
                            context,
                            icon: Icons.privacy_tip_outlined,
                            title: 'Privacy Policy',
                            onTap: () =>
                                Get.to(() => const PrivacyPolicyScreen()),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: _buildHelpSupportItem(
                            context,
                            icon: Icons.contact_support_outlined,
                            title: 'Contact Us',
                            onTap: () => Get.to(() => const ContactUsScreen()),
                          ),
                        ),
                      ],
                    ],
                  );
                }),
              ),
              PopupMenuItem(
                value: 'logout',
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.logout_outlined,
                      size: 22,
                      color: AppColors.error,
                    ),
                    const SizedBox(width: 14),
                    Text(
                      'Log out',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            splashRadius: 0,
            enableFeedback: false,
            onSelected: (value) {
              switch (value) {
                case 'profile':
                  _handleProfileSettings();
                  break;
                case 'privacy_settings':
                  Get.to(() => const PrivacySettingsScreen());
                  break;
                case 'logout':
                  _handleLogout();
                  break;
              }
            },
            child: Material(
              color: Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Center(
                    child: Obx(() {
                      final profileImageUrl =
                          profileCtrl.userData.value?.profile;
                      final hasProfileImage =
                          profileImageUrl != null && profileImageUrl.isNotEmpty;
                      final imageUrl = hasProfileImage
                          ? '${splashCtrl.s3BucketLink.value}$profileImageUrl'
                          : null;
                      return CircleAvatar(
                        radius: 20,
                        backgroundColor: imageUrl != null
                            ? Colors.transparent
                            : AppColors.primary,
                        backgroundImage: imageUrl != null
                            ? NetworkImage(imageUrl)
                            : null,
                        child: imageUrl == null
                            ? Text(
                                profileCtrl
                                            .userData
                                            .value
                                            ?.fullName
                                            ?.isNotEmpty ==
                                        true
                                    ? profileCtrl.userData.value!.fullName![0]
                                          .toUpperCase()
                                    : 'A',
                                style: AppTextStyles.roboto.copyWith(
                                  fontSize: 16,
                                  color: AppColors.surface,
                                  fontWeight: FontWeight.w700,
                                ),
                              )
                            : null,
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 10),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            homeCtrl.getDashBoardStatus(),
            homeCtrl.getAppointments(),
            homeCtrl.getRecentPayments(),
          ]);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          cacheExtent: 500,
          padding: const EdgeInsets.all(10),
          children: [
            Obx(() {
              final dashboard = homeCtrl.dashBoardResponse.value;
              final upcomingCount = dashboard?.upcomingAppointments ?? 0;
              // final medicationCount = dashboard?.medicationCount ?? 0;
              // final pendingBills = dashboard?.pendingBills ?? 0;
              // String appointmentSubtitle = '';
              if (upcomingCount > 0 &&
                  homeCtrl.upcomingAppointments.value != null) {
                final appointments = homeCtrl.upcomingAppointments.value!;
                if (appointments.isNotEmpty) {
                  final firstAppointment = appointments.first;
                  if (firstAppointment.appointmentTimeSlot != null &&
                      firstAppointment.appointmentTimeSlot!.isNotEmpty) {
                    // final timeSlot = firstAppointment.appointmentTimeSlot!;
                    // appointmentSubtitle = 'Today $timeSlot';
                  } else {
                    // appointmentSubtitle = 'Upcoming';
                  }
                } else if (upcomingCount > 0) {
                  // appointmentSubtitle = 'Upcoming';
                }
              }

              return RepaintBoundary(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    StatCard(
                      title: 'Appointments',
                      value:
                          homeCtrl.dashBoardResponse.value?.upcomingAppointments
                              .toString() ??
                          '0',
                      // subtitle: appointmentSubtitle,
                      color: AppColors.dashboardCard1,
                      textColor: AppColors.primary,
                      icon: Icons.calendar_today_outlined,
                      gradientColors: [
                        const Color(0xFF4F7DF9),
                        const Color(0xFF3C3CCF),
                      ],
                    ),
                    const SizedBox(width: 5),
                    StatCard(
                      title: 'Medications',
                      value:
                          homeCtrl.dashBoardResponse.value?.medicationCount
                              .toString() ??
                          '0',
                      // subtitle: medicationCount > 0 ? 'Active' : '',
                      color: AppColors.dashboardCard2,
                      textColor: AppColors.bottombarfocused,
                      icon: Icons.medication,
                      gradientColors: [
                        const Color(0xFF10B981),
                        const Color(0xFF059669),
                      ],
                    ),
                    const SizedBox(width: 5),
                    StatCard(
                      title: 'Pending Bills',
                      value:
                          '₹ ${billsCtrl.billsResponse.value?.totalPendingAmount ?? 0}',
                      // subtitle: pendingBills > 0 ? '$pendingBills pending' : '',
                      color: AppColors.dashboardCard3,
                      textColor: AppColors.textCard3,
                      icon: Icons.receipt,
                      gradientColors: [
                        const Color(0xFFFF6B35),
                        const Color(0xFFFF2700),
                      ],
                      isAmount: true,
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 20),

            Section(
              actionIcon: Icons.location_on_outlined,
              title: 'Nearest Dental Hospitals',
              actionText: 'View all',
              onActionTap: () {
                bottomCtrl.changeScreen(2);
              },
              child: Obx(() {
                if (!locationCtrl.hasCheckedPermission.value) {
                  return Skeletonizer(
                    enabled: true,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.28,
                      ),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          children: [
                            HospitalTileSkeleton(),
                            const SizedBox(height: 10),
                            HospitalTileSkeleton(),
                            const SizedBox(height: 10),
                            HospitalTileSkeleton(),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                final needsPermission =
                    !locationCtrl.isLocationAllowed.value &&
                    locationCtrl.userLatitude == 0.0 &&
                    locationCtrl.userLongitude == 0.0;

                if (needsPermission) {
                  return Container(
                    padding: const EdgeInsets.only(left: 50, bottom: 10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.location_off_outlined,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Location Permission Required',
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Enable location to find nearby hospitals',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          onPressed: () async {
                            bool serviceEnabled =
                                await Geolocator.isLocationServiceEnabled();
                            if (!serviceEnabled) {
                              await Geolocator.openLocationSettings();
                              await Future.delayed(
                                const Duration(milliseconds: 500),
                              );
                              await _checkLocationPermission();
                              return;
                            }

                            LocationPermission permission =
                                await Geolocator.checkPermission();

                            if (permission == LocationPermission.whileInUse ||
                                permission == LocationPermission.always) {
                              await locationCtrl.fetchCurrentLocation();
                              await homeCtrl.getClinicsbyLocation();
                              return;
                            }

                            if (permission == LocationPermission.denied ||
                                permission ==
                                    LocationPermission.deniedForever) {
                              await Geolocator.openAppSettings();
                              await Future.delayed(
                                const Duration(milliseconds: 500),
                              );
                              await _checkLocationPermission();
                            } else {
                              final hasPermission = await locationCtrl
                                  .checkLocationPermissions();
                              if (hasPermission) {
                                await locationCtrl.fetchCurrentLocation();
                                await homeCtrl.getClinicsbyLocation();
                              } else {
                                await Geolocator.openAppSettings();

                                await Future.delayed(
                                  const Duration(milliseconds: 500),
                                );

                                await _checkLocationPermission();
                              }
                            }
                          },
                          icon: const Icon(
                            Icons.location_on,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'Enable Location',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final clinics = homeCtrl.clinicsResponse.value;
                if (clinics == null) {
                  return Skeletonizer(
                    enabled: true,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.28,
                      ),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          children: [
                            HospitalTileSkeleton(),
                            const SizedBox(height: 10),
                            HospitalTileSkeleton(),
                            const SizedBox(height: 10),
                            HospitalTileSkeleton(),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                if (clinics.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(10),
                    child: Center(
                      child: Text(
                        'No nearby hospitals found',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ),
                  );
                }
                return RepaintBoundary(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.28,
                    ),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        children: [
                          ...clinics.asMap().entries.take(5).toList().map((
                            entry,
                          ) {
                            final index = entry.key;
                            final clinic = entry.value;
                            return Column(
                              children: [
                                if (index > 0) const SizedBox(height: 10),
                                HospitalTile(clinic: clinic),
                              ],
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),
            Section(
              onActionTap: () {
                bottomCtrl.changeScreen(1, appointmentsTab: 0);
              },
              actionIcon: Icons.calendar_today_outlined,
              title: 'Upcoming Appointment',
              actionText: 'View all',
              child: Obx(() {
                final appointments = homeCtrl.upcomingAppointments.value;
                if (appointments == null || appointments.isEmpty) {
                  return Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 24,
                          color: Colors.grey[400] ?? Colors.grey,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No upcoming appointments',
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                      ],
                    ),
                  );
                }
                return RepaintBoundary(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...appointments.asMap().entries.map((entry) {
                        final index = entry.key;
                        final appointment = entry.value;
                        final dateParts = parseAppointmentDate(
                          appointment.appointmentDate ?? '',
                        );
                        return Column(
                          children: [
                            if (index > 0) const SizedBox(height: 12),
                            UpcomingAppointmentTile(
                              day: dateParts['day'] ?? '',
                              month: dateParts['month'] ?? '',
                              year: dateParts['year'] ?? '',
                              hospitalName:
                                  appointment.branch?.clinicName ?? '',
                              location:
                                  appointment.branch?.clinicLocation ?? '',
                              time: convertTimeSlotTo12Hour(
                                appointment.appointmentTimeSlot ?? '',
                              ),
                              appointmentId: appointment.appointmentId,
                              status: statusLabel(appointment.status),
                              onReschedule: () {
                                _handleReschedule(context, appointment);
                              },
                              onCancel: () {
                                _handleCancel(context, appointment);
                              },
                            ),
                          ],
                        );
                      }).toList(),
                    ],
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),
            Section(
              actionIcon: Icons.event_note_outlined,
              title: 'Recent Appointments',
              actionText: 'View all',
              onActionTap: () {
                bottomCtrl.changeScreen(1, appointmentsTab: 1);
              },
              child: Obx(() {
                final appointments =
                    homeCtrl.recentlyCompletedAppointments.value;
                if (appointments == null || appointments.isEmpty) {
                  return const Center(
                    child: Text(
                      'No recent appointments',
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  );
                }
                return RepaintBoundary(
                  child: GestureDetector(
                    onTap: () {
                      bottomCtrl.changeScreen(1, appointmentsTab: 1);
                    },
                    child: Column(
                      children: [
                        ...appointments.take(2).toList().asMap().entries.map((
                          entry,
                        ) {
                          final index = entry.key;
                          final appointment = entry.value;
                          final dateParts = parseAppointmentDate(
                            appointment.appointmentDate ?? '',
                          );
                          return Column(
                            children: [
                              if (index > 0) const SizedBox(height: 10),
                              RecentAppointmentTile(
                                day: dateParts['day'] ?? '',
                                month: dateParts['month'] ?? '',
                                year: dateParts['year'] ?? '',
                                hospitalName:
                                    appointment.doctor?.fullName ??
                                    appointment.branch?.clinicName ??
                                    '',
                                designation:
                                    appointment.doctor?.designation ?? '',
                                location:
                                    appointment.branch?.clinicLocation ?? '',
                                time: convertTimeSlotTo12Hour(
                                  appointment.appointmentTimeSlot ?? '',
                                ),
                                status: 'Completed',
                              ),
                            ],
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),
            Section(
              actionIcon: Icons.medication_outlined,
              title: 'Recent Medications',
              actionText: 'View all',
              onActionTap: () {
                bottomCtrl.changeScreen(3, reportsTab: 2);
              },
              child: Obx(() {
                final medications = homeCtrl.activeMedications.value;
                if (medications == null || medications.isEmpty) {
                  return const Center(
                    child: Text(
                      'No recent medications',
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  );
                }
                return RepaintBoundary(
                  child: GestureDetector(
                    onTap: () {
                      bottomCtrl.changeScreen(3, reportsTab: 2);
                    },
                    child: Column(
                      children: medications.asMap().entries.map((entry) {
                        final index = entry.key;
                        final medication = entry.value;
                        return Column(
                          children: [
                            if (index > 0) const SizedBox(height: 10),
                            MedicationTile(
                              name: medication.medicationName ?? '',
                              instruction:
                                  medication.dosageIntakeTiming?.join(', ') ??
                                  '',
                              count: medication.days?.toString() ?? '',
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),
            Section(
              actionIcon: Icons.payment_outlined,
              title: 'Recent Payments',
              actionText: '',
              onActionTap: () {
                final payments = homeCtrl.recentPayments.value;
                if (payments == null || payments.isEmpty) {
                  return;
                }
                final firstPayment = payments.first;
                if (firstPayment.paymentStatus?.toLowerCase() != 'captured') {
                  return;
                }
                if (firstPayment.billId != null) {
                  Get.to(
                    () => PaymentTransactionScreen(billId: firstPayment.billId),
                  );
                }
              },
              child: Obx(() {
                final payments = homeCtrl.recentPayments.value;
                if (payments == null || payments.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text(
                        'No recent payments',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ),
                  );
                }
                final firstPayment = payments.first;
                final isFirstCaptured =
                    firstPayment.paymentStatus?.toLowerCase() == 'captured';
                if (!isFirstCaptured) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text(
                        'No recent payments',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ),
                  );
                }
                final payment = firstPayment;
                return GestureDetector(
                  onTap: () {
                    if (payment.billId != null) {
                      Get.to(
                        () => PaymentTransactionScreen(billId: payment.billId),
                      );
                    }
                  },
                  child: _RecentPaymentCard(payment: payment),
                );
              }),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _RecentPaymentCard extends StatelessWidget {
  final Payment payment;

  const _RecentPaymentCard({required this.payment});

  String _formatCapturedTime(String? timeString) {
    if (timeString == null || timeString.isEmpty) return '-';

    try {
      DateTime? date;
      if (timeString.contains('T') || timeString.contains('-')) {
        date = DateTime.tryParse(timeString);
      }
      if (date == null) {
        return timeString;
      }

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

      String period = 'AM';
      int hour = date.hour;
      if (hour == 0) {
        hour = 12;
      } else if (hour == 12) {
        period = 'PM';
      } else if (hour > 12) {
        hour = hour - 12;
        period = 'PM';
      }

      final minute = date.minute.toString().padLeft(2, '0');

      return '$day $month $year · $hour:$minute $period';
    } catch (e) {
      return timeString;
    }
  }

  String _formatStatus(String? status) {
    if (status == null || status.isEmpty) return '-';
    return '${status[0].toUpperCase()}${status.substring(1).toLowerCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final isCaptured = payment.paymentStatus?.toLowerCase() == 'captured';
    final statusText = _formatStatus(payment.paymentStatus);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Captured badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF8979FF).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Icon(
                    Icons.credit_card_outlined,
                    color: const Color(0xFF8979FF),
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Payment ID',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      payment.paymentId ?? '-',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                payment.amount != null ? '₹${payment.amount}' : '-',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Method and Status row
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Method',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        (payment.paymentGroup?.substring(0, 1).toUpperCase() ??
                                '') +
                            (payment.paymentGroup?.substring(1) ?? ''),
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Status',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        statusText,
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: isCaptured
                              ? AppColors.success
                              : AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Captured Time
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Captured Time',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatCapturedTime(payment.paymentCapturedTime),
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

extension _HomeScreenStateExtension on _HomeScreenState {
  void _handleReschedule(
    BuildContext context,
    UpcomingAppointment appointment,
  ) {
    if (appointment.id == null) {
      warningToast(message: 'Appointment ID not available');
      return;
    }

    ConfirmationDialog.show(
      context: context,
      title: 'Confirm Reschedule',
      message: 'Are you sure you want to reschedule this appointment?',
      confirmText: 'Yes, Reschedule',
      cancelText: 'Cancel',
      confirmButtonColor: const Color(0xFFFF4F00),
      onConfirm: () async {
        loaderController.showLoader();
        try {
          final response = await appointmentCtrl.getAppointment(
            appointmentId: appointment.id!,
          );
          loaderController.hideLoader();
          if (response?.success == true && response?.data != null) {
            int? branchId;
            if (response!.data!.branch?.branchId != null) {
              branchId = int.tryParse(
                response.data!.branch!.branchId.toString(),
              );
            }
            if (branchId == null && response.data?.branch != null) {
              final branch = response.data!.branch!;
              if (branch.branchId != null && branch.branchId!.isNotEmpty) {
                branchId = int.tryParse(branch.branchId.toString());
              }
              if (branchId == null && branch.id != null) {
                branchId = branch.id;
              }
            }
            Get.to(
              () => AppointmentDetailsScreen(
                isBooking: false,
                isReschedule: true,
                appointmentData: response.data,
                branchId: branchId,
              ),
            );
          } else {
            warningToast(
              message:
                  response?.message ?? 'Failed to load appointment details',
            );
          }
        } catch (e) {
          loaderController.hideLoader();
          warningToast(message: 'Error loading appointment: $e');
        }
      },
    );
  }

  void _handleCancel(BuildContext context, UpcomingAppointment appointment) {
    if (appointment.id == null) {
      warningToast(message: 'Appointment ID not available');
      return;
    }

    ConfirmationDialog.show(
      context: context,
      title: 'Cancel Appointment',
      message: 'Are you sure you want to cancel this appointment?',
      confirmText: 'Yes, Cancel',
      cancelText: 'No',
      confirmButtonColor: AppColors.error,
      onConfirm: () async {
        loaderController.showLoader();
        try {
          final response = await appointmentCtrl.cancelAppointment(
            appointmentId: appointment.id!,
          );
          loaderController.hideLoader();

          if (response?.success == true) {
            homeCtrl.getDashBoardStatus();
            homeCtrl.getAppointments();

            _showSuccessDialog(
              message:
                  response?.message ?? 'Appointment cancelled successfully',
            );
          } else {
            warningToast(
              message: response?.message ?? 'Failed to cancel appointment',
            );
          }
        } catch (e) {
          loaderController.hideLoader();
          warningToast(message: 'Error cancelling appointment: $e');
        }
      },
    );
  }

  void _showSuccessDialog({String? message}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 500), () {
        final context = Get.context;
        if (context != null && context.mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext dialogContext) {
              Future.delayed(const Duration(seconds: 2), () {
                if (dialogContext.mounted &&
                    Navigator.of(dialogContext).canPop()) {
                  Navigator.of(dialogContext).pop();
                }
              });

              return Dialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 50,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        message ?? 'Appointment cancelled successfully',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }
      });
    });
  }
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
