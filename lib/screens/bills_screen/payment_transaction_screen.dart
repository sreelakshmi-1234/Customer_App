import 'package:atidi_patient/models/home_model/recent_payment_response.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/toast_utils.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PaymentTransactionScreen extends StatefulWidget {
  final int? billId;

  const PaymentTransactionScreen({super.key, required this.billId});

  @override
  State<PaymentTransactionScreen> createState() =>
      _PaymentTransactionScreenState();
}

class _PaymentTransactionScreenState extends State<PaymentTransactionScreen> {
  final Map<int, OverlayEntry?> _paymentOverlays = {};

  @override
  void initState() {
    super.initState();

    if (widget.billId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        homeCtrl.getRecentPayments(billId: widget.billId);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 3,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Bill Transactions',
          style: AppTextStyles.roboto.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Obx(() {
        List<Payment> payments = [];
        if (widget.billId != null && homeCtrl.billPayments.value != null) {
          payments = homeCtrl.billPayments.value!
              .where((p) => p.billId == widget.billId)
              .toList();
        }

        return Padding(
          padding: const EdgeInsets.all(16),
          child: payments.isEmpty
              ? Center(
                  child: Text(
                    'No payment details available',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                )
              : ListView.separated(
                  itemCount: payments.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 15),
                  itemBuilder: (context, index) {
                    return _buildPaymentCard(
                      context,
                      payments[index],
                      index + 1,
                    );
                  },
                ),
        );
      }),
    );
  }

  Widget _buildPaymentCard(
    BuildContext context,
    Payment payment,
    int serialNumber,
  ) {
    final paymentMethod = _getPaymentMethodDisplay(payment.paymentGroup);
    final paymentMethodIcon = _getPaymentMethodIcon(payment.paymentGroup);
    final formattedDate = _formatPaymentDate(payment.paymentCapturedTime);
    final amount = payment.amount ?? '0';
    final paymentId = payment.paymentId ?? '';
    final transactionTitle = _getTransactionTitle(payment, serialNumber);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  transactionTitle,
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ),
              Text(
                '₹${_formatAmount(amount)}',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: payment.paymentStatus == 'captured'
                      ? AppColors.success
                      : AppColors.error,
                ),
              ),
              if (payment.paymentStatus == 'captured') ...[
                const SizedBox(width: 8),
                Builder(
                  builder: (context) => GestureDetector(
                    onTap: () {
                      final RenderBox renderBox =
                          context.findRenderObject() as RenderBox;
                      final position = renderBox.localToGlobal(
                        Offset(renderBox.size.width, 0),
                      );
                      _showPaymentDropdownMenu(context, position, payment);
                    },
                    child: const Icon(
                      Icons.more_vert,
                      size: 20,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (paymentId.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'Payment ID :',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  ' $paymentId',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    paymentMethodIcon,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    paymentMethod,
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    formattedDate,
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  String _getTransactionTitle(Payment payment, int serialNumber) {
    return 'Payment $serialNumber';
  }

  String _getPaymentMethodDisplay(String? paymentGroup) {
    if (paymentGroup == null) return '-';
    switch (paymentGroup.toLowerCase()) {
      case 'upi':
        return 'UPI';
      case 'card':
        return 'Card';
      case 'debit_card':
        return 'Debit Card';
      case 'credit_card':
        return 'Credit Card';
      case 'cash':
        return 'Cash';
      case 'netbanking':
        return 'Net Banking';
      default:
        return paymentGroup
            .split('_')
            .map(
              (word) => word.isEmpty
                  ? ''
                  : word[0].toUpperCase() + word.substring(1).toLowerCase(),
            )
            .join(' ');
    }
  }

  IconData _getPaymentMethodIcon(String? paymentGroup) {
    if (paymentGroup == null) return Icons.payment;
    switch (paymentGroup.toLowerCase()) {
      case 'upi':
        return Icons.account_balance_wallet_outlined;
      case 'card':
      case 'debit_card':
      case 'credit_card':
        return Icons.credit_card;
      case 'cash':
        return Icons.money;
      case 'netbanking':
        return Icons.account_balance;
      default:
        return Icons.payment;
    }
  }

  String _formatPaymentDate(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.isEmpty) {
      return '-';
    }

    try {
      DateTime dateTime;
      if (dateTimeString.contains('T')) {
        dateTime = DateTime.parse(dateTimeString);
      } else {
        dateTime = DateTime.parse(dateTimeString);
      }

      const monthNames = [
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

      final day = dateTime.day;
      final month = monthNames[dateTime.month - 1];
      final year = dateTime.year;

      final hour = dateTime.hour;
      final minute = dateTime.minute;
      final period = hour >= 12 ? 'PM' : 'AM';
      final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
      final displayMinute = minute.toString().padLeft(2, '0');

      return '$day $month $year · $displayHour:$displayMinute $period';
    } catch (e) {
      return dateTimeString;
    }
  }

  String _formatAmount(String amount) {
    try {
      final numAmount = double.tryParse(amount);
      if (numAmount == null) return amount;
      if (numAmount >= 1000) {
        return numAmount
            .toStringAsFixed(0)
            .replaceAllMapped(
              RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
              (Match m) => '${m[1]},',
            );
      }
      return numAmount.toStringAsFixed(0);
    } catch (e) {
      return amount;
    }
  }

  void _showPaymentDropdownMenu(
    BuildContext context,
    Offset buttonPosition,
    Payment payment,
  ) {
    final paymentId = payment.billItemPaymentId ?? 0;
    _hidePaymentDropdownMenu(paymentId);
    _paymentOverlays[paymentId] = _createPaymentOverlayEntry(
      buttonPosition,
      payment,
    );
    Overlay.of(context).insert(_paymentOverlays[paymentId]!);
  }

  void _hidePaymentDropdownMenu(int paymentId) {
    _paymentOverlays[paymentId]?.remove();
    _paymentOverlays[paymentId] = null;
  }

  void _hideAllPaymentDropdownMenus() {
    for (var entry in _paymentOverlays.values) {
      entry?.remove();
    }
    _paymentOverlays.clear();
  }

  OverlayEntry _createPaymentOverlayEntry(
    Offset buttonPosition,
    Payment payment,
  ) {
    final paymentId = payment.billItemPaymentId ?? 0;
    return OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: () => _hidePaymentDropdownMenu(paymentId),
              child: Container(color: Colors.transparent),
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
                      Obx(() {
                        final billId = widget.billId;
                        final isDownloading =
                            billId != null &&
                            (billsCtrl.downloadingBills[billId] ?? false);
                        return _DropdownMenuItem(
                          icon: Icons.file_download_outlined,
                          title: 'Download',
                          onTap: () {
                            _hidePaymentDropdownMenu(paymentId);
                            _handleDownloadForPayment(context, payment);
                          },
                          isLoading: isDownloading,
                        );
                      }),
                      _DropdownMenuItem(
                        icon: Icons.email_outlined,
                        title: 'Email',
                        onTap: () {
                          _hidePaymentDropdownMenu(paymentId);
                          _showEmailDialogForPayment(context, payment);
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
    );
  }

  void _showEmailDialogForPayment(BuildContext context, Payment payment) {
    final TextEditingController emailController = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Email Invoice',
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
                            warningToast(
                              message: 'Please enter an email address',
                            );
                            return;
                          }
                          if (!GetUtils.isEmail(email)) {
                            warningToast(
                              message: 'Please enter a valid email address',
                            );
                            return;
                          }
                          Navigator.of(dialogContext).pop();
                          await _handleEmailForPayment(context, payment, email);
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
        );
      },
    );
  }

  Future<void> _handleEmailForPayment(
    BuildContext context,
    Payment payment,
    String email,
  ) async {
    final billId = widget.billId;
    final paymentId = payment.id;

    if (billId == null || paymentId == null) {
      warningToast(message: 'Invalid bill ID or payment ID');
      return;
    }

    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    final response = await billsCtrl.previewInvoice(
      billId: billId,
      paymentId: paymentId,
      type: 'email',
      email: email,
    );

    Get.back();

    if (response != null && response['success'] == true) {
      successToast(
        message: response['message']?.toString() ?? 'Invoice sent successfully',
      );
    } else {
      successToast(
        message:
            response?['message']?.toString() ??
            'Failed to send invoice via email',
      );
    }
  }

  Future<void> _handleDownloadForPayment(
    BuildContext context,
    Payment payment,
  ) async {
    final billId = widget.billId;
    final paymentId = payment.id;

    if (billId == null || paymentId == null) {
      warningToast(message: 'Invalid bill ID or payment ID');
      return;
    }

    try {
      final success = await billsCtrl.previewInvoiceDownload(
        billId: billId,
        paymentId: paymentId,
      );

      if (success) {
        successToast(message: 'Invoice downloaded successfully');
      } else {
        warningToast(message: 'Failed to download invoice');
      }
    } catch (e) {
      warningToast(message: 'Error downloading invoice: $e');
    }
  }

  @override
  void dispose() {
    _hideAllPaymentDropdownMenus();
    super.dispose();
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
