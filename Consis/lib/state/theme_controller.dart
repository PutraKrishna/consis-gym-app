import 'package:material_ui/material_ui.dart';

import '../services/theme_store.dart';

/// App-wide light/dark mode. Dark is the default (Consis' primary look).
class ThemeController extends ChangeNotifier {
  ThemeController({ThemeStore? store, ThemeMode initial = ThemeMode.dark})
    : _store = store ?? PrefsThemeStore(),
      _mode = initial == ThemeMode.light ? ThemeMode.light : ThemeMode.dark;

  final ThemeStore _store;
  ThemeMode _mode;
  bool _loaded = false;

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;
  bool get loaded => _loaded;

  Future<void> load() async {
    if (_loaded) return;
    final ThemeMode? stored = await _store.load();
    if (stored != null) _mode = stored;
    _loaded = true;
    notifyListeners();
  }

  Future<void> toggle() => setMode(isDark ? ThemeMode.light : ThemeMode.dark);

  Future<void> setMode(ThemeMode mode) async {
    final ThemeMode next = mode == ThemeMode.light
        ? ThemeMode.light
        : ThemeMode.dark;
    if (next == _mode) return;
    _mode = next;
    notifyListeners();
    await _store.save(_mode);
  }
}
