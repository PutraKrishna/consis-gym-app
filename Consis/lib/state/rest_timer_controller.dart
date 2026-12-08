import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import '../services/timer_alert.dart';

/// Rest countdown that survives the screen being closed.
///
/// Remaining time is derived from an absolute deadline, so a paused ticker in
/// the background never makes the timer drift.
class RestTimerController extends ChangeNotifier {
  RestTimerController({
    int initialSeconds = kDefaultRestSeconds,
    TimerAlert? alert,
  }) : _presetSeconds = initialSeconds,
       _remainingSeconds = initialSeconds,
       _alert = alert ?? DeviceTimerAlert(),
       _ownsAlert = alert == null;

  final TimerAlert _alert;
  final bool _ownsAlert;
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
    _ticker?.cancel();
    _ticker = null;
    if (_ownsAlert) {
      unawaited(_alert.dispose());
    }
    super.dispose();
  }
}
