enum TaskPriority { low, medium, high }

enum TaskRepeat { none, daily, weekly, monthly }

enum TaskStatus { pending, completed, missed }

extension TaskPriorityX on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
    }
  }
}

extension TaskRepeatX on TaskRepeat {
  String get label {
    switch (this) {
      case TaskRepeat.none:
        return 'No Repeat';
      case TaskRepeat.daily:
        return 'Daily';
      case TaskRepeat.weekly:
        return 'Weekly';
      case TaskRepeat.monthly:
        return 'Monthly';
    }
  }
}

extension TaskStatusX on TaskStatus {
  String get label {
    switch (this) {
      case TaskStatus.pending:
        return 'Pending';
      case TaskStatus.completed:
        return 'Completed';
      case TaskStatus.missed:
        return 'Missed';
    }
  }
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    required this.description,
    required this.scheduledAt,
    required this.priority,
    required this.category,
    required this.repeat,
    required this.status,
    required this.reminderLeadMinutes,
    required this.createdAt,
    this.completedAt,
    this.openCount = 0,
    this.ignoreCount = 0,
    this.snoozeCount = 0,
  });

  final String id;
  final String title;
  final String description;
  final DateTime scheduledAt;
  final TaskPriority priority;
  final String category;
  final TaskRepeat repeat;
  final TaskStatus status;
  final int reminderLeadMinutes;
  final DateTime createdAt;
  final DateTime? completedAt;
  final int openCount;
  final int ignoreCount;
  final int snoozeCount;

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    return TaskItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      scheduledAt: DateTime.tryParse(json['scheduledAt'] as String? ?? '') ??
          DateTime.now(),
      priority: TaskPriority.values.byName(
        json['priority'] as String? ?? TaskPriority.medium.name,
      ),
      category: json['category'] as String? ?? 'General',
      repeat: TaskRepeat.values.byName(
        json['repeat'] as String? ?? TaskRepeat.none.name,
      ),
      status: TaskStatus.values.byName(
        json['status'] as String? ?? TaskStatus.pending.name,
      ),
      reminderLeadMinutes: json['reminderLeadMinutes'] as int? ?? 20,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.tryParse(json['completedAt'] as String),
      openCount: json['openCount'] as int? ?? 0,
      ignoreCount: json['ignoreCount'] as int? ?? 0,
      snoozeCount: json['snoozeCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'scheduledAt': scheduledAt.toIso8601String(),
      'priority': priority.name,
      'category': category,
      'repeat': repeat.name,
      'status': status.name,
      'reminderLeadMinutes': reminderLeadMinutes,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'openCount': openCount,
      'ignoreCount': ignoreCount,
      'snoozeCount': snoozeCount,
    };
  }

  bool get isRepeated => repeat != TaskRepeat.none;

  bool occursOn(DateTime date) {
    return scheduledAt.year == date.year &&
        scheduledAt.month == date.month &&
        scheduledAt.day == date.day;
  }

  int get notificationId => id.hashCode & 0x7fffffff;

  TaskItem copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? scheduledAt,
    TaskPriority? priority,
    String? category,
    TaskRepeat? repeat,
    TaskStatus? status,
    int? reminderLeadMinutes,
    DateTime? createdAt,
    Object? completedAt = _sentinel,
    int? openCount,
    int? ignoreCount,
    int? snoozeCount,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      repeat: repeat ?? this.repeat,
      status: status ?? this.status,
      reminderLeadMinutes: reminderLeadMinutes ?? this.reminderLeadMinutes,
      createdAt: createdAt ?? this.createdAt,
      completedAt: identical(completedAt, _sentinel)
          ? this.completedAt
          : completedAt as DateTime?,
      openCount: openCount ?? this.openCount,
      ignoreCount: ignoreCount ?? this.ignoreCount,
      snoozeCount: snoozeCount ?? this.snoozeCount,
    );
  }

  TaskStatus resolvedStatus(DateTime now) {
    if (status == TaskStatus.completed) {
      return TaskStatus.completed;
    }

    if (scheduledAt.isBefore(now)) {
      return TaskStatus.missed;
    }

    return TaskStatus.pending;
  }

  DateTime? nextOccurrence() {
    switch (repeat) {
      case TaskRepeat.none:
        return null;
      case TaskRepeat.daily:
        return scheduledAt.add(const Duration(days: 1));
      case TaskRepeat.weekly:
        return scheduledAt.add(const Duration(days: 7));
      case TaskRepeat.monthly:
        return DateTime(
          scheduledAt.year,
          scheduledAt.month + 1,
          scheduledAt.day,
          scheduledAt.hour,
          scheduledAt.minute,
        );
    }
  }
}

const _sentinel = Object();
