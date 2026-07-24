import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intelligent_mobile_based_reminder_system/controllers/app_controller.dart';
import 'package:intelligent_mobile_based_reminder_system/models/app_settings.dart';
import 'package:intelligent_mobile_based_reminder_system/models/task_item.dart';
import 'package:intelligent_mobile_based_reminder_system/screens/settings_screen.dart';
import 'package:intelligent_mobile_based_reminder_system/theme/app_palette.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  bool _alarmPromptOpen = false;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeDashboardPage(controller: widget.controller),
      TaskListPage(controller: widget.controller),
      TaskEditorPage(controller: widget.controller),
      ProfilePage(controller: widget.controller),
    ];

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final openedTaskId = widget.controller.lastOpenedTaskId;
        final messenger = ScaffoldMessenger.maybeOf(context);
        if (openedTaskId != null && !_alarmPromptOpen) {
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (!mounted) {
              return;
            }
            _alarmPromptOpen = true;
            final task = widget.controller.findTaskById(openedTaskId);
            setState(() => _selectedIndex = 1);
            await widget.controller.clearLastOpenedTask();
            if (!mounted) {
              return;
            }
            messenger?.showSnackBar(
              const SnackBar(
                content: Text('Alarm reminder triggered'),
              ),
            );
            if (task != null) {
              if (!context.mounted) {
                return;
              }
              await showDialog<void>(
                context: context,
                barrierDismissible: false,
                builder: (dialogContext) {
                  return AlarmAlertDialog(
                    task: task,
                    controller: widget.controller,
                  );
                },
              );
            }
            if (mounted) {
              _alarmPromptOpen = false;
            }
          });
        }

        return Scaffold(
          body: SafeArea(child: pages[_selectedIndex]),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.view_list_outlined),
                selectedIcon: Icon(Icons.view_list_rounded),
                label: 'Tasks',
              ),
              NavigationDestination(
                icon: Icon(Icons.add_circle_outline_rounded),
                selectedIcon: Icon(Icons.add_circle_rounded),
                label: 'Add Task',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}

class AlarmAlertDialog extends StatelessWidget {
  const AlarmAlertDialog({
    super.key,
    required this.task,
    required this.controller,
  });

  final TaskItem task;
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(18),
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppPalette.surface,
          border: Border.all(color: AppPalette.border),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Row(
              children: <Widget>[
                Icon(
                  Icons.alarm_on_rounded,
                  color: Colors.white,
                  size: 34,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Alarm Reminder',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              task.title,
              style: const TextStyle(
                color: AppPalette.textLight,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppPalette.surfaceSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.schedule_rounded,
                      color: AppPalette.textMuted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _dateTimeLabel(task.scheduledAt),
                      style: const TextStyle(
                        color: AppPalette.textLight,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      await controller.snoozeTask(task);
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Snooze'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () async {
                      await controller.toggleTaskCompletion(task, true);
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppPalette.primary,
                      foregroundColor: AppPalette.textDark,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Mark Done'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class HomeDashboardPage extends StatelessWidget {
  const HomeDashboardPage({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: <Widget>[
        _DashboardHeader(userName: controller.user?.fullName ?? 'User'),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: _SummaryCard(
                title: 'Today',
                value: controller.todayTasks.length.toString(),
                icon: Icons.today_rounded,
                color: AppPalette.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                title: 'Upcoming',
                value: controller.upcomingTasks.length.toString(),
                icon: Icons.schedule_rounded,
                color: AppPalette.accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: _SummaryCard(
                title: 'Missed',
                value: controller.missedTasks.length.toString(),
                icon: Icons.notification_important_rounded,
                color: const Color(0xFFDA5B5B),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                title: 'Completed',
                value: controller.completedTasks.length.toString(),
                icon: Icons.task_alt_rounded,
                color: const Color(0xFF29A77A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const _SectionTitle(
          title: 'Today\'s Tasks',
        ),
        const SizedBox(height: 12),
        _TaskPreviewList(
          tasks: controller.todayTasks,
          controller: controller,
        ),
        const SizedBox(height: 18),
        const _SectionTitle(
          title: 'Upcoming',
        ),
        const SizedBox(height: 12),
        _TaskPreviewList(
          tasks: controller.upcomingTasks.take(4).toList(),
          controller: controller,
        ),
      ],
    );
  }
}

class TaskListPage extends StatefulWidget {
  const TaskListPage({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final tasks = _filteredTasks();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: <Widget>[
        const _SectionTitle(
          title: 'All Tasks',
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              for (final filter in <String>[
                'All',
                'Pending',
                'Completed',
                'Missed',
                'Repeated',
              ]) ...<Widget>[
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: ChoiceChip(
                    label: SizedBox(
                      width: filter == 'Completed' ? 112 : 92,
                      child: Text(
                        filter,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    selected: _filter == filter,
                    onSelected: (_) => setState(() => _filter = filter),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (tasks.isEmpty)
          const _EmptyState(
            icon: Icons.inbox_rounded,
            title: 'No tasks in this view',
          )
        else
          ...tasks.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TaskCard(
                task: task,
                controller: widget.controller,
                onEdit: () => _openEditor(task),
              ),
            ),
          ),
      ],
    );
  }

  List<TaskItem> _filteredTasks() {
    switch (_filter) {
      case 'Pending':
        return widget.controller.tasks
            .where((task) => task.status == TaskStatus.pending)
            .toList();
      case 'Completed':
        return widget.controller.completedTasks;
      case 'Missed':
        return widget.controller.missedTasks;
      case 'Repeated':
        return widget.controller.repeatedTasks;
      default:
        return widget.controller.tasks;
    }
  }

  Future<void> _openEditor(TaskItem task) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Edit Task')),
          body: SafeArea(
            child: TaskEditorPage(
              controller: widget.controller,
              existingTask: task,
              embedded: false,
            ),
          ),
        ),
      ),
    );
  }
}

class TaskEditorPage extends StatefulWidget {
  const TaskEditorPage({
    super.key,
    required this.controller,
    this.existingTask,
    this.embedded = true,
  });

  final AppController controller;
  final TaskItem? existingTask;
  final bool embedded;

  @override
  State<TaskEditorPage> createState() => _TaskEditorPageState();
}

class _TaskEditorPageState extends State<TaskEditorPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _categoryController = TextEditingController(text: 'General');

  late DateTime _selectedDateTime;
  TaskPriority _priority = TaskPriority.medium;
  TaskRepeat _repeat = TaskRepeat.none;
  bool _busy = false;

  bool get _isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    final task = widget.existingTask;
    _selectedDateTime =
        task?.scheduledAt ?? DateTime.now().add(const Duration(hours: 2));
    if (task != null) {
      _titleController.text = task.title;
      _categoryController.text = task.category;
      _priority = task.priority;
      _repeat = task.repeat;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
      initialDate: _selectedDateTime,
    );
    if (pickedDate == null || !mounted) {
      return;
    }

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (pickedTime == null) {
      return;
    }

    setState(() {
      _selectedDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _busy = true);
    final task = TaskItem(
      id: widget.existingTask?.id ??
          'task_${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      description: widget.existingTask?.description ?? '',
      scheduledAt: _selectedDateTime,
      priority: _priority,
      category: _categoryController.text.trim(),
      repeat: _repeat,
      status: TaskStatus.pending,
      reminderLeadMinutes: widget.existingTask?.reminderLeadMinutes ??
          widget.controller.settings.defaultReminderMinutes,
      createdAt: widget.existingTask?.createdAt ?? DateTime.now(),
      openCount: widget.existingTask?.openCount ?? 0,
      ignoreCount: widget.existingTask?.ignoreCount ?? 0,
      snoozeCount: widget.existingTask?.snoozeCount ?? 0,
    );
    await widget.controller.addOrUpdateTask(task);
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_isEditing ? 'Task updated' : 'Task added')),
    );
    if (!widget.embedded) {
      Navigator.of(context).pop();
    } else {
      _formKey.currentState?.reset();
      _titleController.clear();
      _categoryController.text = 'General';
      setState(() {
        _priority = TaskPriority.medium;
        _repeat = TaskRepeat.none;
        _selectedDateTime = DateTime.now().add(const Duration(hours: 2));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: <Widget>[
        if (widget.embedded) ...<Widget>[
          const _SectionTitle(
            title: 'Add Task',
          ),
          const SizedBox(height: 18),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Task Title',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter a task title.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _categoryController,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter a category.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: AppPalette.card,
                      child:
                          Icon(Icons.event_rounded, color: AppPalette.textDark),
                    ),
                    title: const Text('Date and time'),
                    subtitle: Text(_dateTimeLabel(_selectedDateTime)),
                    trailing: OutlinedButton(
                      onPressed: _pickDateTime,
                      child: const Text('Select'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Priority',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: TaskPriority.values.map((priority) {
                      return ChoiceChip(
                        label: Text(priority.label),
                        selected: _priority == priority,
                        onSelected: (_) => setState(() => _priority = priority),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  DropdownButtonFormField<TaskRepeat>(
                    value: _repeat,
                    decoration: const InputDecoration(
                      labelText: 'Repeat Option',
                    ),
                    items: TaskRepeat.values
                        .map(
                          (repeat) => DropdownMenuItem<TaskRepeat>(
                            value: repeat,
                            child: Text(repeat.label),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _repeat = value);
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _busy ? null : _saveTask,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                      child: Text(_busy
                          ? 'Saving...'
                          : _isEditing
                              ? 'Update Task'
                              : 'Save Task'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );

    if (widget.embedded) {
      return content;
    }
    return content;
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final user = controller.user;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: <Widget>[
        Text(
          'Profile',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppPalette.card,
                  child: Text(
                    user?.initials ?? 'U',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppPalette.textDark,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        user?.fullName ?? 'Offline User',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(user?.email ?? 'No email saved'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.notifications_active_rounded),
                title: const Text('Settings'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  final updated = await Navigator.of(context).push<AppSettings>(
                    MaterialPageRoute<AppSettings>(
                      builder: (_) =>
                          SettingsScreen(initialSettings: controller.settings),
                    ),
                  );
                  if (updated != null) {
                    await controller.updateSettings(updated);
                  }
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.info_outline_rounded),
                title: const Text('About App'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: 'Minuto',
                    applicationVersion: '1.0.0',
                    applicationIcon: const CircleAvatar(
                      backgroundColor: AppPalette.card,
                      child: Icon(
                        Icons.notifications_active_rounded,
                        color: AppPalette.textDark,
                      ),
                    ),
                    children: const <Widget>[
                      Text(
                        'Minuto is an offline Android app for managing tasks, scheduling reminders, and receiving alarm-style notifications on time.',
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Developers',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: 8),
                      Text('Albadri O. Badung'),
                      Text('Farciana K. Abundi'),
                      Text('Sharifa Jannah A. Sakib'),
                    ],
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout_rounded),
                title: const Text('Logout'),
                onTap: controller.logout,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.controller,
    required this.onEdit,
  });

  final TaskItem task;
  final AppController controller;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final detailItems = <String>[
      _dateTimeLabel(task.scheduledAt),
      task.priority.label,
      task.repeat.label,
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 10, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        task.title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        detailItems.join('  •  '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              height: 1.35,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 110,
                  child: _StatusBadge(status: task.status),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) async {
                    switch (value) {
                      case 'edit':
                        onEdit();
                        return;
                      case 'complete':
                        await controller.toggleTaskCompletion(task, true);
                        return;
                      case 'pending':
                        await controller.toggleTaskCompletion(task, false);
                        return;
                      case 'snooze':
                        await controller.snoozeTask(task);
                        return;
                      case 'delete':
                        await controller.deleteTask(task);
                        return;
                    }
                  },
                  itemBuilder: (context) => <PopupMenuEntry<String>>[
                    const PopupMenuItem<String>(
                      value: 'edit',
                      child: Text('Edit'),
                    ),
                    PopupMenuItem<String>(
                      value: task.status == TaskStatus.completed
                          ? 'pending'
                          : 'complete',
                      child: Text(
                        task.status == TaskStatus.completed
                            ? 'Mark Pending'
                            : 'Mark Completed',
                      ),
                    ),
                    if (task.status != TaskStatus.completed)
                      const PopupMenuItem<String>(
                        value: 'snooze',
                        child: Text('Snooze'),
                      ),
                    const PopupMenuItem<String>(
                      value: 'delete',
                      child: Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: _CompactMeta(
                    icon: Icons.category_rounded,
                    label: task.category,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _CompactMeta(
                    icon: Icons.notifications_rounded,
                    label: '${task.reminderLeadMinutes} min early',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.userName});

  final String userName;

  @override
  Widget build(BuildContext context) {
    final firstName = userName.split(' ').first;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppPalette.surface,
        border: Border.all(color: AppPalette.border),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Hello, $firstName',
            style: const TextStyle(
              color: AppPalette.textLight,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CircleAvatar(
              backgroundColor: color.withOpacity(0.12),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 14),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppPalette.textLight,
              ),
            ),
            const SizedBox(height: 4),
            Text(title),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.headlineMedium,
    );
  }
}

class _TaskPreviewList extends StatelessWidget {
  const _TaskPreviewList({
    required this.tasks,
    required this.controller,
  });

  final List<TaskItem> tasks;
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return const _EmptyState(
        icon: Icons.event_available_rounded,
        title: 'Nothing scheduled here',
      );
    }

    return Column(
      children: tasks
          .map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TaskCard(
                task: task,
                controller: controller,
                onEdit: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: const Text('Edit Task')),
                        body: SafeArea(
                          child: TaskEditorPage(
                            controller: controller,
                            existingTask: task,
                            embedded: false,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          )
          .toList(),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
  });

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: <Widget>[
            CircleAvatar(
              radius: 28,
              backgroundColor: AppPalette.card,
              child: Icon(icon, size: 28, color: AppPalette.textDark),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactMeta extends StatelessWidget {
  const _CompactMeta({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 16, color: AppPalette.primary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.status,
  });

  final TaskStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      TaskStatus.pending => AppPalette.primary,
      TaskStatus.completed => AppPalette.success,
      TaskStatus.missed => AppPalette.danger,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.22)),
      ),
      child: Text(
        status.label,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

String _dateTimeLabel(DateTime value) {
  return DateFormat('MMM d, y • h:mm a').format(value);
}
