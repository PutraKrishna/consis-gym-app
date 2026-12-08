import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import '../services/rest_preset_store.dart';
import '../services/timer_alert.dart';

/// Rest countdown that survives the screen being closed.
///
/// Remaining time is derived from an absolute deadline, so a paused ticker in
/// the background never makes the timer drift.
class RestTimerController extends ChangeNotifier {
  RestTimerController({
    int initialSeconds = kDefaultRestSeconds,
    TimerAlert? alert,
    RestPresetStore? presetStore,
  }) : _presetSeconds = initialSeconds,
       _remainingSeconds = initialSeconds,
       _alert = alert ?? DeviceTimerAlert(),
       _ownsAlert = alert == null,
       _presetStore = presetStore ?? PrefsRestPresetStore();

  final TimerAlert _alert;
  final bool _ownsAlert;
  final RestPresetStore _presetStore;
  List<int> _customPresets = <int>[];
  bool _presetsLoaded = false;
  bool _presetsLoading = false;
  bool _disposed = false;
  Timer? _ticker;
  DateTime? _deadline;
  int _presetSeconds;
  int _remainingSeconds;
  bool _running = false;
  bool _completed = false;

  int get presetSeconds => _presetSeconds;
  int get remainingSeconds => _remainingSeconds;
  bool get running => _running;
  bool get completed => _completed;
  bool get idle => !_running && _remainingSeconds == _presetSeconds && !_completed;

  /// Saved custom durations, ascending, excluding the built-in presets.
  List<int> get customPresets => List<int>.unmodifiable(_customPresets);

  bool get presetsLoaded => _presetsLoaded;

  bool isCustomPreset(int seconds) => _customPresets.contains(seconds);

  /// Loads persisted presets once. Safe to call from every timer entry point.
  Future<void> loadCustomPresets() async {
    if (_presetsLoaded || _presetsLoading) return;
    _presetsLoading = true;
    final List<int> stored = await _presetStore.load();
    if (_disposed) return;
    _customPresets = _sanitise(stored);
    _presetsLoaded = true;
    _presetsLoading = false;
    notifyListeners();
  }

  /// Saves a duration and immediately selects it. Built-in presets are not
  /// duplicated into the custom list.
  Future<void> addCustomPreset(int seconds) async {
    if (seconds < kMinRestSeconds || seconds > kMaxRestSeconds) return;
    await loadCustomPresets();
    if (_disposed) return;

    if (kRestPresets.contains(seconds)) {
      selectPreset(seconds);
      return;
    }
    if (!_customPresets.contains(seconds)) {
      _customPresets = <int>[..._customPresets, seconds]..sort();
      notifyListeners();
      await _presetStore.save(_customPresets);
    }
    if (_disposed) return;
    selectPreset(seconds);
  }

  /// Removes a saved custom duration. If it was active, fall back to 90 s.
  Future<void> removeCustomPreset(int seconds) async {
    await loadCustomPresets();
    if (_disposed || !_customPresets.contains(seconds)) return;
    _customPresets = _customPresets
        .where((int value) => value != seconds)
        .toList(growable: false);
    if (_presetSeconds == seconds) {
      selectPreset(kDefaultRestSeconds);
    } else {
      notifyListeners();
    }
    await _presetStore.save(_customPresets);
  }

  List<int> _sanitise(List<int> values) {
    final Set<int> unique = <int>{
      for (final int value in values)
        if (value >= kMinRestSeconds &&
            value <= kMaxRestSeconds &&
            !kRestPresets.contains(value))
          value,
    };
    final List<int> sorted = unique.toList()..sort();
    return List<int>.unmodifiable(sorted);
  }

  int get elapsedSeconds => _presetSeconds - _remainingSeconds;

  /// 0 → 1 as the rest completes; drives the ring.
  double get progress {
    if (_presetSeconds <= 0) return 0;
    return (elapsedSeconds / _presetSeconds).clamp(0, 1);
  }

  void selectPreset(int seconds) {
    if (seconds <= 0) return;
    _ticker?.cancel();
    _running = false;
    _completed = false;
    _presetSeconds = seconds;
    _remainingSeconds = seconds;
    _deadline = null;
    notifyListeners();
  }

  void start() {
    if (_running) return;
    if (_remainingSeconds <= 0) {
      _remainingSeconds = _presetSeconds;
      _completed = false;
    }
    _running = true;
    _deadline = DateTime.now().add(Duration(seconds: _remainingSeconds));
    _startTicker();
    notifyListeners();
  }

  void pause() {
    if (!_running) return;
    _syncRemaining();
    _running = false;
    _deadline = null;
    _ticker?.cancel();
    _ticker = null;
    notifyListeners();
  }

  void toggle() => _running ? pause() : start();

  void reset() {
    _ticker?.cancel();
    _ticker = null;
    _running = false;
    _completed = false;
    _deadline = null;
    _remainingSeconds = _presetSeconds;
    notifyListeners();
  }

  /// Jumps to the end of the current rest and rings immediately.
  void skip() {
    if (_presetSeconds <= 0) return;
    _remainingSeconds = 0;
    _complete();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
      _syncRemaining();
      if (_remainingSeconds <= 0) {
        _complete();
      } else {
        notifyListeners();
      }
    });
  }

  /// Recomputes remaining time from the deadline so background pauses and
  /// clock changes cannot desynchronise the display.
  void _syncRemaining() {
    final DateTime? deadline = _deadline;
    if (deadline == null) return;
    final int seconds = deadline.difference(DateTime.now()).inSeconds;
    _remainingSeconds = seconds < 0 ? 0 : seconds;
  }

  void _complete() {
    _ticker?.cancel();
    _ticker = null;
    _running = false;
    _completed = true;
    _deadline = null;
    notifyListeners();
    _notifyCompletion();
  }

  Future<void> _notifyCompletion() async {
    await _alert.play();
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    _ticker = null;
    if (_ownsAlert) {
      unawaited(_alert.dispose());
    }
    super.dispose();
  }
}
