import 'package:consis/core/async_state.dart';
import 'package:consis/state/rest_timer_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

void main() {
  group('AsyncState', () {
    test('loading/data/error saling eksklusif', () {
      const AsyncState<int> loading = AsyncLoading<int>();
      const AsyncState<int> data = AsyncData<int>(7);
      const AsyncState<int> error = AsyncError<int>('Gagal');

      expect(loading.isLoading, isTrue);
      expect(loading.hasData, isFalse);
      expect(data.dataOrNull, 7);
      expect(data.hasData, isTrue);
      expect(error.hasError, isTrue);
      expect(error.dataOrNull, isNull);
    });
  });

  group('RestTimerController', () {
    test('default 90 detik, idle dan progress nol', () {
      final RestTimerController timer = RestTimerController(alert: FakeTimerAlert());
      addTearDown(timer.dispose);

      expect(timer.presetSeconds, 90);
      expect(timer.remainingSeconds, 90);
      expect(timer.idle, isTrue);
      expect(timer.running, isFalse);
      expect(timer.progress, 0);
    });

    test('preset mengganti durasi dan mereset status', () {
      final RestTimerController timer = RestTimerController(alert: FakeTimerAlert());
      addTearDown(timer.dispose);

      timer.selectPreset(180);
      expect(timer.presetSeconds, 180);
      expect(timer.remainingSeconds, 180);
      expect(timer.completed, isFalse);
    });

    test('start lalu pause menjaga sisa waktu dan tidak berjalan', () async {
      final RestTimerController timer = RestTimerController(initialSeconds: 120, alert: FakeTimerAlert());
      addTearDown(timer.dispose);

      timer.start();
      expect(timer.running, isTrue);
      timer.pause();
      expect(timer.running, isFalse);
      expect(timer.remainingSeconds, lessThanOrEqualTo(120));
      expect(timer.remainingSeconds, greaterThan(0));
    });

    test('reset mengembalikan ke preset, skip menandai selesai', () {
      final RestTimerController timer = RestTimerController(alert: FakeTimerAlert());
      addTearDown(timer.dispose);

      timer.start();
      timer.reset();
      expect(timer.running, isFalse);
      expect(timer.remainingSeconds, timer.presetSeconds);

      timer.skip();
      expect(timer.completed, isTrue);
      expect(timer.running, isFalse);
      expect(timer.remainingSeconds, 0);
      expect(timer.progress, 1);

      timer.reset();
      expect(timer.completed, isFalse);
      expect(timer.remainingSeconds, 90);
    });
  });
}
