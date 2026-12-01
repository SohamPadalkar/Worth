import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final preferencesProvider = Provider<SharedPreferences>((ref) {
  throw StateError('SharedPreferences has not been initialized.');
});

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

class ThemeModeController extends Notifier<ThemeMode> {
  static const _themeKey = 'worth_theme_mode';

  @override
  ThemeMode build() {
    final preferences = ref.watch(preferencesProvider);

    final savedTheme = preferences.getString(_themeKey);

    return switch (savedTheme) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final preferences = ref.read(preferencesProvider);

    final saved = await preferences.setString(_themeKey, mode.name);

    if (!saved) {
      throw StateError('Could not save theme preference.');
    }

    state = mode;
  }
}
