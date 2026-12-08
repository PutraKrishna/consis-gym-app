import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

/// Plays the rest-finished alert: a bundled alarm tone plus a vibration
/// pattern. Android's [SystemSound] is silent for alerts, so a real audio
/// asset is used, with the system sound as a last-resort fallback.
abstract class TimerAlert {
  Future<void> play();

  Future<void> dispose();
}

class DeviceTimerAlert implements TimerAlert {
  DeviceTimerAlert({AudioPlayer? player})
    : _player = player ?? AudioPlayer();

  final AudioPlayer _player;

  /// Alarm-usage context so the tone is audible on the alarm volume and not
  /// muted by media-only routing.
  static final AudioContext _context = AudioContext(
    android: AudioContextAndroid(
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.alarm,
      audioFocus: AndroidAudioFocus.gainTransientMayDuck,
    ),
  );

  @override
  Future<void> play() async {
    await Future.wait<void>(<Future<void>>[
      _playSound(),
      _vibrate(),
    ]);
  }

  Future<void> _playSound() async {
    try {
      await _player.setAudioContext(_context);
      await _player.play(
        AssetSource('sounds/rest_done.wav'),
        volume: 1,
        mode: PlayerMode.lowLatency,
      );
    } catch (error) {
      debugPrint('TimerAlert sound failed: $error');
      try {
        await SystemSound.play(SystemSoundType.alert);
      } catch (_) {
        // No sound channel (e.g. widget tests): ignore.
      }
    }
  }

  Future<void> _vibrate() async {
    try {
      final bool hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator) {
        await Vibration.vibrate(
          pattern: const <int>[0, 450, 150, 450, 150, 700],
        );
        return;
      }
    } catch (error) {
      debugPrint('TimerAlert vibration failed: $error');
    }
    try {
      await HapticFeedback.heavyImpact();
      await Future<void>.delayed(const Duration(milliseconds: 150));
      await HapticFeedback.heavyImpact();
    } catch (_) {
      // Haptics are unavailable in tests; ignore.
    }
  }

  @override
  Future<void> dispose() => _player.dispose();
}
