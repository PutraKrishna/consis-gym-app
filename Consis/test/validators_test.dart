import 'package:consis/logic/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validasi form', () {
    test('nama gerakan kosong, minimal 2, maksimal 60', () {
      expect(validateExerciseName(''), 'Nama gerakan wajib diisi');
      expect(validateExerciseName('  '), 'Nama gerakan wajib diisi');
      expect(validateExerciseName('A'), 'Minimal 2 karakter');
      expect(validateExerciseName('a' * 61), 'Maksimal 60 karakter');
      expect(validateExerciseName('Bench Press'), isNull);
    });

    test('kelompok otot wajib dari daftar', () {
      expect(validateMuscleGroup(null), 'Pilih kelompok otot');
      expect(validateMuscleGroup('Sayap'), 'Pilih kelompok otot');
      expect(validateMuscleGroup('Dada'), isNull);
    });

    test('tanggal besok ditolak, hari ini dan lampau diterima', () {
      final DateTime today = DateTime(2026, 12, 8);
      expect(
        validateSessionDate(DateTime(2026, 12, 9), today: today),
        'Tanggal tidak boleh di masa depan',
      );
      expect(validateSessionDate(DateTime(2026, 12, 8), today: today), isNull);
      expect(validateSessionDate(DateTime(2026, 12, 1), today: today), isNull);
      expect(validateSessionDate(null, today: today), 'Pilih tanggal sesi');
    });

    test('beban harus angka > 0 dan menerima koma desimal', () {
      expect(validateWeight(''), 'Beban harus angka lebih dari 0');
      expect(validateWeight('abc'), 'Beban harus angka lebih dari 0');
      expect(validateWeight('0'), 'Beban harus angka lebih dari 0');
      expect(validateWeight('-5'), 'Beban harus angka lebih dari 0');
      expect(validateWeight('102,5'), isNull);
      expect(validateWeight('600'), isNull);
      expect(validateWeight('601'), 'Beban maksimal 600 kg');
      expect(parseWeight('102,5'), 102.5);
    });

    test('repetisi wajib bilangan bulat 1–100', () {
      expect(validateReps('0'), 'Repetisi harus 1–100');
      expect(validateReps('101'), 'Repetisi harus 1–100');
      expect(validateReps('2,5'), 'Repetisi harus 1–100');
      expect(validateReps('10'), isNull);
      expect(validateReps('1'), isNull);
    });

    test('minimal 1 set dan catatan maksimal 200 karakter', () {
      expect(validateSetCount(0), 'Tambahkan minimal 1 set');
      expect(validateSetCount(3), isNull);
      expect(validateNote('a' * 201), 'Catatan maksimal 200 karakter');
      expect(validateNote('a' * 200), isNull);
      expect(validateNote(null), isNull);
    });
  });
}
