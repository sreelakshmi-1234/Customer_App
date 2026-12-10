import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:atidi_patient/utils/notification_controller.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'screens/auth_screens/splash_screen.dart';
import 'utils/index.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

final StreamController<String?> selectNotificationStream =
    StreamController<String?>.broadcast();
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await initializeNotification();
  NotificationController.initialize(
    flutterLocalNotificationsPlugin,
    selectNotificationStream,
  );
  showNotification(message, fln: flutterLocalNotificationsPlugin);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Hive.initFlutter();
    await GetStorage.init();
    await initializeNotification();
    await FirebaseMessaging.instance.requestPermission(
      alert: false,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: true,
      provisional: true,
      sound: true,
    );
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: false,
          badge: true,
          sound: true,
        );
    FirebaseMessaging.instance.setAutoInitEnabled(true);
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    NotificationController.initialize(
      flutterLocalNotificationsPlugin,
      selectNotificationStream,
    );
    configureSelectNotificationSubject(flutterLocalNotificationsPlugin);
    handleNotification(
      flutterLocalNotificationsPlugin: flutterLocalNotificationsPlugin,
    );
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]).then((
      _,
    ) {
      runApp(const MyApp());
    });
    NotificationController().initFirebasePushNotification(
      fln: flutterLocalNotificationsPlugin,
    );
  } catch (e) {}
}

Future<void> initializeNotification() async {
  if (Platform.isIOS) {
    await Firebase.initializeApp();
  } else {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyDv5YQhHR4A7JxysFO42Wl8tc83ir8syJc",
        appId: "1:77776296614:android:ccd662602faf59df8c7267",
        messagingSenderId: "77776296614",
        projectId: "atidi-2a370",
      ),
    );
  } // Run app
}

void configureSelectNotificationSubject(
  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin,
) async {
  Map<String, dynamic> bodyLocArgs = {};
  selectNotificationStream.stream.listen((String? payload) async {
    if (payload == null || payload.isEmpty) return;

    Map<String, dynamic> payloadData = json.decode(payload.toString());
    if (splashCtrl.isLogin == false) {
      return;
    }
    if (payloadData.containsKey("body_loc_args")) {
      if (payloadData["body_loc_args"].runtimeType.toString() !=
          "List<dynamic>") {
        bodyLocArgs = json.decode(payloadData["body_loc_args"]);
      } else if (payloadData["body_loc_args"].runtimeType.toString() ==
          "List<dynamic>") {
        bodyLocArgs = payloadData["body_loc_args"][0];
      }
    }
    // print("payloadData: $payloadData");
    print("bodyLocArgs: $bodyLocArgs");

    handleNotificationNavigation(payloadData);
  });
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    ControllerInitializer.init();
    getTerminatedNotifs();
    super.initState();
  }

  Future<void> getTerminatedNotifs() async {
    final NotificationAppLaunchDetails? notificationAppLaunchDetails =
        await flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();
    if (notificationAppLaunchDetails?.didNotificationLaunchApp ?? false) {
      String payload =
          notificationAppLaunchDetails?.notificationResponse?.payload ?? "";
      await Future.delayed(const Duration(milliseconds: 2300));
      selectNotificationStream.add(payload);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Atidi Customer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3C3CCF)),
      ),
      home: const SplashScreen(),
    );
  }
}
