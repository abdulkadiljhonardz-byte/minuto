import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intelligent_mobile_based_reminder_system/models/app_settings.dart';
import 'package:intelligent_mobile_based_reminder_system/models/task_item.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {}

class NotificationService {
  static const _channelId = 'task_alarm_alerts_v2';
  static const _channelName = 'Task Alarm Alerts';
  static const _channelDescription =
      'Offline alarm-style alerts for tasks, snoozes, and adaptive reminders.';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<String?> initialize({
    required Future<void> Function(String taskId) onNotificationTap,
  }) async {
    tzdata.initializeTimeZones();
    await _configureTimezone();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initializationSettings =
        InitializationSettings(android: androidSettings);

    await _plugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (response) async {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          await onNotificationTap(payload);
        }
      },
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    return launchDetails?.notificationResponse?.payload;
  }

  Future<void> requestPermissions() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    await android?.requestExactAlarmsPermission();
    await android?.requestFullScreenIntentPermission();
  }

  Future<void> scheduleTask(TaskItem task, AppSettings settings) async {
    if (task.status != TaskStatus.pending) {
      return;
    }

    final remindAt =
        task.scheduledAt.subtract(Duration(minutes: task.reminderLeadMinutes));
    final scheduleAt = remindAt.isAfter(DateTime.now())
        ? remindAt
        : DateTime.now().add(const Duration(seconds: 5));

    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.max,
      priority: Priority.max,
      playSound: settings.soundEnabled,
      enableVibration: settings.vibrationEnabled,
      category: AndroidNotificationCategory.alarm,
      ticker: 'Task Alarm',
      fullScreenIntent: true,
      ongoing: true,
      autoCancel: false,
      visibility: NotificationVisibility.public,
      timeoutAfter: const Duration(minutes: 2).inMilliseconds,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      styleInformation: BigTextStyleInformation(
        '${task.description}\nDue: ${task.title}',
      ),
    );

    await _plugin.zonedSchedule(
      task.notificationId,
      task.title,
      'Due at ${_timeLabel(task.scheduledAt)} • ${task.category}',
      tz.TZDateTime.from(scheduleAt, tz.local),
      NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: task.id,
    );
  }

  Future<void> cancelTask(TaskItem task) {
    return _plugin.cancel(task.notificationId);
  }

  Future<void> cancelAll() {
    return _plugin.cancelAll();
  }

  Future<void> rescheduleAll(
    Iterable<TaskItem> tasks,
    AppSettings settings,
  ) async {
    await cancelAll();
    for (final task in tasks) {
      if (task.status == TaskStatus.pending) {
        await scheduleTask(task, settings);
      }
    }
  }

  Future<void> _configureTimezone() async {
    try {
      final timezoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezoneName));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Manila'));
    }
  }

  String _timeLabel(DateTime value) {
    final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final minutes = value.minute.toString().padLeft(2, '0');
    final suffix = value.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minutes $suffix';
  }
}
