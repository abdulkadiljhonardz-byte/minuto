import 'dart:convert';

import 'package:intelligent_mobile_based_reminder_system/models/app_settings.dart';
import 'package:intelligent_mobile_based_reminder_system/models/app_user.dart';
import 'package:intelligent_mobile_based_reminder_system/models/reminder_event.dart';
import 'package:intelligent_mobile_based_reminder_system/models/task_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLocalStore {
  static const _onboardingKey = 'onboardingComplete';
  static const _sessionKey = 'isAuthenticated';
  static const _userKey = 'user';
  static const _settingsKey = 'settings';
  static const _tasksKey = 'tasks';
  static const _eventsKey = 'events';

  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();

  Future<bool> loadOnboardingCompleted() async {
    final prefs = await _prefs;
    return prefs.getBool(_onboardingKey) ?? false;
  }

  Future<void> saveOnboardingCompleted(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_onboardingKey, value);
  }

  Future<bool> loadSession() async {
    final prefs = await _prefs;
    return prefs.getBool(_sessionKey) ?? false;
  }

  Future<void> saveSession(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_sessionKey, value);
  }

  Future<AppUser?> loadUser() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_userKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    return AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveUser(AppUser? user) async {
    final prefs = await _prefs;
    if (user == null) {
      await prefs.remove(_userKey);
      return;
    }
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<AppSettings> loadSettings() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_settingsKey);
    if (raw == null || raw.isEmpty) {
      return AppSettings.defaults();
    }
    return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await _prefs;
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  Future<List<TaskItem>> loadTasks() async {
    final prefs = await _prefs;
    final raw = prefs.getStringList(_tasksKey) ?? const <String>[];
    return raw
        .map((item) =>
            TaskItem.fromJson(jsonDecode(item) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTasks(List<TaskItem> tasks) async {
    final prefs = await _prefs;
    await prefs.setStringList(
      _tasksKey,
      tasks.map((task) => jsonEncode(task.toJson())).toList(),
    );
  }

  Future<List<ReminderEvent>> loadEvents() async {
    final prefs = await _prefs;
    final raw = prefs.getStringList(_eventsKey) ?? const <String>[];
    return raw
        .map(
          (item) =>
              ReminderEvent.fromJson(jsonDecode(item) as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> saveEvents(List<ReminderEvent> events) async {
    final prefs = await _prefs;
    await prefs.setStringList(
      _eventsKey,
      events.map((event) => jsonEncode(event.toJson())).toList(),
    );
  }
}
