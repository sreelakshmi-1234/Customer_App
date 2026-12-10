// ignore_for_file: unused_local_variable

import 'dart:async';
import 'dart:convert';

import 'package:atidi_patient/repo/auth_repo.dart';
import 'package:atidi_patient/screens/appointments_screen/new_appointment_form_screen.dart';
import 'package:atidi_patient/screens/bottom_bar_screen/bottom_bar_screen.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/widgets/confirmation_dialog.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
import 'package:rxdart/rxdart.dart';

void showNotification(
  RemoteMessage message, {
  FlutterLocalNotificationsPlugin? fln,
}) async {
  if (splashCtrl.isLogin == false) {
    print("-------------Notification skipped: User not logged in");
    return;
  }
  String title = message.notification?.title ?? '';
  String body = message.notification?.body ?? '';

  if (title.isEmpty) {
    title = message.data["title"] ?? '';
  }
  if (body.isEmpty) {
    body = message.data["body"] ?? '';
  }

  if (title.isEmpty) title = 'New Notification';
  if (body.isEmpty) body = 'You have a new notification';

  final flutterLocalNotificationsPlugin =
      fln ?? FlutterLocalNotificationsPlugin();

  final String notificationType =
      message.data["notification_type"] ?? 'appointment';
  final String groupKeyId = '0';

  try {
    NotificationController().showBigTextNotification(
      title: title,
      body: body,
      payload: message.data,
      groupKeyId: groupKeyId,
      channelname: message.data["channelname"]?.toString() ?? '',
      fln: flutterLocalNotificationsPlugin,
    );
    print("-------------Notification displayed successfully");
  } catch (e) {
    print("-------------Error showing notification: $e");
  }
}

class NotificationController {
  static final onNotifications = BehaviorSubject<String>();
  static bool _isFirebaseListenerInitialized = false;
  static StreamSubscription<RemoteMessage>? _onMessageSubscription;
  static StreamSubscription<RemoteMessage>? _onMessageOpenedAppSubscription;

  static Future initialize(
    FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin,
    StreamController<String?> selectNotificationStream,
  ) async {
    var androidInitialize = const AndroidInitializationSettings('notifimg');
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings();

    final InitializationSettings initializationSettings =
        InitializationSettings(
          android: androidInitialize,
          iOS: initializationSettingsDarwin,
        );

    // Create notification channel for Android (required for Android 8.0+)
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'appointments',
      'Appointments',
      description: 'Notifications for appointments and updates',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    final androidImplementation = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidImplementation != null) {
      await androidImplementation.createNotificationChannel(channel);
      print("-------------Notification channel created successfully");
    }

    final details = await flutterLocalNotificationsPlugin
        .getNotificationAppLaunchDetails();
    if (details != null && details.didNotificationLaunchApp) {
      if (details.notificationResponse!.payload != null) {
        onNotifications.add(details.notificationResponse!.payload!);
      }
    }
    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse:
          (NotificationResponse notificationResponse) async {
            switch (notificationResponse.notificationResponseType) {
              case NotificationResponseType.selectedNotification:
                selectNotificationStream.add(notificationResponse.payload);
                break;
              case NotificationResponseType.selectedNotificationAction:
                break;
            }
          },
    );
  }

  Future showBigTextNotification({
    required String title,
    required String body,
    Map<String, dynamic>? payload,
    required String? groupKeyId,
    required String? channelname,
    required FlutterLocalNotificationsPlugin fln,
  }) async {
    AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          "0", // Use the channelId we determined
          "Appointments", // Use the channelName we determined
          channelDescription: 'Notifications for appointments and updates',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          color: Colors.black,
          icon: 'notifimg',
          styleInformation: BigTextStyleInformation(
            body,
            contentTitle: title,
            htmlFormatContent: true,
            htmlFormatContentTitle: true,
          ),
        );
    var not = NotificationDetails(android: androidPlatformChannelSpecifics);

    final int notificationId = DateTime.now().millisecondsSinceEpoch.remainder(
      100000,
    );

    try {
      // Ensure channel exists before showing notification
      final androidImplementation = fln
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      if (androidImplementation != null) {
        // Create channel if it doesn't exist
        const AndroidNotificationChannel defaultChannel =
            AndroidNotificationChannel(
              'appointments',
              'Appointments',
              description: 'Notifications for appointments and updates',
              importance: Importance.max,
              playSound: true,
              enableVibration: true,
            );
        await androidImplementation.createNotificationChannel(defaultChannel);
      }

      final result = await fln.show(
        notificationId,
        title,
        body,
        not,
        payload: jsonEncode(payload),
      );
      // print("-------------Notification displayed with ID: $notificationId");
      // print("-------------Notification title: $title");
      // print("-------------Notification body: $body");
    } catch (e, stackTrace) {
      print("-------------Error showing notification: $e");
      print("-------------Error stack trace: $stackTrace");
      rethrow;
    }
  }

  Future<String> getFirebaseAccessToken() async {
    final serviceAccountJson = await rootBundle.loadString(
      'assets/service-account.json',
    );

    final serviceAccount = json.decode(serviceAccountJson);

    const scopes = ['https://www.googleapis.com/auth/firebase.messaging'];

    final accountCredentials = ServiceAccountCredentials.fromJson(
      serviceAccount,
    );

    final client = http.Client();
    final accessCredentials = await obtainAccessCredentialsViaServiceAccount(
      accountCredentials,
      scopes,
      client,
    );

    return accessCredentials.accessToken.data;
  }

  Future initFirebasePushNotification({
    FlutterLocalNotificationsPlugin? fln,
  }) async {
    if (_isFirebaseListenerInitialized) {
      // print("-------------Firebase listeners already initialized, skipping");
      return;
    }

    RemoteMessage? initialMessage = await FirebaseMessaging.instance
        .getInitialMessage();

    if (initialMessage != null) {
      // print("-------------------onInitialMessage: ${initialMessage.data}");
      handleNotification(message: initialMessage, isFromBackground: true);
    }

    // Cancel previous subscriptions if they exist
    await _onMessageSubscription?.cancel();
    await _onMessageOpenedAppSubscription?.cancel();

    // Set up foreground notification listener (only once)
    _onMessageSubscription = FirebaseMessaging.onMessage.listen((
      RemoteMessage message,
    ) async {
      // print("--------------onMessage (foreground): ${message.data}");
      showNotification(message, fln: fln);
      homeCtrl.getNotifications();
    });

    // Set up notification opened app listener (only once)
    _onMessageOpenedAppSubscription = FirebaseMessaging.onMessageOpenedApp
        .listen((RemoteMessage message) async {
          // print("---------------onMessageOpenedApp: ${message.data}");
          handleNotification(message: message);
          // Handle navigation for appointment notifications
          handleNotificationNavigation(message.data);
          homeCtrl.getNotifications();
        });

    _isFirebaseListenerInitialized = true;
    print("-------------Firebase listeners initialized successfully");
  }

  Future<void> setDeviceToken() async {
    splashCtrl.fcmToken = await FirebaseMessaging.instance.getToken();
    // print("response1234567890: ${splashCtrl.fcmToken}");
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      splashCtrl.fcmToken = newToken;
      var body = {"fcm_token": splashCtrl.fcmToken, "token": splashCtrl.token};
      try {
        await AuthRepo().saveNotificationToken(body);
      } catch (e) {}
    });
    var body = {"fcm_token": splashCtrl.fcmToken, "token": splashCtrl.token};
    try {
      await AuthRepo().saveNotificationToken(body);
    } catch (e) {}
  }
}

Future<void> handleNotification({
  RemoteMessage? message,
  FlutterLocalNotificationsPlugin? flutterLocalNotificationsPlugin,
  StreamController<String?>? selectNotificationStream,
  bool isFromBackground = false,
}) async {
  Map<String, dynamic> bodyLocArgs = {};
  Map<String, dynamic> payloadData = {};
  String? payload;

  if (message != null) {
    payload = message.data.toString();
    payloadData = message.data;
    await Future.delayed(
      Duration(milliseconds: isFromBackground ? 3000 : 1000),
    );
    if (splashCtrl.isLogin == false) return;

    if (payloadData.containsKey("body_loc_args")) {
      if (payloadData["body_loc_args"].runtimeType.toString() !=
          "List<dynamic>") {
        bodyLocArgs = json.decode(payloadData["body_loc_args"]);
      } else {
        bodyLocArgs = payloadData["body_loc_args"][0];
      }
    }

    // Handle navigation to AppointmentsScreen for appointment notifications
    handleNotificationNavigation(payloadData);
  }

  if (flutterLocalNotificationsPlugin != null &&
      selectNotificationStream != null) {
    selectNotificationStream.stream.listen((String? streamPayload) async {
      if (streamPayload == null) return;
      payload = streamPayload;
      payloadData = json.decode(streamPayload);
      if (splashCtrl.isLogin == false) return;

      if (payloadData.containsKey("body_loc_args")) {
        if (payloadData["body_loc_args"].runtimeType.toString() !=
            "List<dynamic>") {
          bodyLocArgs = json.decode(payloadData["body_loc_args"]);
        } else {
          bodyLocArgs = payloadData["body_loc_args"][0];
        }
      }

      // Handle navigation to AppointmentsScreen for appointment notifications
      handleNotificationNavigation(payloadData);
    });
    // print("bodyLocArgs: $bodyLocArgs");
    // print("payloadData: $payloadData");
  }
}

void handleNotificationNavigation(Map<String, dynamic> payloadData) async {
  try {
    // print("-------------Payload data keys: ${payloadData.keys}");

    if (payloadData["type"] == "appointment") {
      if (Get.currentRoute != '/BottomBarScreen') {
        Get.offAll(() => const BottomBarScreen());
        await Future.delayed(const Duration(milliseconds: 500));
      }
      bottomCtrl.changeScreen(1);
      final appointmentId =
          payloadData["type_id"] ?? payloadData["appointment_id"];

      if (appointmentId != null && Get.context != null) {
        final appointmentResponse = await appointmentCtrl.getAppointment(
          appointmentId: int.tryParse(appointmentId.toString()) ?? 0,
        );
        if (appointmentResponse != null && appointmentResponse.data != null) {
          final appointmentData = appointmentResponse.data!;
          await Future.delayed(const Duration(milliseconds: 300));
          navigateWithIosSlideGet(
            NewAppointmentFormScreen(
              branchId: appointmentData.branch?.id,
              clinicId: appointmentData.branch?.clinicId != null
                  ? int.tryParse(appointmentData.branch!.clinicId.toString())
                  : null,
              preSelectedDoctorId: appointmentData.doctor?.doctorId,
              preSelectedDoctorName: appointmentData.doctor?.fullName,
              appointmentData: appointmentData,
            ),
          );
        } else {
          print("-------------Appointment data not found");
        }
      }
    }
    if (payloadData["type"] == "payments") {
      if (Get.context != null) {
        bottomCtrl.changeScreen(4);
      } else {
        bottomCtrl.changeScreen(4);
      }
    }
  } catch (e) {
    print("-------------Error handling notification navigation: $e");
  }
}
