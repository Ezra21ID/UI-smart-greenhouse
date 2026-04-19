import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../constants/app_strings.dart';

class NotificationService {
  NotificationService._internal();

  static final NotificationService instance = NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    try {
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const DarwinInitializationSettings darwinSettings =
          DarwinInitializationSettings();
      const InitializationSettings settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
      );

      await _plugin.initialize(settings);

      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();

      await androidImplementation?.requestNotificationsPermission();
      await androidImplementation?.createNotificationChannel(
        const AndroidNotificationChannel(
          AppStrings.mqttChannelId,
          AppStrings.mqttChannelName,
          description: AppStrings.mqttChannelDescription,
          importance: Importance.max,
        ),
      );

      _initialized = true;
    } catch (error, stackTrace) {
      debugPrint('NotificationService.initialize error: $error\n$stackTrace');
    }
  }

  Future<void> showCriticalAlert({
    required String title,
    required String body,
  }) async {
    try {
      await initialize();

      const NotificationDetails details = NotificationDetails(
        android: AndroidNotificationDetails(
          AppStrings.mqttChannelId,
          AppStrings.mqttChannelName,
          channelDescription: AppStrings.mqttChannelDescription,
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

      final int id = DateTime.now().millisecondsSinceEpoch.remainder(100000);
      await _plugin.show(id, title, body, details);
    } catch (error, stackTrace) {
      debugPrint(
        'NotificationService.showCriticalAlert error: $error\n$stackTrace',
      );
    }
  }
}
