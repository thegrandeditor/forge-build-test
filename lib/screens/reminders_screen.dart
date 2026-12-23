import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/reminder_settings.dart';
import '../providers/providers.dart';
import '../services/notification_service.dart';
import '../theme.dart';
import '../utils/dates.dart';

class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen> {
  bool _busy = false;

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// Runs one notification operation at a time and reports failures.
  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      debugPrint('Reminder action failed: $e');
      _message('Something went wrong with notifications on this device.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _ensurePermission() async {
    final granted = await NotificationService.instance.requestPermission();
    if (!granted) {
      _message('Allow notifications for HabitTracker in your phone settings.');
    }
    return granted;
  }

  Future<void> _save(ReminderSettings settings) =>
      ref.read(remindersProvider.notifier).update(settings);

  Future<void> _setEnabled(bool enabled) => _run(() async {
        if (enabled && !await _ensurePermission()) return;
        await _save(ref.read(remindersProvider).copyWith(enabled: enabled));
      });

  Future<void> _pickTime() async {
    final current = ref.read(remindersProvider);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
    );
    if (picked == null || !mounted) return;
    await _run(
      () => _save(
        ref
            .read(remindersProvider)
            .copyWith(hour: picked.hour, minute: picked.minute),
      ),
    );
  }

  Future<void> _toggleDay(int day) async {
    final settings = ref.read(remindersProvider);
    final days = {...settings.days};
    if (!days.remove(day)) days.add(day);
    if (days.isEmpty) {
      _message('Keep at least one day, or turn reminders off.');
      return;
    }
    await _run(() => _save(settings.copyWith(days: days)));
  }

  Future<void> _sendTest() => _run(() async {
        if (!await _ensurePermission()) return;
        await NotificationService.instance.showTest();
      });

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(remindersProvider);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final time = TimeOfDay(hour: settings.hour, minute: settings.minute);
    final editable = settings.enabled && !_busy;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Reminders',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: context.card,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Habit reminders'),
                  subtitle: const Text('Get a nudge to check off your habits'),
                  value: settings.enabled,
                  onChanged: _busy ? null : _setEnabled,
                ),
                const Divider(height: 1),
                ListTile(
                  enabled: editable,
                  leading: const Icon(Icons.schedule),
                  title: const Text('Time'),
                  trailing: Text(
                    time.format(context),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: settings.enabled ? context.accent : context.muted,
                    ),
                  ),
                  onTap: _pickTime,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Repeat on', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (var day = 1; day <= 7; day++)
                FilterChip(
                  label: Text(kWeekdays[day - 1]),
                  selected: settings.days.contains(day),
                  selectedColor: context.accent.withAlpha(60),
                  checkmarkColor: context.accent,
                  onSelected: editable ? (_) => _toggleDay(day) : null,
                ),
            ],
          ),
          const SizedBox(height: 28),
          OutlinedButton.icon(
            onPressed: _busy ? null : _sendTest,
            icon: const Icon(Icons.send_outlined),
            label: const Text('Send a test notification'),
          ),
          const SizedBox(height: 16),
          Text(
            'Your phone may deliver reminders slightly later to save battery.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: context.muted),
          ),
          const SizedBox(height: 28),
          const Text(
            'Appearance',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Card(
            color: context.card,
            clipBehavior: Clip.antiAlias,
            child: SwitchListTile(
              secondary: Icon(
                isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
              ),
              title: const Text('Dark theme'),
              subtitle: const Text('Turn off to use the light theme'),
              value: isDark,
              onChanged: ref.read(themeModeProvider.notifier).setDark,
            ),
          ),
        ],
      ),
    );
  }
}
