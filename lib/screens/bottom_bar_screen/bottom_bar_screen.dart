import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';

import '../../widgets/custom_bottom_bar.dart';
import '../appointments_screen/appointments_screen.dart';
import '../bills_screen/bills_screen.dart';
import '../home_screen/home_screen.dart';
import '../hospitals_screen/hospitals_list_screen.dart';
import '../reports_screen/reports_screen.dart';

class BottomBarScreen extends StatefulWidget {
  const BottomBarScreen({super.key});

  @override
  State<BottomBarScreen> createState() => _BottomBarScreenState();
}

class _BottomBarScreenState extends State<BottomBarScreen> {
  late final List<Widget> _pages = <Widget>[
    const HomeScreen(),
    const AppointmentsScreen(),
    const HospitalsListScreen(),
    const ReportsScreen(),
    const BillsScreen(),
  ];
  late final GlobalKey<ScaffoldState> _scaffoldKey;

  @override
  void initState() {
    super.initState();
    _scaffoldKey = GlobalKey<ScaffoldState>();
    bottomCtrl.scaffoldKey = _scaffoldKey;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      profileCtrl.getUserData();
      homeCtrl.getDashBoardStatus();
      homeCtrl.getAppointments();
      homeCtrl.getRecentPayments();
      homeCtrl.getNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: bottomCtrl,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.surface,
          key: _scaffoldKey,
          body: IndexedStack(index: bottomCtrl.currentIndex, children: _pages),
          bottomNavigationBar: SafeArea(
            top: false,
            child: CustomBottomBar(
              currentIndex: bottomCtrl.currentIndex,
              onTap: (index) => bottomCtrl.changeScreen(index),
              items: [
                BottomItem(
                  iconWidget: Icon(
                    Icons.home_rounded,
                    color: AppColors.surface,
                    size: 24,
                  ),
                  unselectedIconWidget: Icon(Icons.home_outlined, size: 24),

                  label: 'Home',
                  iconSizeSelected: 30,
                  iconSizeUnselected: 30,
                ),
                BottomItem(
                  iconWidget: Icon(
                    Icons.calendar_today_outlined,
                    color: AppColors.surface,
                    size: 24,
                  ),
                  unselectedIconWidget: Icon(
                    Icons.calendar_today_outlined,
                    size: 24,
                  ),

                  label: 'Appointments',
                  iconSizeSelected: 30,
                  iconSizeUnselected: 30,
                ),
                BottomItem(
                  iconWidget: Icon(
                    Icons.apartment,
                    color: AppColors.surface,
                    size: 24,
                  ),
                  unselectedIconWidget: Icon(
                    Icons.apartment_outlined,
                    size: 24,
                  ),

                  label: 'Hospitals',
                  iconSizeSelected: 30,
                  iconSizeUnselected: 30,
                ),
                BottomItem(
                  iconWidget: Icon(
                    Icons.description_outlined,
                    color: AppColors.surface,
                    size: 24,
                  ),
                  unselectedIconWidget: Icon(
                    Icons.description_outlined,
                    size: 24,
                  ),

                  label: 'Reports',
                  iconSizeSelected: 30,
                  iconSizeUnselected: 30,
                ),
                BottomItem(
                  iconWidget: Icon(
                    Icons.sticky_note_2_outlined,
                    color: AppColors.surface,
                    size: 24,
                  ),
                  unselectedIconWidget: Icon(
                    Icons.sticky_note_2_outlined,
                    size: 24,
                  ),

                  label: 'Bills',
                  iconSizeSelected: 30,
                  iconSizeUnselected: 30,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
