import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
        print('=== INITIALIZING NOTIFICATIONS ===');
    
    tz.initializeTimeZones();
    
    const AndroidInitializationSettings androidSettings = 
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings iosSettings = 
        DarwinInitializationSettings();

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    try {
      await _notifications.initialize(settings);
      print('✅ Notifications initialized successfully');
    } catch (e) {
      print('❌ Error initializing notifications: $e');
    }
  }

  Future<void> scheduleHabitNotification({
    required int id,
    required String title,
    required String body,
    required TimeOfDay time,
  }) async {
    print('=== SCHEDULING HABIT NOTIFICATION ===');
    print('ID: $id, Title: "$title", Body: "$body", Time: $time');
    
    try {
      final now = DateTime.now();
      final scheduledTime = DateTime(
        now.year,
        now.month,
        now.day,
        time.hour,
        time.minute,
      );
      
      final firstSchedule = scheduledTime.isBefore(now) 
          ? scheduledTime.add(const Duration(days: 1))
          : scheduledTime;

      await _notifications.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(firstSchedule, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'habit_channel',
            'Habit Reminders',
            channelDescription: 'Reminders for your daily habits',
            importance: Importance.high,
            priority: Priority.high,
            enableVibration: true,
            playSound: true,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      print('✅ Habit notification scheduled successfully for $firstSchedule');
    } catch (e) {
      print('❌ Error scheduling habit notification: $e');
    }
  }

  Future<void> scheduleTestNotification() async {
    print('=== SCHEDULING TEST NOTIFICATION ===');
    
    final scheduledDate = tz.TZDateTime.now(tz.local).add(const Duration(seconds: 10));
    
    try {
      await _notifications.zonedSchedule(
        999999,
        'Test Notification',
        'This is a test notification from DayWise!',
        scheduledDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'habit_channel',
            'Habit Reminders',
            channelDescription: 'Reminders for your daily habits',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
      print('✅ Test notification scheduled for: $scheduledDate');
    } catch (e) {
      print('❌ Error scheduling test notification: $e');
    }
  }

  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  Future<void> showTestNotification() async {
    print('=== SHOWING TEST NOTIFICATION ===');
    await _notifications.show(
      888888,
      'Test Notification',
      'This is an immediate test notification!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'habit_channel',
          'Habit Reminders',
          channelDescription: 'Reminders for your daily habits',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
    print('✅ Test notification shown immediately');
  }
}