import 'package:consis/logic/one_rep_max.dart';
import 'package:consis/models/set_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('estimateOneRepMax', () {
    test('100 kg × 10 = 133,3', () {
      expect(estimateOneRepMax(100, 10), 133.3);
    });

    test('80 kg × 1 = 80,0 (bukan 1,033 × beban)', () {
      expect(estimateOneRepMax(80, 1), 80.0);
    });

    test('102,5 kg × 8 = 129,8 setelah pembulatan 1 desimal', () {
      expect(estimateOneRepMax(102.5, 8), 129.8);
    });

    test('105 kg × 5 = 122,5', () {
      expect(estimateOneRepMax(105, 5), 122.5);
    });

    test('repetisi 0 dan beban <= 0 melempar ArgumentError', () {
      expect(() => estimateOneRepMax(100, 0), throwsArgumentError);
      expect(() => estimateOneRepMax(0, 10), throwsArgumentError);
      expect(() => estimateOneRepMax(-5, 10), throwsArgumentError);
    });

    test('extension SetEntry.oneRepMax memakai aturan yang sama', () {
      const SetEntry set = SetEntry(setIndex: 1, weightKg: 100, reps: 10);
      expect(set.oneRepMax, 133.3);
      expect(roundTo1(129.84), 129.8);
      expect(roundTo1(129.85), 129.9);
    });
  });
}
