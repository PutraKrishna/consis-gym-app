import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists user-created rest durations (in seconds) across launches.
abstract class RestPresetStore {
  Future<List<int>> load();

  Future<void> save(List<int> seconds);
}

class PrefsRestPresetStore implements RestPresetStore {
  static const String _key = 'consis.custom_rest_presets.v1';

  @override
  Future<List<int>> load() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final List<String>? stored = prefs.getStringList(_key);
      if (stored == null) return const <int>[];
      return stored
          .map(int.tryParse)
          .whereType<int>()
          .toList(growable: false);
    } catch (error) {
      debugPrint('RestPresetStore.load: $error');
      return const <int>[];
    }
  }

  @override
  Future<void> save(List<int> seconds) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _key,
        seconds.map((int value) => value.toString()).toList(growable: false),
      );
    } catch (error) {
      debugPrint('RestPresetStore.save: $error');
    }
  }
}
