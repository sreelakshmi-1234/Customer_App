import 'dart:async';

import 'package:atidi_patient/models/appointments_model/all_appointments_response.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/toast_utils.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:atidi_patient/widgets/appointment_widget.dart';
import 'package:atidi_patient/widgets/confirmation_dialog.dart';
import 'package:atidi_patient/widgets/home_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'appointment_details_screen.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

const Set<int> _upcomingActionStatuses = {0, 8};

class _AppointmentsScreenState extends State<AppointmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final RxInt _selectedTabIndex = 0.obs;
  final RxInt _pendingTabIndex = 0.obs;
  final ScrollController _tabScrollController = ScrollController();
  final Map<int, GlobalKey> _tabKeys = {};

  final List<String> _tabs = [
    'Upcoming',
    'Completed',
    'No Show',
    'Cancelled',
    'All',
  ];
  Timer? _scrollDebounceTimer;
  Timer? _searchDebounceTimer;
  static const Duration _debounceDelay = Duration(milliseconds: 300);
  static const Duration _searchDebounceDelay = Duration(milliseconds: 500);

  void _checkAndNavigateToTab() {
    if (bottomCtrl.currentIndex == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          final desiredTabIndex = bottomCtrl.getAppointmentsTabIndex();
          if (desiredTabIndex != null) {
            if (desiredTabIndex != _tabController.index) {
              _tabController.animateTo(desiredTabIndex);
            }
            _selectedTabIndex.value = desiredTabIndex;
            appointmentCtrl.getAllAppointments(
              reset: true,
              status: getStatusForTab(desiredTabIndex),
            );
          }
        }
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(_onTabChanged);
    _searchController.addListener(_onSearchChanged);
    for (int i = 0; i < _tabs.length; i++) {
      _tabKeys[i] = GlobalKey();
    }

    bottomCtrl.addListener(_checkAndNavigateToTab);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final desiredTabIndex = bottomCtrl.getAppointmentsTabIndex();
      final initialTabIndex = desiredTabIndex ?? 0;

      if (desiredTabIndex != null) {
        _tabController.animateTo(desiredTabIndex);
        _selectedTabIndex.value = desiredTabIndex;
      }

      appointmentCtrl.getAllAppointments(
        reset: true,
        status: getStatusForTab(initialTabIndex),
      );
    });
  }

  void _onSearchChanged() {
    setState(() {});
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = Timer(_searchDebounceDelay, () {
      final searchQuery = _searchController.text.trim();
      appointmentCtrl.setSearchQuery(searchQuery);
      appointmentCtrl.getAllAppointments(
        reset: true,
        status: getStatusForTab(_tabController.index),
        search: searchQuery,
      );
    });
  }

  void _onTabChanged() {
    final currentIndex = _tabController.index;
    final isChanging = _tabController.indexIsChanging;

    if (isChanging) {
      if (currentIndex != _selectedTabIndex.value) {
        _pendingTabIndex.value = currentIndex;
        appointmentCtrl.clearAppointmentsForTabChange(
          getStatusForTab(currentIndex),
        );
        _selectedTabIndex.value = currentIndex;
        _scrollToSelectedTab(currentIndex);
      }
    } else {
      if (_pendingTabIndex.value == currentIndex) {
        _pendingTabIndex.value = 0;
        if (!appointmentCtrl.isLoadingAppointments.value ||
            appointmentCtrl.appointments.isNotEmpty) {
          appointmentCtrl.clearAppointmentsForTabChange(
            getStatusForTab(currentIndex),
          );
        }
        appointmentCtrl.getAllAppointments(
          reset: true,
          status: getStatusForTab(currentIndex),
          search: appointmentCtrl.currentSearch,
        );
      } else if (currentIndex != _selectedTabIndex.value ||
          appointmentCtrl.currentStatus != getStatusForTab(currentIndex)) {
        if (currentIndex != _selectedTabIndex.value) {
          _selectedTabIndex.value = currentIndex;
          _scrollToSelectedTab(currentIndex);
        }
        appointmentCtrl.clearAppointmentsForTabChange(
          getStatusForTab(currentIndex),
        );
        appointmentCtrl.getAllAppointments(
          reset: true,
          status: getStatusForTab(currentIndex),
          search: appointmentCtrl.currentSearch,
        );
      }
    }
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification is ScrollUpdateNotification) {
      final metrics = notification.metrics;
      final threshold = 200.0;
      final isNearBottom =
          metrics.pixels >= metrics.maxScrollExtent - threshold;

      if (isNearBottom) {
        _scrollDebounceTimer?.cancel();
        _scrollDebounceTimer = Timer(_debounceDelay, () {
          if (appointmentCtrl.hasMore.value &&
              !appointmentCtrl.isLoadingMore.value &&
              !appointmentCtrl.isLoadingAppointments.value) {
            appointmentCtrl.loadMoreAppointments();
          }
        });
      }
    }

    if (notification is ScrollEndNotification) {
      _scrollDebounceTimer?.cancel();
      final metrics = notification.metrics;
      final threshold = 200.0;
      final isNearBottom =
          metrics.pixels >= metrics.maxScrollExtent - threshold;

      if (isNearBottom) {
        if (appointmentCtrl.hasMore.value &&
            !appointmentCtrl.isLoadingMore.value &&
            !appointmentCtrl.isLoadingAppointments.value) {
          appointmentCtrl.loadMoreAppointments();
        }
      }
    }

    return false;
  }

  void _scrollToSelectedTab(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_tabKeys[index]?.currentContext != null &&
          _tabScrollController.hasClients) {
        Scrollable.ensureVisible(
          _tabKeys[index]!.currentContext!,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          alignment: 0.5,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollDebounceTimer?.cancel();
    _searchDebounceTimer?.cancel();
    bottomCtrl.removeListener(_checkAndNavigateToTab);
    _tabController.dispose();
    _searchController.dispose();
    _tabScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const SizedBox(height: 10),
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 60, 16, 10),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search appointments',
                hintStyle: AppTextStyles.roboto.copyWith(
                  color: Colors.grey.shade400,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  size: 20,
                  color: Colors.grey.shade400,
                ),
                suffix: _searchController.text.isNotEmpty
                    ? InkWell(
                        onTap: () {
                          _searchController.clear();
                        },
                        child: Icon(
                          Icons.close,
                          size: 20,
                          color: Colors.grey.shade400,
                        ),
                      )
                    : null,
                filled: true,
                fillColor: const Color(0xFFF4F4F6),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              bottomCtrl.changeScreen(2);
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.bottombarfocused,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  'Book Appointment',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.surface,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            color: AppColors.surface,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  controller: _tabScrollController,
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    child: Obx(() {
                      final selectedIndex = _selectedTabIndex.value;
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(
                          _tabs.length,
                          (index) => GestureDetector(
                            onTap: () {
                              _tabController.animateTo(index);
                            },
                            child: Container(
                              key: _tabKeys[index],
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: selectedIndex == index
                                        ? AppColors.primary
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                              ),
                              child: Text(
                                _tabs[index],
                                style: AppTextStyles.roboto.copyWith(
                                  fontSize: 14,
                                  fontWeight: selectedIndex == index
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  color: selectedIndex == index
                                      ? Colors.black87
                                      : Colors.grey,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: Obx(() {
              final isLoading = appointmentCtrl.isLoadingAppointments.value;
              final appointments = appointmentCtrl.appointments;
              final isLoadingMore = appointmentCtrl.isLoadingMore.value;
              final hasMore = appointmentCtrl.hasMore.value;
              if (isLoading && appointments.isEmpty) {
                return _buildSkeletonLoader();
              }
              final filteredAppointments = appointments;
              return NotificationListener<ScrollNotification>(
                onNotification: _handleScrollNotification,
                child: TabBarView(
                  controller: _tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildAppointmentList(
                      filteredAppointments,
                      emptyMessage: 'No upcoming appointments found.',
                      isLoadingMore: isLoadingMore,
                      hasMore: hasMore,
                    ),
                    _buildAppointmentList(
                      filteredAppointments,
                      emptyMessage: 'No completed appointments found.',
                      isLoadingMore: isLoadingMore,
                      hasMore: hasMore,
                    ),
                    _buildAppointmentList(
                      filteredAppointments,
                      emptyMessage: 'No no-show appointments found.',
                      isLoadingMore: isLoadingMore,
                      hasMore: hasMore,
                    ),
                    _buildAppointmentList(
                      filteredAppointments,
                      emptyMessage: 'No cancelled appointments found.',
                      isLoadingMore: isLoadingMore,
                      hasMore: hasMore,
                    ),
                    _buildAppointmentList(
                      filteredAppointments,
                      emptyMessage: 'No appointments available.',
                      isLoadingMore: isLoadingMore,
                      hasMore: hasMore,
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonLoader({int count = 3}) {
    return Skeletonizer(
      enabled: true,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: count,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          return SkeletonAppointmentCard();
        },
      ),
    );
  }

  Widget _buildAppointmentList(
    List<AllData> appointments, {
    required String emptyMessage,
    required bool isLoadingMore,
    required bool hasMore,
  }) {
    if (appointments.isEmpty && !appointmentCtrl.isLoadingAppointments.value) {
      return Center(
        child: Text(
          emptyMessage,
          style: AppTextStyles.roboto.copyWith(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: appointments.length + (isLoadingMore ? 2 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        if (index >= appointments.length) {
          if (isLoadingMore) {
            return Skeletonizer(
              enabled: true,
              child: SkeletonAppointmentCard(),
            );
          }
          return const SizedBox.shrink();
        }

        final appointment = appointments[index];
        final details = appointment.appointmentDetails;
        final branch = appointment.branch?.isNotEmpty == true
            ? appointment.branch!.first
            : null;
        final doctor = appointment.doctor
            ?.firstWhere(
              (doc) => doc != null && (doc.fullName ?? '').trim().isNotEmpty,
              orElse: () => null,
            )
            ?.fullName;

        final statusValue = normalizeStatus(details?.checkedInStatus);
        final status = statusLabel(statusValue);
        final statusColor = tabStatusColor(statusValue);
        final statusTextColor = tabStatusTextColor(statusValue);
        final showActions = _upcomingActionStatuses.contains(statusValue);

        final hospitalName =
            branch?.clinicName ?? details?.clinicName ?? 'Unknown Clinic';
        final address =
            branch?.clinicLocation ?? branch?.address?.toString() ?? '-';
        final appointmentId = details?.appointmentId ?? '-';
        final appointmentDate = details?.appointmentDate;
        final appointmentTime = details?.appointmentTimeSlot ?? '-';
        final doctorName = doctor != null
            ? 'Dr. $doctor'
            : 'Hospital appointment';

        return AppointmentCard(
          key: ValueKey(details?.id ?? index),
          status: status,
          statusColor: statusColor,
          statusTextColor: statusTextColor,
          hospitalName: hospitalName,
          appointmentId: appointmentId,
          doctor: doctorName,
          address: address,
          date: appointmentDate ?? '-',
          time: convertTimeSlotTo12Hour(
            convertTimeSlotTo12Hour(appointmentTime),
          ),
          showActions: showActions,
          onTap: () => _showAppointmentDetailsPopup(
            context,
            appointment,
            status,
            statusColor,
            statusTextColor,
          ),

          onEdit: () async {
            if (details?.id == null) {
              warningToast(message: 'Appointment ID not available');
              return;
            }
            loaderController.showLoader();
            try {
              final response = await appointmentCtrl.getAppointment(
                appointmentId: details!.id!,
              );
              loaderController.hideLoader();
              if (response?.success == true && response?.data != null) {
                Get.to(
                  () => AppointmentDetailsScreen(
                    isBooking: false,
                    appointmentData: response!.data,
                    branchId: branch?.id != null
                        ? int.tryParse(branch!.id!.toString())
                        : null,
                    preSelectedDoctorId: response.data?.doctor?.doctorId,
                    preSelectedDoctorName: response.data?.doctor?.fullName,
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
          onReschedule: () {
            _handleReschedule(context, details);
          },
          onCancel: () {
            _handleCancel(context, details);
          },
        );
      },
    );
  }

  Future<void> _showAppointmentDetailsPopup(
    BuildContext context,
    AllData appointment,
    String status,
    Color statusColor,
    Color statusTextColor,
  ) async {
    final details = appointment.appointmentDetails;
    if (details?.id == null) {
      warningToast(message: 'Appointment ID not available');
      return;
    }

    loaderController.showLoader();
    try {
      final response = await appointmentCtrl.getAppointment(
        appointmentId: details!.id!,
      );
      loaderController.hideLoader();

      if (response?.success == true && response?.data != null) {
        final data = response!.data!;
        final branch = appointment.branch?.isNotEmpty == true
            ? appointment.branch!.first
            : null;
        final doctor = appointment.doctor
            ?.firstWhere(
              (doc) => doc != null && (doc.fullName ?? '').trim().isNotEmpty,
              orElse: () => null,
            )
            ?.fullName;

        final hospitalName =
            data.branch?.clinicName ?? branch?.clinicName ?? 'Unknown Clinic';
        final address =
            data.branch?.clinicLocation ??
            branch?.clinicLocation ??
            branch?.address?.toString() ??
            '-';
        final appointmentId = data.appointmentId ?? '-';
        final appointmentDate =
            data.appointmentDate?.toString().split(' ')[0] ?? '-';
        final appointmentTime = data.appointmentTimeSlot ?? '-';
        final doctorName = data.doctor?.fullName != null
            ? 'Dr. ${data.doctor!.fullName}'
            : (doctor != null ? 'Dr. $doctor' : 'Hospital appointment');

        List<String> chiefComplaintsList = [];
        if (data.chiefComplaints != null && data.chiefComplaints!.isNotEmpty) {
          for (var complaint in data.chiefComplaints!) {
            if (complaint is Map) {
              final name = complaint['chief_name'] ?? complaint['name'];
              if (name != null) {
                chiefComplaintsList.add(name.toString());
              }
            } else if (complaint is String) {
              chiefComplaintsList.add(complaint);
            }
          }
        }

        List<String> medicalHistoryList = [];
        if (data.medicalHistory != null && data.medicalHistory!.isNotEmpty) {
          for (var history in data.medicalHistory!) {
            if (history.name != null && history.name!.isNotEmpty) {
              medicalHistoryList.add(history.name!);
            }
          }
        }

        final otherChiefComplaints = data.otherChiefComplaints
            ?.toString()
            .trim();
        final otherMedicalHistory = data.otherMedicalHistory?.toString().trim();

        if (!context.mounted) return;

        AppointmentDetailsPopup.show(
          context: context,
          appointmentId: appointmentId,
          status: status,
          statusColor: statusColor,
          statusTextColor: statusTextColor,
          doctorName: doctorName,
          hospitalName: hospitalName,
          address: address,
          date: appointmentDate,
          time: convertTimeSlotTo12Hour(appointmentTime),
          patientName: data.user?.fullName,
          patientPhone: data.user?.phoneNumber,
          patientType: data.patientType,
          patientEmail: data.user?.email,
          appointmentType: data.appointmentType,
          chiefComplaints: chiefComplaintsList.isNotEmpty
              ? chiefComplaintsList
              : null,
          medicalHistory: medicalHistoryList.isNotEmpty
              ? medicalHistoryList
              : null,
          otherChiefComplaints: otherChiefComplaints?.isNotEmpty == true
              ? otherChiefComplaints
              : null,
          otherMedicalHistory: otherMedicalHistory?.isNotEmpty == true
              ? otherMedicalHistory
              : null,
        );
      } else {
        warningToast(
          message: response?.message ?? 'Failed to load appointment details',
        );
      }
    } catch (e) {
      loaderController.hideLoader();
      warningToast(message: 'Error loading appointment: $e');
    }
  }

  void _handleReschedule(BuildContext context, AppointmentDetails? details) {
    if (details?.id == null) {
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
            appointmentId: details!.id!,
          );
          loaderController.hideLoader();
          if (response?.success == true && response?.data != null) {
            int? branchId;
            if (details.branchId != null) {
              branchId = int.tryParse(details.branchId.toString());
            }
            if (branchId == null && response!.data?.branch != null) {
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
                appointmentData: response!.data,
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

  void _handleCancel(BuildContext context, AppointmentDetails? details) {
    if (details?.id == null) {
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
            appointmentId: details!.id!,
          );
          loaderController.hideLoader();

          if (response?.success == true) {
            appointmentCtrl.getAllAppointments(reset: true);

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
