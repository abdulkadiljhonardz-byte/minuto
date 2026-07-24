class AppSettings {
  const AppSettings({
    required this.defaultReminderMinutes,
    required this.notificationFrequency,
    required this.soundEnabled,
    required this.vibrationEnabled,
    required this.snoozeMinutes,
    required this.adaptiveEnabled,
    required this.alertTone,
  });

  final int defaultReminderMinutes;
  final int notificationFrequency;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final int snoozeMinutes;
  final bool adaptiveEnabled;
  final String alertTone;

  factory AppSettings.defaults() {
    return const AppSettings(
      defaultReminderMinutes: 20,
      notificationFrequency: 2,
      soundEnabled: true,
      vibrationEnabled: true,
      snoozeMinutes: 10,
      adaptiveEnabled: true,
      alertTone: 'Standard Bell',
    );
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      defaultReminderMinutes: json['defaultReminderMinutes'] as int? ?? 20,
      notificationFrequency: json['notificationFrequency'] as int? ?? 2,
      soundEnabled: json['soundEnabled'] as bool? ?? true,
      vibrationEnabled: json['vibrationEnabled'] as bool? ?? true,
      snoozeMinutes: json['snoozeMinutes'] as int? ?? 10,
      adaptiveEnabled: json['adaptiveEnabled'] as bool? ?? true,
      alertTone: json['alertTone'] as String? ?? 'Standard Bell',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'defaultReminderMinutes': defaultReminderMinutes,
      'notificationFrequency': notificationFrequency,
      'soundEnabled': soundEnabled,
      'vibrationEnabled': vibrationEnabled,
      'snoozeMinutes': snoozeMinutes,
      'adaptiveEnabled': adaptiveEnabled,
      'alertTone': alertTone,
    };
  }

  AppSettings copyWith({
    int? defaultReminderMinutes,
    int? notificationFrequency,
    bool? soundEnabled,
    bool? vibrationEnabled,
    int? snoozeMinutes,
    bool? adaptiveEnabled,
    String? alertTone,
  }) {
    return AppSettings(
      defaultReminderMinutes:
          defaultReminderMinutes ?? this.defaultReminderMinutes,
      notificationFrequency:
          notificationFrequency ?? this.notificationFrequency,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
      adaptiveEnabled: adaptiveEnabled ?? this.adaptiveEnabled,
      alertTone: alertTone ?? this.alertTone,
    );
  }
}
