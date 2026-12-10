import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';

import 'examinations_tab.dart';
import 'medications_tab.dart';
import 'reports_sub_tab.dart';
import 'treatments_tab.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedTabIndex = 0;

  final List<String> _tabs = [
    'Examinations',
    'Treatments',
    'Medications',
    'Files',
  ];

  void _checkAndNavigateToTab() {
    if (bottomCtrl.currentIndex == 3) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          final desiredTabIndex = bottomCtrl.getReportsTabIndex();
          if (desiredTabIndex != null &&
              desiredTabIndex >= 0 &&
              desiredTabIndex < _tabs.length) {
            if (desiredTabIndex != _tabController.index) {
              _tabController.animateTo(desiredTabIndex);
            }
            setState(() {
              _selectedTabIndex = desiredTabIndex;
            });
          }
        }
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _selectedTabIndex = _tabController.index;
      });
    });

    bottomCtrl.addListener(_checkAndNavigateToTab);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tabIndex = bottomCtrl.getReportsTabIndex();
      if (tabIndex != null && tabIndex >= 0 && tabIndex < _tabs.length) {
        _tabController.animateTo(tabIndex);
        setState(() {
          _selectedTabIndex = tabIndex;
        });
      }
    });
  }

  @override
  void dispose() {
    bottomCtrl.removeListener(_checkAndNavigateToTab);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Padding(
        padding: const EdgeInsets.only(top: 60, left: 5, right: 5),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: List.generate(
                  _tabs.length,
                  (index) => Expanded(
                    child: GestureDetector(
                      onTap: () {
                        _tabController.animateTo(index);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _selectedTabIndex == index
                              ? AppColors.primary
                              : Colors.transparent,
                          borderRadius: _selectedTabIndex == index
                              ? BorderRadius.circular(20)
                              : BorderRadius.zero,
                        ),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _tabs[index],
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 12,
                                fontWeight: _selectedTabIndex == index
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                color: _selectedTabIndex == index
                                    ? Colors.white
                                    : Colors.grey,
                              ),
                              maxLines: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  ExaminationsTab(),
                  TreatmentsTab(),
                  MedicationsTab(),
                  ReportsSubTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
