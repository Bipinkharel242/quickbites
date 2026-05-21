import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const int hydrationReminderId = 1001;

  static Future<void> init() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const initSettings = InitializationSettings(android: androidSettings);

    await notificationsPlugin.initialize(initSettings);
  }

  static Future<void> startHourlyHydrationReminder() async {
    const androidDetails = AndroidNotificationDetails(
      'hydration_channel',
      'Hydration Reminders',
      channelDescription: 'Reminder to drink water until daily goal is reached',
      importance: Importance.high,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    await notificationsPlugin.periodicallyShow(
      hydrationReminderId,
      'Time to drink water 💧',
      'Keep going until you reach your 3L hydration goal today.',
      RepeatInterval.hourly,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  static Future<void> stopHydrationReminder() async {
    await notificationsPlugin.cancel(hydrationReminderId);
  }

  static Future<void> showHydrationReminderNow() async {
    const androidDetails = AndroidNotificationDetails(
      'hydration_channel',
      'Hydration Reminders',
      channelDescription: 'Reminder to drink water until daily goal is reached',
      importance: Importance.high,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    await notificationsPlugin.show(
      hydrationReminderId,
      'Time to drink water 💧',
      'Keep going until you reach your 3L hydration goal today.',
      details,
    );
  }
}
