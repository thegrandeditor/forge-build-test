import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/providers/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('theme defaults to dark and remembers the choice', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    ProviderContainer launch() {
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      return container;
    }

    final first = launch();
    expect(first.read(themeModeProvider), ThemeMode.dark);
    await first.read(themeModeProvider.notifier).setDark(false);
    expect(first.read(themeModeProvider), ThemeMode.light);

    final second = launch();
    expect(second.read(themeModeProvider), ThemeMode.light);
    await second.read(themeModeProvider.notifier).setDark(true);

    expect(launch().read(themeModeProvider), ThemeMode.dark);
  });
}
