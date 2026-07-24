enum ReminderEventType {
  created,
  opened,
  completed,
  snoozed,
  ignored,
}

class ReminderEvent {
  const ReminderEvent({
    required this.id,
    required this.taskId,
    required this.type,
    required this.timestamp,
    this.note,
  });

  final String id;
  final String taskId;
  final ReminderEventType type;
  final DateTime timestamp;
  final String? note;

  factory ReminderEvent.fromJson(Map<String, dynamic> json) {
    return ReminderEvent(
      id: json['id'] as String? ?? '',
      taskId: json['taskId'] as String? ?? '',
      type: ReminderEventType.values.byName(
        json['type'] as String? ?? ReminderEventType.created.name,
      ),
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      note: json['note'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'taskId': taskId,
      'type': type.name,
      'timestamp': timestamp.toIso8601String(),
      'note': note,
    };
  }
}
