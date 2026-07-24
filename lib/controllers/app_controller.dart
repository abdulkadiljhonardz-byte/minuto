import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:intelligent_mobile_based_reminder_system/models/app_settings.dart';
import 'package:intelligent_mobile_based_reminder_system/models/app_user.dart';
import 'package:intelligent_mobile_based_reminder_system/models/reminder_event.dart';
import 'package:intelligent_mobile_based_reminder_system/models/task_item.dart';
import 'package:intelligent_mobile_based_reminder_system/services/local_store.dart';
import 'package:intelligent_mobile_based_reminder_system/services/notification_service.dart';

class AppController extends ChangeNotifier {
  AppController({
    required AppLocalStore store,
    required NotificationService notifications,
  })  : _store = store,
        _notifications = notifications;

  final AppLocalStore _store;
  final NotificationService _notifications;

  bool _initialized = false;
  bool _onboardingCompleted = false;
  bool _isAuthenticated = false;
  AppUser? _user;
  AppSettings _settings = AppSettings.defaults();
  List<TaskItem> _tasks = <TaskItem>[];
  List<ReminderEvent> _events = <ReminderEvent>[];
  String? _lastOpenedTaskId;

  bool get initialized => _initialized;
  bool get onboardingCompleted => _onboardingCompleted;
  bool get isAuthenticated => _isAuthenticated;
  bool get hasRegisteredUser => _user != null;
  AppUser? get user => _user;
  AppSettings get settings => _settings;
  List<TaskItem> get tasks => List.unmodifiable(_tasks);
  List<ReminderEvent> get events => List.unmodifiable(_events);
  String? get lastOpenedTaskId => _lastOpenedTaskId;
  TaskItem? findTaskById(String taskId) {
    for (final task in _tasks) {
      if (task.id == taskId) {
        return task;
      }
    }
    return null;
  }

  List<TaskItem> get todayTasks {
    final today = DateTime.now();
    return _tasks
        .where(
          (task) => task.status != TaskStatus.completed && task.occursOn(today),
        )
        .toList();
  }

  List<TaskItem> get upcomingTasks {
    final now = DateTime.now();
    return _tasks
        .where(
          (task) =>
              task.status == TaskStatus.pending &&
              task.scheduledAt.isAfter(now) &&
              !task.occursOn(now),
        )
        .toList();
  }

  List<TaskItem> get missedTasks =>
      _tasks.where((task) => task.status == TaskStatus.missed).toList();

  List<TaskItem> get completedTasks =>
      _tasks.where((task) => task.status == TaskStatus.completed).toList();

  List<TaskItem> get repeatedTasks =>
      _tasks.where((task) => task.isRepeated).toList();

  int get openedReminderCount =>
      _events.where((event) => event.type == ReminderEventType.opened).length;

  int get snoozedReminderCount =>
      _events.where((event) => event.type == ReminderEventType.snoozed).length;

  int get ignoredReminderCount =>
      _events.where((event) => event.type == ReminderEventType.ignored).length;

  int get completionRate {
    if (_tasks.isEmpty) {
      return 0;
    }
    return ((completedTasks.length / _tasks.length) * 100).round();
  }

  String get mostActiveTimeLabel => _peakHourLabel(ReminderEventType.completed,
      emptyLabel: 'No completions yet');

  String get mostIgnoredTimeLabel => _peakHourLabel(ReminderEventType.ignored,
      emptyLabel: 'No ignored reminders');

  Future<void> initialize() async {
    final launchPayload = await _notifications.initialize(
      onNotificationTap: markReminderOpened,
    );
    await _notifications.requestPermissions();

    _onboardingCompleted = await _store.loadOnboardingCompleted();
    _isAuthenticated = await _store.loadSession();
    _user = await _store.loadUser();
    _settings = await _store.loadSettings();
    _tasks = await _store.loadTasks();
    _events = await _store.loadEvents();

    await _refreshTaskStatuses(saveChanges: true);

    if (launchPayload != null && launchPayload.isNotEmpty) {
      await markReminderOpened(launchPayload);
    } else {
      await _notifications.rescheduleAll(_tasks, _settings);
    }

    _initialized = true;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _onboardingCompleted = true;
    await _store.saveOnboardingCompleted(true);
    notifyListeners();
  }

  Future<String?> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (fullName.trim().isEmpty || email.trim().isEmpty || password.isEmpty) {
      return 'All registration fields are required.';
    }

    _user = AppUser(
      fullName: fullName.trim(),
      email: email.trim().toLowerCase(),
      password: password,
      registeredAt: DateTime.now(),
    );
    _isAuthenticated = true;
    await _store.saveUser(_user);
    await _store.saveSession(true);
    notifyListeners();
    return null;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    if (_user == null) {
      return 'Create an account first.';
    }

    if (_user!.email != email.trim().toLowerCase() ||
        _user!.password != password) {
      return 'Email or password is incorrect.';
    }

    _isAuthenticated = true;
    await _store.saveSession(true);
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    _isAuthenticated = false;
    await _store.saveSession(false);
    notifyListeners();
  }

  Future<void> updateProfile({
    required String fullName,
    required String email,
  }) async {
    if (_user == null) {
      return;
    }

    _user = _user!.copyWith(
      fullName: fullName.trim(),
      email: email.trim().toLowerCase(),
    );
    await _store.saveUser(_user);
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings settings) async {
    _settings = settings;
    await _store.saveSettings(_settings);
    await _notifications.rescheduleAll(_tasks, _settings);
    notifyListeners();
  }

  Future<void> addOrUpdateTask(TaskItem task) async {
    final recommendedLeadMinutes = _recommendedLeadMinutes(task);
    final updatedTask = task.copyWith(
      status: task.scheduledAt.isBefore(DateTime.now())
          ? TaskStatus.missed
          : TaskStatus.pending,
      reminderLeadMinutes: recommendedLeadMinutes,
      completedAt: null,
    );

    final existingIndex = _tasks.indexWhere((item) => item.id == task.id);
    if (existingIndex == -1) {
      _tasks = <TaskItem>[..._tasks, updatedTask];
      _recordEvent(
        taskId: updatedTask.id,
        type: ReminderEventType.created,
        note: 'Task created',
      );
    } else {
      _tasks = _tasks.toList()..[existingIndex] = updatedTask;
      await _notifications.cancelTask(task);
    }

    _sortTasks();
    await _store.saveTasks(_tasks);
    await _store.saveEvents(_events);
    await _notifications.scheduleTask(updatedTask, _settings);
    notifyListeners();
  }

  Future<void> deleteTask(TaskItem task) async {
    _tasks = _tasks.where((item) => item.id != task.id).toList();
    await _notifications.cancelTask(task);
    await _store.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> toggleTaskCompletion(TaskItem task, bool completed) async {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index == -1) {
      return;
    }

    if (completed) {
      final completedTask = task.copyWith(
        status: TaskStatus.completed,
        completedAt: DateTime.now(),
      );
      _tasks = _tasks.toList()..[index] = completedTask;
      await _notifications.cancelTask(task);
      _recordEvent(
        taskId: task.id,
        type: ReminderEventType.completed,
        note: 'Task completed',
      );

      final next = task.nextOccurrence();
      if (next != null) {
        final repeatedTask = TaskItem(
          id: 'task_${DateTime.now().microsecondsSinceEpoch}',
          title: task.title,
          description: task.description,
          scheduledAt: next,
          priority: task.priority,
          category: task.category,
          repeat: task.repeat,
          status: TaskStatus.pending,
          reminderLeadMinutes: _recommendedLeadMinutes(task),
          createdAt: DateTime.now(),
        );
        _tasks = <TaskItem>[..._tasks, repeatedTask];
        _recordEvent(
          taskId: repeatedTask.id,
          type: ReminderEventType.created,
          note: 'Repeated task scheduled',
        );
        await _notifications.scheduleTask(repeatedTask, _settings);
      }
    } else {
      final pendingTask = task.copyWith(
        status: task.scheduledAt.isBefore(DateTime.now())
            ? TaskStatus.missed
            : TaskStatus.pending,
        completedAt: null,
      );
      _tasks = _tasks.toList()..[index] = pendingTask;
      await _notifications.scheduleTask(pendingTask, _settings);
    }

    _sortTasks();
    await _store.saveTasks(_tasks);
    await _store.saveEvents(_events);
    notifyListeners();
  }

  Future<void> snoozeTask(TaskItem task) async {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index == -1) {
      return;
    }

    final snoozedTask = task.copyWith(
      scheduledAt:
          DateTime.now().add(Duration(minutes: _settings.snoozeMinutes)),
      status: TaskStatus.pending,
      snoozeCount: task.snoozeCount + 1,
    );
    _tasks = _tasks.toList()..[index] = snoozedTask;
    _recordEvent(
      taskId: task.id,
      type: ReminderEventType.snoozed,
      note: 'Snoozed for ${_settings.snoozeMinutes} minutes',
    );
    await _notifications.cancelTask(task);
    await _notifications.scheduleTask(snoozedTask, _settings);
    _sortTasks();
    await _store.saveTasks(_tasks);
    await _store.saveEvents(_events);
    notifyListeners();
  }

  Future<void> markReminderOpened(String taskId) async {
    _lastOpenedTaskId = taskId;
    final index = _tasks.indexWhere((item) => item.id == taskId);
    if (index != -1) {
      final updated = _tasks[index].copyWith(
        openCount: _tasks[index].openCount + 1,
      );
      _tasks = _tasks.toList()..[index] = updated;
      await _store.saveTasks(_tasks);
    }
    _recordEvent(
      taskId: taskId,
      type: ReminderEventType.opened,
      note: 'Reminder opened',
    );
    await _store.saveEvents(_events);
    notifyListeners();
  }

  Future<void> clearLastOpenedTask() async {
    _lastOpenedTaskId = null;
    notifyListeners();
  }

  Future<void> _refreshTaskStatuses({required bool saveChanges}) async {
    bool tasksChanged = false;
    final now = DateTime.now();
    final refreshed = <TaskItem>[];

    for (final task in _tasks) {
      final nextStatus = task.resolvedStatus(now);
      if (nextStatus != task.status) {
        tasksChanged = true;
        if (nextStatus == TaskStatus.missed) {
          refreshed.add(
            task.copyWith(
              status: nextStatus,
              ignoreCount: task.ignoreCount + 1,
            ),
          );
          _recordEvent(
            taskId: task.id,
            type: ReminderEventType.ignored,
            note: 'Reminder ignored or overdue',
          );
        } else {
          refreshed.add(task.copyWith(status: nextStatus));
        }
      } else {
        refreshed.add(task);
      }
    }

    _tasks = refreshed;
    _sortTasks();

    if (saveChanges && tasksChanged) {
      await _store.saveTasks(_tasks);
      await _store.saveEvents(_events);
    }
  }

  void _recordEvent({
    required String taskId,
    required ReminderEventType type,
    String? note,
  }) {
    _events = <ReminderEvent>[
      ReminderEvent(
        id: 'event_${DateTime.now().microsecondsSinceEpoch}',
        taskId: taskId,
        type: type,
        timestamp: DateTime.now(),
        note: note,
      ),
      ..._events,
    ];
  }

  int _recommendedLeadMinutes(TaskItem task) {
    int minutes = task.reminderLeadMinutes > 0
        ? task.reminderLeadMinutes
        : _settings.defaultReminderMinutes;

    if (!_settings.adaptiveEnabled) {
      return minutes;
    }

    final similarTasks = _tasks.where(
      (item) =>
          item.category.toLowerCase() == task.category.toLowerCase() &&
          item.id != task.id,
    );

    final ignored = similarTasks.fold<int>(
      0,
      (sum, item) => sum + item.ignoreCount,
    );
    final snoozed = similarTasks.fold<int>(
      0,
      (sum, item) => sum + item.snoozeCount,
    );
    final opened = similarTasks.fold<int>(
      0,
      (sum, item) => sum + item.openCount,
    );

    if (ignored >= opened) {
      minutes += 15;
    }
    if (snoozed >= 2) {
      minutes += 10;
    }
    if (opened > ignored) {
      minutes -= 5;
    }

    return minutes.clamp(5, 180);
  }

  String _peakHourLabel(
    ReminderEventType type, {
    required String emptyLabel,
  }) {
    final matching = _events.where((event) => event.type == type).toList();
    if (matching.isEmpty) {
      return emptyLabel;
    }

    final buckets = <int, int>{};
    for (final event in matching) {
      buckets[event.timestamp.hour] = (buckets[event.timestamp.hour] ?? 0) + 1;
    }

    final peakHour = buckets.entries
        .reduce((left, right) => left.value >= right.value ? left : right)
        .key;
    final hour = peakHour % 12 == 0 ? 12 : peakHour % 12;
    final suffix = peakHour >= 12 ? 'PM' : 'AM';
    return '$hour:00 $suffix';
  }

  void _sortTasks() {
    _tasks = _tasks.toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
  }
}
