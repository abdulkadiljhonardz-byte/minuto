import 'package:flutter/material.dart';
import 'package:intelligent_mobile_based_reminder_system/models/app_settings.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.initialSettings,
  });

  final AppSettings initialSettings;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late double _leadMinutes;
  late int _notificationFrequency;
  late bool _soundEnabled;
  late bool _vibrationEnabled;
  late double _snoozeMinutes;
  late bool _adaptiveEnabled;
  late String _alertTone;

  static const _tones = <String>[
    'Standard Bell',
    'Gentle Chime',
    'Quick Pulse',
  ];

  @override
  void initState() {
    super.initState();
    _leadMinutes = widget.initialSettings.defaultReminderMinutes.toDouble();
    _notificationFrequency = widget.initialSettings.notificationFrequency;
    _soundEnabled = widget.initialSettings.soundEnabled;
    _vibrationEnabled = widget.initialSettings.vibrationEnabled;
    _snoozeMinutes = widget.initialSettings.snoozeMinutes.toDouble();
    _adaptiveEnabled = widget.initialSettings.adaptiveEnabled;
    _alertTone = widget.initialSettings.alertTone;
  }

  void _save() {
    Navigator.of(context).pop(
      AppSettings(
        defaultReminderMinutes: _leadMinutes.round(),
        notificationFrequency: _notificationFrequency,
        soundEnabled: _soundEnabled,
        vibrationEnabled: _vibrationEnabled,
        snoozeMinutes: _snoozeMinutes.round(),
        adaptiveEnabled: _adaptiveEnabled,
        alertTone: _alertTone,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: <Widget>[
          TextButton(
            onPressed: _save,
            child: const Text('Save'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: <Widget>[
          const _SettingsHeader(title: 'Reminders'),
          _SettingsGroup(
            children: <Widget>[
              _SliderSettingTile(
                title: 'Reminder lead time',
                valueLabel: '${_leadMinutes.round()} min before',
                value: _leadMinutes,
                min: 5,
                max: 90,
                divisions: 17,
                onChanged: (value) => setState(() => _leadMinutes = value),
              ),
              _ChoiceSettingTile<int>(
                title: 'Notification frequency',
                valueLabel:
                    '$_notificationFrequency alert${_notificationFrequency == 1 ? '' : 's'}',
                value: _notificationFrequency,
                options: const <int>[1, 2, 3],
                labelBuilder: (value) => '$value alert${value == 1 ? '' : 's'}',
                onSelected: (value) =>
                    setState(() => _notificationFrequency = value),
              ),
              _SliderSettingTile(
                title: 'Snooze duration',
                valueLabel: '${_snoozeMinutes.round()} min',
                value: _snoozeMinutes,
                min: 5,
                max: 30,
                divisions: 5,
                onChanged: (value) => setState(() => _snoozeMinutes = value),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const _SettingsHeader(title: 'Notifications'),
          _SettingsGroup(
            children: <Widget>[
              SwitchListTile(
                value: _soundEnabled,
                onChanged: (value) => setState(() => _soundEnabled = value),
                title: const Text('Sound'),
                subtitle: const Text('Play a tone for reminders'),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              ),
              const Divider(height: 1),
              SwitchListTile(
                value: _vibrationEnabled,
                onChanged: (value) => setState(() => _vibrationEnabled = value),
                title: const Text('Vibration'),
                subtitle: const Text('Vibrate when a reminder appears'),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                title: const Text('Alert tone'),
                subtitle: Text(_alertTone),
                trailing: DropdownButton<String>(
                  value: _alertTone,
                  underline: const SizedBox.shrink(),
                  items: _tones
                      .map(
                        (tone) => DropdownMenuItem<String>(
                          value: tone,
                          child: Text(tone),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _alertTone = value);
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const _SettingsHeader(title: 'Smart behavior'),
          _SettingsGroup(
            children: <Widget>[
              SwitchListTile(
                value: _adaptiveEnabled,
                onChanged: (value) => setState(() => _adaptiveEnabled = value),
                title: const Text('Adaptive reminders'),
                subtitle: const Text(
                  'Increase lead time when reminders are often ignored or snoozed.',
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _SliderSettingTile extends StatelessWidget {
  const _SliderSettingTile({
    required this.title,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String title;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(title)),
              Text(
                valueLabel,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _ChoiceSettingTile<T> extends StatelessWidget {
  const _ChoiceSettingTile({
    required this.title,
    required this.valueLabel,
    required this.value,
    required this.options,
    required this.labelBuilder,
    required this.onSelected,
  });

  final String title;
  final String valueLabel;
  final T value;
  final List<T> options;
  final String Function(T value) labelBuilder;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(title)),
              Text(
                valueLabel,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: options
                .map(
                  (option) => ChoiceChip(
                    label: Text(labelBuilder(option)),
                    selected: option == value,
                    onSelected: (_) => onSelected(option),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
