import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:worth/features/settings/settings_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Default theme is dark', () async {
    SharedPreferences.setMockInitialValues({});

    final preferences = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(preferences)],
    );

    addTearDown(container.dispose);

    expect(container.read(themeModeProvider), ThemeMode.dark);
  });

  test('Saved light theme is restored', () async {
    SharedPreferences.setMockInitialValues({'worth_theme_mode': 'light'});

    final preferences = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(preferences)],
    );

    addTearDown(container.dispose);

    expect(container.read(themeModeProvider), ThemeMode.light);
  });

  test('Theme changes are persisted', () async {
    SharedPreferences.setMockInitialValues({});

    final preferences = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(preferences)],
    );

    addTearDown(container.dispose);

    await container
        .read(themeModeProvider.notifier)
        .setThemeMode(ThemeMode.system);

    expect(container.read(themeModeProvider), ThemeMode.system);

    expect(preferences.getString('worth_theme_mode'), 'system');
  });
}
