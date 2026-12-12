import 'package:atidi_patient/models/bills_model/bills_response.dart';
import 'package:atidi_patient/models/bills_model/payment_response.dart';
import 'package:atidi_patient/screens/bills_screen/bill_details_screen.dart';
import 'package:atidi_patient/screens/bills_screen/payment_transaction_screen.dart';
import 'package:atidi_patient/utils/assets.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/toast_utils.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfsession/cfsession.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpayment/cfwebcheckoutpayment.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpaymentgateway/cfpaymentgatewayservice.dart';
import 'package:flutter_cashfree_pg_sdk/api/cferrorresponse/cferrorresponse.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfenums.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfexceptions.dart';
import 'package:get/get.dart';

class AllBillsTab extends StatefulWidget {
  const AllBillsTab({super.key});

  @override
  State<AllBillsTab> createState() => _AllBillsTabState();
}

class _AllBillsTabState extends State<AllBillsTab> {
  final Rxn<String> _selectedHospital = Rxn<String>();
  OverlayEntry? _filterOverlayEntry;
  RxBool allFilter = true.obs;
  RxBool paidFilter = false.obs;
  RxBool unpaidFilter = false.obs;
  RxBool partialFilter = false.obs;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      billsCtrl.getAllBills();
      billsCtrl.getClinics();
    });
  }

  List<Bill> _filterBills(List<Bill> bills) {
    List<Bill> filtered = bills;

    if (_selectedHospital.value != null && _selectedHospital.value != 'All') {
      filtered = filtered
          .where((bill) => bill.clinicName == _selectedHospital.value)
          .toList();
    }

    if (!allFilter.value &&
        (paidFilter.value || unpaidFilter.value || partialFilter.value)) {
      filtered = filtered.where((bill) {
        final status = bill.status?.toLowerCase() ?? '';
        if (paidFilter.value && status == 'paid') return true;
        if (unpaidFilter.value && (status == 'unpaid' || status == 'pending')) {
          return true;
        }
        if (partialFilter.value && status == 'partial') return true;
        return false;
      }).toList();
    }

    return filtered;
  }

  int get _pendingBillsCount {
    return billsCtrl.billsResponse.value?.pendingBillsCount ?? 0;
  }

  void _showFilterMenu(BuildContext context, Offset buttonPosition) {
    _filterOverlayEntry = _createFilterOverlayEntry(buttonPosition);
    Overlay.of(context).insert(_filterOverlayEntry!);
  }

  void _hideFilterMenu() {
    _filterOverlayEntry?.remove();
    _filterOverlayEntry = null;
  }

  OverlayEntry _createFilterOverlayEntry(Offset buttonPosition) {
    return OverlayEntry(
      builder: (context) => Obx(
        () => Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: _hideFilterMenu,
                child: Container(color: Colors.black.withOpacity(0.3)),
              ),
            ),

            Positioned(
              top: buttonPosition.dy + 10,
              right: 16,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    width: 200,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: IconButton(
                            tooltip: 'Close filters',
                            visualDensity: VisualDensity.compact,
                            onPressed: _hideFilterMenu,
                            icon: const Icon(Icons.close, size: 20),
                          ),
                        ),
                        _FilterMenuItem(
                          title: 'All',
                          isChecked: allFilter.value,
                          onChanged: (value) {
                            allFilter.value = value;
                            if (value) {
                              paidFilter.value = false;
                              unpaidFilter.value = false;
                              partialFilter.value = false;
                            }
                          },
                        ),
                        _FilterMenuItem(
                          title: 'Paid',
                          isChecked: paidFilter.value,
                          onChanged: (value) {
                            paidFilter.value = value;
                            if (value) {
                              allFilter.value = false;
                              unpaidFilter.value = false;
                              partialFilter.value = false;
                            }
                          },
                        ),
                        _FilterMenuItem(
                          title: 'Unpaid',
                          isChecked: unpaidFilter.value,
                          onChanged: (value) {
                            unpaidFilter.value = value;
                            if (value) {
                              allFilter.value = false;
                              paidFilter.value = false;
                              partialFilter.value = false;
                            }
                          },
                        ),
                        _FilterMenuItem(
                          title: 'Partial',
                          isChecked: partialFilter.value,
                          onChanged: (value) {
                            partialFilter.value = value;
                            if (value) {
                              allFilter.value = false;
                              paidFilter.value = false;
                              unpaidFilter.value = false;
                            }
                          },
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
    );
  }

  @override
  void dispose() {
    _hideFilterMenu();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLoading = billsCtrl.isLoadingBills.value;
      final allBills = billsCtrl.billsResponse.value?.bills ?? [];

      if (isLoading) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(32.0),
            child: CircularProgressIndicator(),
          ),
        );
      }

      return Obx(() {
        final bills = _filterBills(allBills);
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Obx(() {
                        if (billsCtrl.isLoadingClinics.value) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.local_hospital_outlined,
                                  size: 18,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 10),
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Loading hospitals...',
                                  style: AppTextStyles.roboto.copyWith(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        final currentValue = _selectedHospital.value ?? 'All';
                        final hospitalOptions = [
                          'All',
                          ...billsCtrl.clinicsList
                              .map((c) => c.clinicName ?? '')
                              .where((name) => name.isNotEmpty),
                        ];

                        return Builder(
                          builder: (builderContext) => PopupMenuButton<String>(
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
                                      currentValue,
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
                          ),
                        );
                      }),
                    ),
                    const SizedBox(width: 5),
                    Builder(
                      builder: (context) => GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          final RenderBox renderBox =
                              context.findRenderObject() as RenderBox;
                          final position = renderBox.localToGlobal(Offset.zero);
                          _showFilterMenu(context, position);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Icon(
                            Icons.filter_list,
                            color: Colors.grey.shade600,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(13),
                padding: const EdgeInsets.only(
                  left: 15,
                  right: 15,
                  top: 15,
                  bottom: 18,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    stops: const [0.0, 0.85, 1.0],
                    colors: const [
                      Color(0xFF5B3DF5),
                      Color(0xFF7A36F0),
                      Color(0xFF7A36F0),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Pending Amount',
                                style: AppTextStyles.roboto.copyWith(
                                  fontSize: 14,
                                  color: AppColors.surface,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '₹ ${billsCtrl.billsResponse.value?.totalPendingAmount ?? 0}',
                                style: AppTextStyles.roboto.copyWith(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.surface,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$_pendingBillsCount bills',
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Divider(color: AppColors.border, thickness: 0.5),
                    const SizedBox(height: 5),
                    Text(
                      _pendingBillsCount > 0
                          ? 'Please clear pending bills.'
                          : 'No pending bills.',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 12,
                        color: AppColors.surface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              if (bills.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Text(
                    'No bills found',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                )
              else
                ListView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(13, 0, 13, 0),
                  children: bills.map((bill) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _BillCard(
                        bill: bill,
                        billId: bill.billId ?? '',
                        status: bill.status ?? '',
                        appointmentId: bill.appointmentId?.toString() ?? '',
                        clinicName: bill.clinicName?.toString() ?? '',
                        date: bill.createdAt?.toString() ?? '',
                        amount:
                            double.tryParse(bill.amount?.toString() ?? '') ?? 0,
                        discount:
                            double.tryParse(bill.discount?.toString() ?? '') ??
                            0,
                        discountType: bill.discountType ?? '',
                        totalAmount:
                            double.tryParse(
                              bill.totalAmount?.toString() ?? '',
                            ) ??
                            0,
                        paidAmount:
                            double.tryParse(
                              bill.paidAmount?.toString() ?? '',
                            ) ??
                            0,
                        dueAmount:
                            double.tryParse(bill.dueAmount?.toString() ?? '') ??
                            0,
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        );
      });
    });
  }
}

class _BillCard extends StatefulWidget {
  final Bill bill;
  final String billId;
  final String status;
  final String appointmentId;
  final String clinicName;
  final String date;
  final double amount;
  final double discount;
  final String discountType;
  final double totalAmount;
  final double paidAmount;
  final double dueAmount;

  const _BillCard({
    required this.bill,
    required this.billId,
    required this.status,
    required this.appointmentId,
    required this.clinicName,
    required this.date,
    required this.amount,
    required this.discount,
    required this.discountType,
    required this.totalAmount,
    required this.paidAmount,
    required this.dueAmount,
  });

  @override
  State<_BillCard> createState() => _BillCardState();
}

class _BillCardState extends State<_BillCard> {
  OverlayEntry? _overlayEntry;

  String _formatBillDate(String dateString) {
    try {
      final date = DateTime.tryParse(dateString);
      if (date == null) return dateString;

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
    } catch (e) {
      return dateString;
    }
  }

  Color _getStatusColor() {
    final status = widget.status.toLowerCase();
    switch (status) {
      case 'paid':
        return AppColors.success.withOpacity(0.2);
      case 'partial':
        return AppColors.warning.withOpacity(0.2);
      case 'pending':
        return AppColors.primary.withOpacity(0.2);
      case 'unpaid':
        return AppColors.error.withOpacity(0.2);
      default:
        return Colors.grey.shade300;
    }
  }

  Color _getStatusTextColor() {
    final status = widget.status.toLowerCase();
    switch (status) {
      case 'paid':
        return AppColors.success;
      case 'partial':
        return AppColors.warning;
      case 'pending':
        return AppColors.primary;
      case 'unpaid':
        return AppColors.error;
      default:
        return Colors.black87;
    }
  }

  String _capitalizeStatus(String status) {
    if (status.isEmpty) return status;
    return status[0].toUpperCase() + status.substring(1).toLowerCase();
  }

  void _showDropdownMenu(BuildContext context, Offset buttonPosition) {
    _overlayEntry = _createOverlayEntry(buttonPosition);
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _hideDropdownMenu() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _createOverlayEntry(Offset buttonPosition) {
    return OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: _hideDropdownMenu,
              child: Container(color: Colors.transparent),
            ),
          ),

          Positioned(
            top: buttonPosition.dy + 10,
            right: 13,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: 200,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _DropdownMenuItem(
                        icon: Icons.visibility_outlined,
                        title: 'View',
                        onTap: () {
                          _hideDropdownMenu();
                          Get.to(
                            () => PaymentTransactionScreen(
                              billId: widget.bill.id,
                            ),
                          );
                        },
                      ),
                      _DropdownMenuItem(
                        icon: Icons.description_outlined,
                        title: 'Detailed view',
                        onTap: () {
                          _hideDropdownMenu();
                          _showBillDetails(context);
                        },
                      ),

                      _DropdownMenuItem(
                        icon: Icons.email_outlined,
                        title: 'Email',
                        onTap: () {
                          _hideDropdownMenu();
                          _showEmailDialog(context);
                        },
                      ),
                      Obx(() {
                        final billId =
                            widget.bill.id ?? int.tryParse(widget.billId);
                        final isDownloading =
                            billId != null &&
                            (billsCtrl.downloadingBills[billId] ?? false);
                        return _DropdownMenuItem(
                          icon: Icons.file_download_outlined,
                          title: 'Download',
                          onTap: () {
                            _hideDropdownMenu();
                            _handleDownload(context);
                          },
                          isLoading: isDownloading,
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showPaymentModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _PaymentModal(
          totalAmount: widget.totalAmount,
          dueAmount: widget.dueAmount,
          billId: widget.bill.id ?? int.parse(widget.billId),
          clinicId: widget.bill.clinicId ?? 0,
          onPaymentInitialized: (PaymentResponse response) {
            _initializeCashfreePayment(context, response);
          },
        );
      },
    );
  }

  void _initializeCashfreePayment(
    BuildContext context,
    PaymentResponse paymentResponse,
  ) {
    final orderData = paymentResponse.orderData;

    if (orderData == null || orderData.paymentSessionId == null) {
      warningToast(message: "Payment session ID is null");
      return;
    }

    try {
      final cfPaymentGatewayService = CFPaymentGatewayService();

      cfPaymentGatewayService.setCallback(
        (String orderId) {
          _verifyPaymentStatus(context, orderId, paymentResponse);
        },
        (CFErrorResponse errorResponse, String orderId) {
          _handlePaymentError(context, errorResponse, orderId);
        },
      );

      final sessionId = orderData.paymentSessionId!;
      final orderId = orderData.orderId ?? '';

      final cfSession = CFSessionBuilder()
          .setEnvironment(CFEnvironment.PRODUCTION)
          .setOrderId(orderId)
          .setPaymentSessionId(sessionId)
          .build();

      final cfWebCheckout = CFWebCheckoutPaymentBuilder()
          .setSession(cfSession)
          .build();

      cfPaymentGatewayService.doPayment(cfWebCheckout);
    } on CFException catch (e) {
      print('Error initializing payment: ${e.message}');
      Get.snackbar(
        'Error',
        'Failed to initialize payment: ${e.message}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
    } catch (e) {
      print('Error initializing payment: $e');
      Get.snackbar(
        'Error',
        'Failed to initialize payment',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
    }
  }

  void _verifyPaymentStatus(
    BuildContext context,
    String orderId,
    PaymentResponse paymentResponse,
  ) async {
    final orderData = paymentResponse.orderData;

    if (orderData == null) {
      print(' Order data is null, cannot verify payment');
      return;
    }

    final cfOrderId = orderData.cfOrderId ?? orderId;
    final orderIdFromResponse = orderData.orderId ?? orderId;
    final amount = billsCtrl.currentPaymentAmount.value;

    final verifyResponse = await billsCtrl.verifyPayment(
      orderId: orderIdFromResponse,
      cfOrderId: cfOrderId,
      amount: amount,
      paymentType: 'online',
    );

    if (verifyResponse != null) {
      final success = verifyResponse['success'] ?? false;
      final status = verifyResponse['status']?.toString().toLowerCase() ?? '';
      final message = verifyResponse['message']?.toString() ?? '';

      if (success == true &&
          (status == 'paid' || status == 'success' || status.isEmpty)) {
        _handlePaymentStatus(
          context,
          'success',
          message.isNotEmpty ? message : 'Payment successful!',
        );
        billsCtrl.getAllBills();
      } else if (status == 'pending') {
        _handlePaymentStatus(
          context,
          'pending',
          message.isNotEmpty
              ? message
              : 'Payment is pending. Please wait for confirmation.',
        );
      } else if (status == 'user_dropped' || status == 'cancelled') {
        _handlePaymentStatus(
          context,
          'user_dropped',
          message.isNotEmpty ? message : 'Payment was cancelled by user.',
        );
      } else if (status == 'failed' || status == 'failure') {
        _handlePaymentStatus(
          context,
          'failed',
          message.isNotEmpty ? message : 'Payment failed. Please try again.',
        );
      } else {
        _handlePaymentStatus(
          context,
          status.isNotEmpty ? status : 'pending',
          message.isNotEmpty ? message : 'Payment status is being verified.',
        );
      }
    } else {
      print(' Verify payment API failed, refreshing bills');
      billsCtrl.getAllBills().then((_) {
        _handlePaymentStatus(
          context,
          'pending',
          'Payment status is being verified. Please check your bills.',
        );
      });
    }
  }

  void _handlePaymentError(
    BuildContext context,
    CFErrorResponse errorResponse,
    String orderId,
  ) {
    final errorMessage = errorResponse.getMessage() ?? 'Payment failed';
    final errorCode = errorResponse.getCode() ?? '';
    final errorStatus = errorResponse.getStatus() ?? '';
    final errorType = errorResponse.getType() ?? '';

    final normalizedStatus = errorStatus.toLowerCase();
    final normalizedType = errorType.toLowerCase();
    final normalizedMessage = errorMessage.toLowerCase();
    final normalizedCode = errorCode.toLowerCase();

    String statusMessage;
    String paymentStatus;

    if (normalizedType.contains('user') ||
        normalizedMessage.contains('cancelled') ||
        normalizedMessage.contains('dropped') ||
        normalizedCode.contains('user_dropped') ||
        normalizedCode.contains('cancelled')) {
      paymentStatus = 'user_dropped';
      statusMessage = 'Payment cancelled by user';
    } else if (normalizedStatus == 'pending' ||
        normalizedMessage.contains('pending') ||
        normalizedCode.contains('pending')) {
      paymentStatus = 'pending';
      statusMessage = 'Payment is pending. Please check your payment status.';
    } else if (normalizedStatus == 'failed' ||
        normalizedStatus == 'failure' ||
        normalizedType.contains('failed') ||
        normalizedCode.contains('failed') ||
        normalizedMessage.contains('failed')) {
      paymentStatus = 'failed';
      statusMessage = 'Payment failed: $errorMessage';
    } else {
      paymentStatus = 'failed';
      statusMessage = 'Payment failed: $errorMessage';
    }

    _handlePaymentStatus(context, paymentStatus, statusMessage);

    billsCtrl.getAllBills();
  }

  void _handlePaymentStatus(
    BuildContext context,
    String status,
    String? message,
  ) {
    String statusMessage;
    Color backgroundColor;
    Duration duration;

    switch (status.toLowerCase()) {
      case 'success':
      case 'paid':
        statusMessage = message ?? 'Payment successful!';
        backgroundColor = AppColors.success;
        duration = const Duration(seconds: 2);

        billsCtrl.getAllBills();
        break;

      case 'pending':
        statusMessage =
            message ?? 'Payment is pending. Please wait for confirmation.';
        backgroundColor = Colors.blue;
        duration = const Duration(seconds: 3);
        break;

      case 'user_dropped':
      case 'cancelled':
        statusMessage = message ?? 'Payment was cancelled by user.';
        backgroundColor = Colors.orange;
        duration = const Duration(seconds: 2);
        break;

      case 'failed':
      case 'failure':
        statusMessage = message ?? 'Payment failed. Please try again.';
        backgroundColor = AppColors.error;
        duration = const Duration(seconds: 3);
        break;

      default:
        statusMessage = message ?? 'Payment status: $status';
        backgroundColor = Colors.grey;
        duration = const Duration(seconds: 2);
    }

    Future.delayed(const Duration(milliseconds: 600), () {
      final ctx = Get.context;
      if (ctx != null) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: Text(
              statusMessage,
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: backgroundColor,
            duration: duration,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  void _showBillDetails(BuildContext context) {
    Get.to(
      () =>
          BillDetailsScreen(billId: widget.bill.id ?? int.parse(widget.billId)),
    );
  }

  void _showEmailDialog(BuildContext context) {
    final TextEditingController emailController = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: SizedBox(
            width: MediaQuery.of(dialogContext).size.width * 0.9,
            child: Container(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Email ',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Email Address',
                      hintText: 'Enter email address',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                          child: Text(
                            'Cancel',
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            final email = emailController.text.trim();
                            if (email.isEmpty) {
                              Get.snackbar(
                                'Error',
                                'Please enter an email address',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: AppColors.error,
                                colorText: Colors.white,
                              );
                              return;
                            }
                            if (!GetUtils.isEmail(email)) {
                              Get.snackbar(
                                'Error',
                                'Please enter a valid email address',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: AppColors.error,
                                colorText: Colors.white,
                              );
                              return;
                            }
                            Get.back();
                            await _handleEmail(context, email);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'Send',
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleEmail(BuildContext context, String email) async {
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );
    final billId = widget.bill.id ?? int.tryParse(widget.billId);
    if (billId == null) {
      Get.back();
      warningToast(message: 'Invalid bill ID');
      return;
    }
    final response = await billsCtrl.emailBill(billId, email);
    Get.back();
    if (response != null && response['success'] == true) {
      successToast(
        message: response['message']?.toString() ?? 'Bill sent successfully',
      );
    } else {
      warningToast(
        message:
            response?['message']?.toString() ?? 'Failed to send bill via email',
      );
    }
  }

  Future<void> _handleDownload(BuildContext context) async {
    final billId = widget.bill.id ?? int.tryParse(widget.billId);
    if (billId == null) {
      warningToast(message: 'Invalid bill ID');
      return;
    }
    if (!context.mounted) return;
    final navigator = Navigator.of(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (BuildContext dialogContext) {
        return const Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Center(child: CircularProgressIndicator()),
        );
      },
    );

    try {
      final success = await billsCtrl.downloadBill(billId);
      if (navigator.mounted) {
        navigator.pop();
      }
      if (success) {
        successToast(message: 'Bill downloaded successfully');
      } else {
        warningToast(message: 'Failed to download bill');
      }
    } catch (e) {
      if (navigator.mounted) {
        navigator.pop();
      }
      warningToast(message: 'Error downloading bill: $e');
    }
  }

  @override
  void dispose() {
    _hideDropdownMenu();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (_overlayEntry != null) {
          _hideDropdownMenu();
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.only(
          left: 14,
          right: 14,
          top: 14,
          bottom: 15,
        ),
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.billId,
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            'Appointment ID :',
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.appointmentId,
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        _capitalizeStatus(widget.status),
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _getStatusTextColor(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Builder(
                      builder: (context) => GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          final RenderBox renderBox =
                              context.findRenderObject() as RenderBox;
                          final position = renderBox.localToGlobal(Offset.zero);
                          _showDropdownMenu(context, position);
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(3),
                          child: Icon(Icons.more_vert, size: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Image.asset(
                  AppImages.medicalHospital,
                  width: 18,
                  height: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    widget.clinicName,
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  _formatBillDate(widget.date),
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            _DetailRow(
              label: 'Total Amount',
              value: '₹ ${widget.amount.toStringAsFixed(1)}',
            ),
            if (widget.discount > 0) ...[
              const SizedBox(height: 5),
              _DetailRow(
                label: 'Discount',
                value: widget.discountType == 'amount'
                    ? '₹ ${widget.discount.toStringAsFixed(1)}'
                    : '${widget.discount.toStringAsFixed(1)}%',
                valueColor: AppColors.textPrimary,
              ),
              const SizedBox(height: 5),
              _DetailRow(
                label: 'Amount After Discount',
                value: '₹ ${widget.totalAmount.toStringAsFixed(1)}',
              ),
            ],
            const SizedBox(height: 5),
            _DetailRow(
              label: 'Paid Amount',
              value: '₹ ${widget.paidAmount.toStringAsFixed(1)}',
              valueColor: AppColors.success,
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 10, right: 10),
              child: Divider(color: AppColors.border),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 10, right: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Due Amount',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    '₹ ${widget.dueAmount.toStringAsFixed(1)}',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.error,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            if (widget.dueAmount > 0)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    _showPaymentModal(context);
                  },
                  icon: const Icon(
                    Icons.payment_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                  label: const Text(
                    'Pay Now',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: AppTextStyles.roboto.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: AppTextStyles.roboto.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterMenuItem extends StatelessWidget {
  final String title;
  final bool isChecked;
  final ValueChanged<bool> onChanged;

  const _FilterMenuItem({
    required this.title,
    required this.isChecked,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!isChecked),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Row(
          children: [
            Checkbox(
              value: isChecked,
              onChanged: (value) => onChanged(value ?? false),
              activeColor: AppColors.primary,
              side: const BorderSide(color: AppColors.border, width: 1.5),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            const SizedBox(width: 5),
            Text(
              title,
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
  }
}

class _DropdownMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isLoading;

  const _DropdownMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isLoading ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            if (isLoading)
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.black87),
                ),
              )
            else
              Icon(icon, size: 20, color: Colors.black87),
            const SizedBox(width: 12),
            Text(
              title,
              style: AppTextStyles.roboto.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.normal,
                color: isLoading ? Colors.black54 : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentModal extends StatefulWidget {
  final double totalAmount;
  final double dueAmount;
  final int billId;
  final int clinicId;
  final Function(PaymentResponse)? onPaymentInitialized;

  const _PaymentModal({
    required this.totalAmount,
    required this.dueAmount,
    required this.billId,
    required this.clinicId,
    this.onPaymentInitialized,
  });

  @override
  State<_PaymentModal> createState() => _PaymentModalState();
}

class _PaymentModalState extends State<_PaymentModal> {
  late TextEditingController _partialAmountController;

  @override
  void initState() {
    super.initState();
    billsCtrl.initializePaymentModal(
      dueAmount: widget.dueAmount,
      totalAmount: widget.totalAmount,
    );
    _partialAmountController = TextEditingController(
      text: billsCtrl.partialAmount.value > 0
          ? billsCtrl.partialAmount.value.toStringAsFixed(2)
          : '',
    );
  }

  @override
  void dispose() {
    _partialAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.zero,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.95,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(15),
        child: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Make a Payment',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              InkWell(
                onTap: () => billsCtrl.selectPaymentType('full'),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: billsCtrl.selectedPaymentType.value == 'full'
                          ? AppColors.primary
                          : Colors.grey.shade300,
                      width: billsCtrl.selectedPaymentType.value == 'full'
                          ? 1
                          : 0.5,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Radio<String>(
                        value: 'full',
                        groupValue: billsCtrl.selectedPaymentType.value,
                        onChanged: (value) =>
                            billsCtrl.selectPaymentType(value ?? 'full'),
                        activeColor: AppColors.primary,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Full Payment (₹${widget.dueAmount.toStringAsFixed(1)})',
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 15),

              InkWell(
                onTap: () => billsCtrl.selectPaymentType('partial'),
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    border: Border.all(
                      color: billsCtrl.selectedPaymentType.value == 'partial'
                          ? AppColors.primary
                          : Colors.grey.shade300,
                      width: billsCtrl.selectedPaymentType.value == 'partial'
                          ? 1
                          : 0.5,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Radio<String>(
                            value: 'partial',
                            groupValue: billsCtrl.selectedPaymentType.value,
                            onChanged: (value) =>
                                billsCtrl.selectPaymentType(value ?? 'partial'),
                            activeColor: AppColors.primary,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Partial Payment',
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (billsCtrl.selectedPaymentType.value == 'partial') ...[
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () {},
                          child: Padding(
                            padding: const EdgeInsets.only(left: 20, right: 20),
                            child: TextField(
                              controller: _partialAmountController,
                              keyboardType: TextInputType.number,
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                              decoration: InputDecoration(
                                label: Text(
                                  'Enter Amount',
                                  style: AppTextStyles.roboto.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                hintText: '0.00',
                                prefixText: '₹ ',

                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 10,
                                ),
                              ),
                              onChanged: (value) {
                                final cleanedValue = value.replaceAll(
                                  RegExp(r'[^\d.]'),
                                  '',
                                );
                                if (cleanedValue.isEmpty ||
                                    cleanedValue == '.') {
                                  billsCtrl.partialAmount.value = 0.0;
                                  return;
                                }

                                final amount =
                                    double.tryParse(cleanedValue) ?? 0.0;
                                if (amount >= 2.0 &&
                                    amount <= widget.dueAmount) {
                                  billsCtrl.partialAmount.value = amount;
                                } else if (amount < 2.0) {
                                  billsCtrl.partialAmount.value = 0.0;
                                } else if (amount > widget.dueAmount) {
                                  billsCtrl.partialAmount.value =
                                      widget.dueAmount;
                                  _partialAmountController.text = widget
                                      .dueAmount
                                      .toStringAsFixed(1);
                                  _partialAmountController
                                      .selection = TextSelection.fromPosition(
                                    TextPosition(
                                      offset:
                                          _partialAmountController.text.length,
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.only(left: 40),
                          child: Text(
                            'Maximum: ₹${widget.dueAmount.toStringAsFixed(1)}',
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        billsCtrl.resetPaymentModal();
                        Navigator.of(context).pop();
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: Text(
                        'Cancel',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        if (billsCtrl.selectedPaymentType.value == 'partial') {
                          final controllerText = _partialAmountController.text
                              .trim();
                          final amountFromController =
                              double.tryParse(controllerText) ?? 0.0;

                          if (amountFromController < 2.0) {
                            warningToast(
                              message: 'Minimum payment amount is ₹2.00',
                            );
                            return;
                          }

                          if (amountFromController > widget.dueAmount) {
                            warningToast(
                              message:
                                  'Payment amount cannot exceed due amount of ₹${widget.dueAmount.toStringAsFixed(2)}',
                            );
                            return;
                          }
                          billsCtrl.partialAmount.value = amountFromController;
                        }

                        if (context.mounted) Navigator.of(context).pop();
                        final paymentAmount =
                            billsCtrl.selectedPaymentType.value == 'full'
                            ? widget.dueAmount
                            : billsCtrl.partialAmount.value;

                        print(
                          ' Payment Amount Selected: ₹${paymentAmount.toStringAsFixed(2)}',
                        );
                        print(
                          'Payment Type: ${billsCtrl.selectedPaymentType.value}',
                        );
                        print(
                          ' Partial Amount: ₹${billsCtrl.partialAmount.value.toStringAsFixed(2)}',
                        );
                        print(
                          ' Due Amount: ₹${widget.dueAmount.toStringAsFixed(2)}',
                        );
                        billsCtrl.resetPaymentModal();

                        Get.dialog(
                          const Center(child: CircularProgressIndicator()),
                          barrierDismissible: false,
                        );

                        final response = await billsCtrl.createOrderCashfree(
                          billId: widget.billId,
                          amount: paymentAmount,
                          clinicId: widget.clinicId,
                        );
                        Get.back();
                        if (response != null && response.success == true) {
                          widget.onPaymentInitialized?.call(response);
                        } else {
                          warningToast(
                            message: 'Failed to create payment order',
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Proceed to Pay',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
