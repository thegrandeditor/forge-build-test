import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/habit.dart';
import '../models/reminder_settings.dart';
import '../services/notification_service.dart';
import '../utils/dates.dart';

/// Null when storage is unavailable on this device.
final sharedPreferencesProvider = Provider<SharedPreferences?>(
  (ref) => throw UnimplementedError('Overridden in main()'),
);

/// The current calendar day, refreshed by AppShell when the date changes.
final todayProvider = StateProvider<DateTime>((ref) => dateOnly(DateTime.now()));

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _key = 'theme_mode_v1';

  /// Dark is the default until the user chooses otherwise.
  @override
  ThemeMode build() {
    final saved = ref.watch(sharedPreferencesProvider)?.getString(_key);
    return saved == ThemeMode.light.name ? ThemeMode.light : ThemeMode.dark;
  }

  Future<void> setDark(bool dark) async {
    final mode = dark ? ThemeMode.dark : ThemeMode.light;
    state = mode;
    try {
      await ref.read(sharedPreferencesProvider)?.setString(_key, mode.name);
    } catch (e) {
      debugPrint('Could not save the theme choice: $e');
    }
  }
}

final habitsProvider =
    NotifierProvider<HabitsNotifier, List<Habit>>(HabitsNotifier.new);

class HabitsNotifier extends Notifier<List<Habit>> {
  static const _key = 'habits_v1';

  @override
  List<Habit> build() {
    final raw = ref.watch(sharedPreferencesProvider)?.getString(_key);
    if (raw == null) return const [];
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .map((e) => Habit.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Could not read saved habits: $e');
      return const [];
    }
  }

  Future<void> add(String name, String emoji) {
    final now = DateTime.now();
    return _save([
      ...state,
      Habit(
        id: now.microsecondsSinceEpoch.toString(),
        name: name,
        emoji: emoji,
        createdAt: now,
      ),
    ]);
  }

  Future<void> edit(String id, String name, String emoji) => _save([
        for (final h in state)
          if (h.id == id) h.copyWith(name: name, emoji: emoji) else h,
      ]);

  Future<void> remove(String id) =>
      _save(state.where((h) => h.id != id).toList());

  Future<void> toggle(String id, DateTime day) async {
    if (dateOnly(day).isAfter(dateOnly(DateTime.now()))) return;
    final key = dateKey(day);
    await _save([
      for (final h in state)
        if (h.id == id)
          h.copyWith(
            completions: h.completions.contains(key)
                ? ({...h.completions}..remove(key))
                : {...h.completions, key},
          )
        else
          h,
    ]);
  }

  Future<void> _save(List<Habit> habits) async {
    state = habits;
    await ref.read(sharedPreferencesProvider)?.setString(
          _key,
          jsonEncode(habits.map((h) => h.toJson()).toList()),
        );
  }
}

final remindersProvider =
    NotifierProvider<RemindersNotifier, ReminderSettings>(
  RemindersNotifier.new,
);

class RemindersNotifier extends Notifier<ReminderSettings> {
  static const _key = 'reminders_v1';

  @override
  ReminderSettings build() {
    final raw = ref.watch(sharedPreferencesProvider)?.getString(_key);
    if (raw == null) return const ReminderSettings();
    try {
      return ReminderSettings.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Could not read reminder settings: $e');
      return const ReminderSettings();
    }
  }

  /// Saves the settings and updates the scheduled notifications.
  Future<void> update(ReminderSettings settings) async {
    state = settings;
    await ref
        .read(sharedPreferencesProvider)
        ?.setString(_key, jsonEncode(settings.toJson()));
    await NotificationService.instance.sync(settings);
  }

  Future<void> resync() async {
    if (!state.enabled) return;
    try {
      await NotificationService.instance.sync(state);
    } catch (e) {
      debugPrint('Could not reschedule reminders: $e');
    }
  }
}
