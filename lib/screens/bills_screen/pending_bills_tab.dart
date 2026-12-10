import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';

class PendingBillsTab extends StatelessWidget {
  const PendingBillsTab({super.key});

  @override
  Widget build(BuildContext context) {
    const totalPending = 16596.00;
    const pendingCount = 1;

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total Pending Amount',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '₹ ${totalPending.toStringAsFixed(2)}',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.bottombarfocused,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$pendingCount pending bills',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Row(
            children: [
              Text(
                'Hospitals:',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'All',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.grey.shade600,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: const [
              _PendingBillCard(
                billId: 'BILLID-VF9X3PV',
                status: 'Pending',
                appointmentId: 'APP-2522-9854',
                clinicName: 'Hi-tech clinic, Hitech city',
                date: '01-Oct-2025',
                amount: 3400.00,
                discount: 0.00,
                paidAmount: 0.00,
                dueAmount: 3400.00,
              ),
              SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }
}

class _PendingBillCard extends StatefulWidget {
  final String billId;
  final String status;
  final String appointmentId;
  final String clinicName;
  final String date;
  final double amount;
  final double discount;
  final double paidAmount;
  final double dueAmount;

  const _PendingBillCard({
    required this.billId,
    required this.status,
    required this.appointmentId,
    required this.clinicName,
    required this.date,
    required this.amount,
    required this.discount,
    required this.paidAmount,
    required this.dueAmount,
  });

  @override
  State<_PendingBillCard> createState() => _PendingBillCardState();
}

class _PendingBillCardState extends State<_PendingBillCard> {
  OverlayEntry? _overlayEntry;

  Color _getStatusColor() {
    switch (widget.status) {
      case 'Paid':
        return Colors.green.shade300;
      case 'Partial':
        return Colors.yellow.shade300;
      case 'Pending':
        return Colors.orange.shade300;
      default:
        return Colors.grey.shade300;
    }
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
            top: buttonPosition.dy + 20,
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
                      _DropdownMenuItem(
                        icon: Icons.visibility,
                        title: 'View',
                        onTap: () {
                          _hideDropdownMenu();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => _PaymentTransactionScreen(
                                paymentId: '5114921661865',
                                amount: '₹55.00',
                                method: 'debit_card',
                                paidAt: '22 Oct 2025, 05:48 pm',
                              ),
                            ),
                          );
                        },
                      ),
                      _DropdownMenuItem(
                        icon: Icons.description,
                        title: 'Detailed view',
                        onTap: () {
                          _hideDropdownMenu();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => _BillDetailsScreen(
                                billId: widget.billId,
                                appointmentId: widget.appointmentId,
                                clinicName: widget.clinicName,
                                doctorName: 'Dr. Stone',
                                date: widget.date,
                                amount: widget.amount,
                                discount: widget.discount,
                                paidAmount: widget.paidAmount,
                                dueAmount: widget.dueAmount,
                                billItems: ['Treatment name'],
                              ),
                            ),
                          );
                        },
                      ),
                      _DropdownMenuItem(
                        icon: Icons.print,
                        title: 'Print',
                        onTap: () {
                          _hideDropdownMenu();
                        },
                      ),
                      _DropdownMenuItem(
                        icon: Icons.email,
                        title: 'Email',
                        onTap: () {
                          _hideDropdownMenu();
                        },
                      ),
                      _DropdownMenuItem(
                        icon: Icons.download,
                        title: 'Download',
                        onTap: () {
                          _hideDropdownMenu();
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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (_overlayEntry != null) {
          _hideDropdownMenu();
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.billId,
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        widget.status,
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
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
                          padding: EdgeInsets.all(8.0),
                          child: Icon(Icons.more_vert, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            _DetailRow(label: 'Appointment ID:', value: widget.appointmentId),
            const SizedBox(height: 8),
            _DetailRow(label: 'Clinic Name:', value: widget.clinicName),
            const SizedBox(height: 8),
            _DetailRow(label: 'Date:', value: widget.date),
            const SizedBox(height: 12),

            _DetailRow(
              label: 'Amount:',
              value: '₹ ${widget.amount.toStringAsFixed(2)}',
            ),
            const SizedBox(height: 8),
            _DetailRow(
              label: 'Discount:',
              value: '-₹ ${widget.discount.toStringAsFixed(2)}',
              valueColor: Colors.red,
            ),
            const SizedBox(height: 8),
            _DetailRow(
              label: 'Total amount:',
              value: '₹ ${widget.amount.toStringAsFixed(2)}',
              valueColor: Colors.black87,
              valueWeight: FontWeight.w600,
            ),
            const SizedBox(height: 8),
            _DetailRow(
              label: 'Paid amount:',
              value: '₹ ${widget.paidAmount.toStringAsFixed(2)}',
            ),
            const SizedBox(height: 8),
            _DetailRow(
              label: 'Due:',
              value: '₹ ${widget.dueAmount.toStringAsFixed(2)}',
              valueColor: Colors.red,
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(
                  Icons.account_balance_wallet,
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
                    borderRadius: BorderRadius.circular(8),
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
  final Color valueColor;
  final FontWeight valueWeight;

  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor = Colors.black87,
    this.valueWeight = FontWeight.normal,
  });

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
              fontWeight: valueWeight,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _DropdownMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _DropdownMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.black87),
            const SizedBox(width: 12),
            Text(
              title,
              style: AppTextStyles.roboto.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.normal,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentTransactionScreen extends StatelessWidget {
  final String paymentId;
  final String amount;
  final String method;
  final String paidAt;

  const _PaymentTransactionScreen({
    required this.paymentId,
    required this.amount,
    required this.method,
    required this.paidAt,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Payment Transaction',
          style: AppTextStyles.roboto.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Payment Transaction',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert, size: 24),
                  onPressed: () {},
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _PaymentDetailRow(label: 'Payment ID :', value: paymentId),
            const SizedBox(height: 16),
            _PaymentDetailRow(
              label: 'Amount :',
              value: amount,
              valueColor: Colors.green,
            ),
            const SizedBox(height: 16),
            _PaymentDetailRow(label: 'Method :', value: method),
            const SizedBox(height: 16),
            _PaymentDetailRow(label: 'Paid at :', value: paidAt),
          ],
        ),
      ),
    );
  }
}

class _PaymentDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _PaymentDetailRow({
    required this.label,
    required this.value,
    this.valueColor = Colors.black87,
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
            fontWeight: FontWeight.normal,
            color: Colors.black87,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.roboto.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _BillDetailsScreen extends StatelessWidget {
  final String billId;
  final String appointmentId;
  final String clinicName;
  final String doctorName;
  final String date;
  final double amount;
  final double discount;
  final double paidAmount;
  final double dueAmount;
  final List<String> billItems;

  const _BillDetailsScreen({
    required this.billId,
    required this.appointmentId,
    required this.clinicName,
    required this.doctorName,
    required this.date,
    required this.amount,
    required this.discount,
    required this.paidAmount,
    required this.dueAmount,
    required this.billItems,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Bill Details',
          style: AppTextStyles.roboto.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: const Color(0xFFF5F5F5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '#$billId',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    date,
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    billId,
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _BillDetailRow(
                    label: 'Appointment ID :',
                    value: appointmentId,
                  ),
                  const SizedBox(height: 12),
                  _BillDetailRow(label: 'Clinic Name :', value: clinicName),
                  const SizedBox(height: 12),
                  _BillDetailRow(label: 'Doctor :', value: doctorName),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: _AmountBox(
                          label: 'AMOUNT',
                          value: '₹ ${amount.toStringAsFixed(2)}',
                          color: const Color(0xFFE3F2FD),
                          textColor: Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _AmountBox(
                          label: 'DISCOUNT',
                          value: '-₹ ${discount.toStringAsFixed(2)}',
                          color: const Color(0xFFFFEBEE),
                          textColor: Colors.red,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _AmountBox(
                          label: 'TOTAL AMOUNT',
                          value: '₹ ${amount.toStringAsFixed(2)}',
                          color: const Color(0xFFE3F2FD),
                          textColor: Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _AmountBox(
                          label: 'PAID AMOUNT',
                          value: '₹ ${paidAmount.toStringAsFixed(2)}',
                          color: const Color(0xFFE3F2FD),
                          textColor: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _AmountBox(
                    label: 'DUE AMOUNT',
                    value: '₹ ${dueAmount.toStringAsFixed(2)}',
                    color: const Color(0xFFFFF9C4),
                    textColor: Colors.green,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Bill Items',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...billItems.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _BillItemRow(item: item),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BillDetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _BillDetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.roboto.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.normal,
            color: Colors.black87,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.roboto.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}

class _AmountBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color textColor;

  const _AmountBox({
    required this.label,
    required this.value,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.roboto.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.roboto.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _BillItemRow extends StatelessWidget {
  final String item;

  const _BillItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Treatment :',
          style: AppTextStyles.roboto.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            item,
            style: AppTextStyles.roboto.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.normal,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}
