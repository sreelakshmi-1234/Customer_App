import 'package:atidi_patient/screens/appointments_screen/appointment_controller.dart';
import 'package:atidi_patient/screens/auth_screens/signup_controller.dart';
import 'package:atidi_patient/screens/auth_screens/splash_controller.dart';
import 'package:atidi_patient/screens/bills_screen/bills_controller.dart';
import 'package:atidi_patient/screens/bottom_bar_screen/bottom_bar_controller.dart';
import 'package:atidi_patient/screens/home_screen/home_controller.dart';
import 'package:atidi_patient/screens/login_screen/login_controller.dart';
import 'package:atidi_patient/screens/profile_screen/profile_controller.dart';
import 'package:atidi_patient/screens/reports_screen/reports_controller.dart';
import 'package:atidi_patient/utils/loader_controller.dart';
import 'package:atidi_patient/utils/location_controller.dart';
import 'package:atidi_patient/utils/notification_controller.dart';
import 'package:get/get.dart';

final bottomCtrl = Get.isRegistered<BottomBarController>()
    ? Get.find<BottomBarController>()
    : Get.put(BottomBarController(), permanent: true);

final splashCtrl = Get.isRegistered<SplashController>()
    ? Get.find<SplashController>()
    : Get.put(SplashController(), permanent: true);

final loaderController = Get.isRegistered<LoaderController>()
    ? Get.find<LoaderController>()
    : Get.put(LoaderController(), permanent: true);

final loginCtrl = Get.isRegistered<LoginController>()
    ? Get.find<LoginController>()
    : Get.put(LoginController(), permanent: true);

final homeCtrl = Get.isRegistered<HomeController>()
    ? Get.find<HomeController>()
    : Get.put(HomeController(), permanent: true);

final profileCtrl = Get.isRegistered<ProfileController>()
    ? Get.find<ProfileController>()
    : Get.put(ProfileController(), permanent: true);

final signupCtrl = Get.isRegistered<SignupController>()
    ? Get.find<SignupController>()
    : Get.put(SignupController(), permanent: true);

final locationCtrl = Get.isRegistered<LocationController>()
    ? Get.find<LocationController>()
    : Get.put(LocationController(), permanent: true);

final appointmentCtrl = Get.isRegistered<AppointmentController>()
    ? Get.find<AppointmentController>()
    : Get.put(AppointmentController());

final reportsCtrl = Get.isRegistered<ReportsController>()
    ? Get.find<ReportsController>()
    : Get.put(ReportsController());

final billsCtrl = Get.isRegistered<BillsController>()
    ? Get.find<BillsController>()
    : Get.put(BillsController());

final notificationCtrl = Get.isRegistered<NotificationController>()
    ? Get.find<NotificationController>()
    : Get.put(NotificationController());

class ControllerInitializer {
  static Future<void> init() async {
    Get.put(LoaderController(), permanent: true);
    Get.put(SplashController(), permanent: true);
    Get.put(SignupController(), permanent: true);
    Get.put(LoginController(), permanent: true);
    Get.put(BottomBarController(), permanent: true);
    Get.put(LocationController(), permanent: true);
    Get.put(HomeController(), permanent: true);
    Get.put(ProfileController(), permanent: true);
    Get.put(AppointmentController(), permanent: true);
    Get.put(ReportsController(), permanent: true);
    Get.put(BillsController(), permanent: true);
    Get.put(NotificationController(), permanent: true);
  }
}
