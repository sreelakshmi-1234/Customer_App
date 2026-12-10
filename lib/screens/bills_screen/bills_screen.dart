import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';

import 'all_bills_tab.dart';

class BillsScreen extends StatelessWidget {
  const BillsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Padding(
        padding: const EdgeInsets.only(top: 60),
        child: const AllBillsTab(),
      ),
    );
  }
}
