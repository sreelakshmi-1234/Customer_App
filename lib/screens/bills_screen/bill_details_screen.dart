import 'package:atidi_patient/models/bills_model/detailed_bill_view_response.dart';
import 'package:atidi_patient/screens/bills_screen/bills_controller.dart';
import 'package:atidi_patient/utils/assets.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:atidi_patient/widgets/loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BillItem {
  final String treatment;
  final String? treatmentName;
  final double amount;
  final String status;
  final String? treatmentStatus;

  BillItem({
    required this.treatment,
    this.treatmentName,
    required this.amount,
    required this.status,
    this.treatmentStatus,
  });
}

class BillDetailsScreen extends StatefulWidget {
  final int billId;

  const BillDetailsScreen({super.key, required this.billId});

  @override
  State<BillDetailsScreen> createState() => _BillDetailsScreenState();
}

class _BillDetailsScreenState extends State<BillDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      billsCtrl.getDetailedBillView(widget.billId);
    });
  }

  String _formatBillDate(DateTime date) {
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
    return '${date.day}-${months[date.month - 1]}-${date.year}';
  }

  double _parseAmount(String? amount) {
    if (amount == null || amount.isEmpty) return 0.0;
    try {
      return double.parse(amount);
    } catch (e) {
      return 0.0;
    }
  }

  List<BillItem> _convertItemsToBillItems(List<BillItemModel>? items) {
    if (items == null || items.isEmpty) return [];
    return items.map((item) {
      return BillItem(
        treatment: item.medicationName ?? item.treatmentName ?? '-',
        treatmentName: item.treatmentName,
        amount: _parseAmount(item.amount),
        status: item.status ?? item.treatmentStatus ?? '-',
        treatmentStatus: item.treatmentStatus,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 2,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
        title: Text(
          'Bill Details',
          style: AppTextStyles.roboto.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Obx(() {
        if (billsCtrl.isLoadingDetailedBill.value) {
          return const Center(child: LoaderWidget());
        }
        return _BillDetailsContent(
          billId: widget.billId,
          formatBillDate: _formatBillDate,
          convertItemsToBillItems: _convertItemsToBillItems,
          parseAmount: _parseAmount,
        );
      }),
    );
  }
}

class _BillDetailsContent extends StatelessWidget {
  final int billId;
  final String Function(DateTime) formatBillDate;
  final List<BillItem> Function(List<BillItemModel>?) convertItemsToBillItems;
  final double Function(String?) parseAmount;

  const _BillDetailsContent({
    required this.billId,
    required this.formatBillDate,
    required this.convertItemsToBillItems,
    required this.parseAmount,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BillsController>(
      builder: (controller) {
        final response = billsCtrl.detailedBillResponse.value;
        if (response == null ||
            response.bills == null ||
            response.bills!.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  'Failed to load bill details',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          );
        }

        final detailedBill = response.bills!.first;
        return RepaintBoundary(
          child: _BillContent(
            detailedBill: detailedBill,
            billId: billId,
            formatBillDate: formatBillDate,
            convertItemsToBillItems: convertItemsToBillItems,
            parseAmount: parseAmount,
          ),
        );
      },
    );
  }
}

class _BillContent extends StatelessWidget {
  final DetailedBill detailedBill;
  final int billId;
  final String Function(DateTime) formatBillDate;
  final List<BillItem> Function(List<BillItemModel>?) convertItemsToBillItems;
  final double Function(String?) parseAmount;

  const _BillContent({
    required this.detailedBill,
    required this.billId,
    required this.formatBillDate,
    required this.convertItemsToBillItems,
    required this.parseAmount,
  });

  Widget _buildAmountRowWhite(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.roboto.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
        Text(
          value,
          style: AppTextStyles.roboto.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final billDate = detailedBill.createdAt != null
        ? formatBillDate(detailedBill.createdAt!)
        : '-';
    final billItems = convertItemsToBillItems(detailedBill.items);
    final discount = parseAmount(detailedBill.discount);
    final totalAmount = parseAmount(detailedBill.amount);
    final paidAmount = parseAmount(detailedBill.paidAmount);
    final dueAmount = parseAmount(detailedBill.dueAmount);
    final discountText = '-₹ ${discount.toStringAsFixed(2)}';
    final totalAmountText = '₹ ${totalAmount.toStringAsFixed(1)}';
    final paidAmountText = '₹ ${paidAmount.toStringAsFixed(1)}';
    final dueAmountText = '₹ ${dueAmount.toStringAsFixed(1)}';
    final amountAfterDiscount = detailedBill.totalAmount ?? 0;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RepaintBoundary(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    detailedBill.billId ?? billId.toString(),
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            'ID :',
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            detailedBill.appointmentId ?? '-',
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 13,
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
                            billDate,
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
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
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Amount',
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          totalAmountText,
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),

                        if (discount == 0) ...[
                          _buildAmountRowWhite('Paid Amount:', paidAmountText),
                          const SizedBox(height: 12),
                          _buildAmountRowWhite('Due Amount:', dueAmountText),
                        ] else ...[
                          _buildAmountRowWhite('Discount:', discountText),
                          const SizedBox(height: 12),
                          _buildAmountRowWhite(
                            'Amount After Discount:',
                            amountAfterDiscount.toString(),
                          ),
                          const SizedBox(height: 12),
                          _buildAmountRowWhite('Paid Amount:', paidAmountText),
                          const SizedBox(height: 12),
                          _buildAmountRowWhite('Due Amount:', dueAmountText),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                  Divider(height: 1, thickness: 0.5, color: AppColors.border),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Image.asset(
                        AppImages.medicalHospital,
                        width: 18,
                        height: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          detailedBill.clinicName ?? '-',
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Image.asset(
                        AppImages.stethoscope,
                        width: 18,
                        height: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          detailedBill.doctorName ?? '-',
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
            ),
          ),

          RepaintBoundary(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bill Items',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (billItems.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Text(
                          'No items found',
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    )
                  else
                    ...billItems.asMap().entries.map((entry) {
                      final isLast = entry.key == billItems.length - 1;
                      final treatment = detailedBill.itemType == 'treatment'
                          ? (entry.value.treatmentName ?? entry.value.treatment)
                          : entry.value.treatment;
                      final status = detailedBill.itemType == 'treatment'
                          ? (entry.value.treatmentStatus ?? entry.value.status)
                          : entry.value.status;

                      return RepaintBoundary(
                        key: ValueKey('${entry.key}_${entry.value.treatment}'),
                        child: _BillItemRow(
                          treatment: treatment,
                          amount: entry.value.amount,
                          status: status,
                          showDivider: !isLast,
                          itemType: detailedBill.itemType ?? 'treatment',
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BillItemRow extends StatelessWidget {
  final String treatment;
  final double amount;
  final String status;
  final bool showDivider;
  final String itemType;
  const _BillItemRow({
    required this.treatment,
    required this.amount,
    required this.status,
    this.showDivider = true,
    required this.itemType,
  });

  Color _getStatusColor(String status) {
    final lowerStatus = status.toLowerCase();
    if (lowerStatus == 'paid' || lowerStatus == 'completed') {
      return AppColors.success;
    } else if (lowerStatus == 'unpaid' || lowerStatus == 'pending') {
      return const Color(0xFFE53935);
    }
    return AppColors.textSecondary;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                  children: [
                    TextSpan(
                      text: itemType == 'treatment'
                          ? 'Treatment : '
                          : 'Medication : ',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextSpan(
                      text: treatment,
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Text(
              '₹ ${amount.toStringAsFixed(0)}',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: _getStatusColor(status),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),

        if (showDivider) ...[
          const SizedBox(height: 14),
          Divider(height: 1, thickness: 0.5, color: AppColors.border),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}
