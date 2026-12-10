import 'package:flutter/material.dart';

class BottomBarController extends ChangeNotifier {
  int currentIndex = 0;
  bool isBottomBarDark = false;
  int lastValidIndex = 0;
  int? appointmentsTabIndex;
  int? reportsTabIndex;

  GlobalKey<ScaffoldState>? scaffoldKey;

  // void onReady() {
  //   currentIndex = 0;
  //   appointmentsTabIndex = null;
  //   reportsTabIndex = null;
  //   notifyListeners();
  // }

  void changeScreen(
    int newIndex, {
    BuildContext? context,
    bool checkValidation = false,
    int? appointmentsTab,
    int? reportsTab,
  }) {
    if (scaffoldKey?.currentState?.isDrawerOpen ?? false) {
      scaffoldKey?.currentState?.closeDrawer();
    }

    // Prevent unnecessary updates if tapping the same tab
    if (currentIndex == newIndex &&
        appointmentsTabIndex == appointmentsTab &&
        reportsTabIndex == reportsTab) {
      return;
    }

    lastValidIndex = newIndex;
    currentIndex = newIndex;
    appointmentsTabIndex = appointmentsTab;
    reportsTabIndex = reportsTab;
    notifyListeners();
  }

  int? getAppointmentsTabIndex() {
    final tabIndex = appointmentsTabIndex;
    appointmentsTabIndex = null;
    return tabIndex;
  }

  int? getReportsTabIndex() {
    final tabIndex = reportsTabIndex;
    reportsTabIndex = null;
    return tabIndex;
  }
}
