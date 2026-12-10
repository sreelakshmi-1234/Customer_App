import 'package:atidi_patient/screens/appointments_screen/new_appointment_form_screen.dart';
import 'package:atidi_patient/screens/bills_screen/payment_transaction_screen.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:atidi_patient/utils/assets.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeCtrl.getNotifications();
    });
  }

  void _markAsRead(int? id) async {
    if (id == null) return;
    bool response = await homeCtrl.updateNotificationStatus(id);
    if (response) {
      homeCtrl.getNotifications();
    }
  }

  void _deleteNotification(int? id) async {
    if (id == null) return;
    await homeCtrl.deleteNotification(notificationId: id);
  }

  void _deleteAllNotifications() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(
            'Delete All Notifications',
            style: AppTextStyles.roboto.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
          content: Text(
            'Are you sure you want to delete all notifications?',
            style: AppTextStyles.roboto,
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: AppColors.textSecondary,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: AppTextStyles.roboto.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                GestureDetector(
                  onTap: () async {
                    await homeCtrl.deleteNotification();
                    Get.back();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Delete',
                      style: AppTextStyles.roboto.copyWith(
                        color: AppColors.surface,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 3,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
        leading: InkWell(
          onTap: () => Get.back(),
          child: Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        title: Text(
          'Notifications',
          style: AppTextStyles.roboto.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          Obx(
            () => (homeCtrl.notifications.value?.isNotEmpty ?? false)
                ? GestureDetector(
                    onTap: _deleteAllNotifications,
                    child: Container(
                      margin: const EdgeInsets.only(right: 20),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        border: Border.all(color: AppColors.error, width: 0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            AppImages.delete,
                            width: 16,
                            height: 16,
                            color: AppColors.surface,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Clear All',
                            style: AppTextStyles.roboto.copyWith(
                              color: AppColors.surface,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: Obx(() {
        final notificationsList = homeCtrl.notifications.value;
        final isEmpty = notificationsList == null || notificationsList.isEmpty;

        if (isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.notifications_none,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No notifications',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: notificationsList.length,
          itemBuilder: (context, index) {
            final notification = notificationsList[index];
            final isUnread = notification.viewStatus == 0;

            return GestureDetector(
              onTap: () async {
                if (isUnread) {
                  print("-------------Notification id: ${notification.id}");
                  _markAsRead(notification.id);
                }

                if (notification.type == "appointment") {
                  print(
                    "-------------Notification type id: ${notification.typeId}",
                  );
                  final appointmentResponse = await appointmentCtrl
                      .getAppointment(appointmentId: notification.typeId ?? 0);
                  if (appointmentResponse != null &&
                      appointmentResponse.data != null) {
                    final appointmentData = appointmentResponse.data!;
                    await Future.delayed(const Duration(milliseconds: 300));
                    Get.to(
                      () => NewAppointmentFormScreen(
                        branchId: appointmentData.branch?.id,
                        clinicId: appointmentData.branch?.clinicId != null
                            ? int.tryParse(
                                appointmentData.branch!.clinicId.toString(),
                              )
                            : null,
                        preSelectedDoctorId: appointmentData.doctor?.doctorId,
                        preSelectedDoctorName: appointmentData.doctor?.fullName,
                        appointmentData: appointmentData,
                      ),
                    );
                  }
                } else if (notification.type == "payments") {
                  final paymentResponse = await homeCtrl.getRecentPayments(
                    billId: notification.typeId,
                  );
                  if (paymentResponse != null &&
                      paymentResponse.payments != null) {
                    final paymentData = paymentResponse.payments![0];
                    await Future.delayed(const Duration(milliseconds: 300));
                    Get.to(
                      () =>
                          PaymentTransactionScreen(billId: paymentData.billId),
                    );
                  }
                }
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(
                  color: isUnread ? const Color(0xFFF0F7FF) : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: isUnread
                      ? Border.all(
                          color: AppColors.primary.withOpacity(0.2),
                          width: 0.5,
                        )
                      : null,
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05))],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notification.title ?? '',
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 15,
                                fontWeight: isUnread
                                    ? FontWeight.w600
                                    : FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              notification.body ?? '',
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              notification.createdAt ?? '',
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () => _deleteNotification(notification.id),
                        child: Image.asset(
                          AppImages.delete,
                          width: 16,
                          height: 16,
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
