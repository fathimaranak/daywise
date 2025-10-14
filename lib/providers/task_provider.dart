import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../services/storage_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class TaskProvider extends ChangeNotifier {
  final StorageService _storage;
  List<Task> _tasks = [];

  List<Task> get tasks => _tasks;

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  TaskProvider(this._storage) {
    _initNotifications();
    loadTasks();
  }

  void _initNotifications() {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iOS = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: iOS);
    flutterLocalNotificationsPlugin.initialize(settings);
  }

  Future<void> addTask(String title, DateTime? scheduledTime) async {
    final task = Task(
      id: const Uuid().v4(),
      title: title,
      scheduledTime: scheduledTime,
    );
    _tasks.add(task);
    notifyListeners();
    await _storage.saveTask(task);

    if (scheduledTime != null) {
      await scheduleNotification(task);
    }
  }

  Future<void> toggleDone(Task task) async {
    task.isCompleted = !task.isCompleted;
    notifyListeners();
    await _storage.saveTask(task);
  }

  Future<void> deleteTask(Task task) async {
    _tasks.remove(task);
    notifyListeners();
    await _storage.deleteTask(task);
  }

  Future<void> loadTasks() async {
    _tasks = await _storage.loadTasks();
    notifyListeners();
  }

  Future<void> scheduleNotification(Task task) async {
    if (task.scheduledTime == null) return;

    await flutterLocalNotificationsPlugin.zonedSchedule(
      task.id.hashCode,
      'Task Reminder',
      task.title,
      tz.TZDateTime.from(task.scheduledTime!, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'task_channel',
          'Task Notifications',
          channelDescription: 'Reminder notifications for tasks',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}
