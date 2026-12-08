import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores the explicit light/dark choice. `ThemeMode.system` is not persisted;
/// the toggle is binary.
abstract class ThemeStore {
  Future<ThemeMode?> load();

  Future<void> save(ThemeMode mode);
}

class PrefsThemeStore implements ThemeStore {
  static const String _key = 'consis.theme_mode.v1';

  @override
  Future<ThemeMode?> load() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? value = prefs.getString(_key);
      return switch (value) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => null,
      };
    } catch (error) {
      debugPrint('ThemeStore.load: $error');
      return null;
    }
  }

  @override
  Future<void> save(ThemeMode mode) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, mode == ThemeMode.light ? 'light' : 'dark');
    } catch (error) {
      debugPrint('ThemeStore.save: $error');
    }
  }
}
