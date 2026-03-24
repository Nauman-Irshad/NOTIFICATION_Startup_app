import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    if (kIsWeb) return;

    // Request permissions for Android 13+
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        // Handle notification click: Open the app
      },
    );

    tz.initializeTimeZones();
  }

  static Future<void> showPersistentNotification() async {
    if (kIsWeb) return;
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      'daily_task_channel_v1', // Using a new ID to ensure settings update
      'Daily App Target Tracker',
      channelDescription: 'Persistent reminder for daily tasks',
      importance: Importance.max,
      priority: Priority.max,
      ongoing: true, // Non-dismissible
      autoCancel: false,
      playSound: true,
      enableVibration: true,
      channelShowBadge: true,
      visibility: NotificationVisibility.public,
    );

    const NotificationDetails notificationDetails =
        NotificationDetails(android: androidNotificationDetails);

    await _notificationsPlugin.show(
      0,
      '🎯 Today\'s Mission',
      'Reminder: Fill your 6 targets to unlock your day.',
      notificationDetails,
    );
  }

  static Future<void> cancelNotification() async {
    if (kIsWeb) return;
    await _notificationsPlugin.cancel(0);
  }
}
