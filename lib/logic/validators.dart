import '../core/constants.dart';
import '../models/date_only.dart';

/// Parses an Indonesian-friendly weight (`102,5` or `102.5`), or null.
double? parseWeight(String? raw) {
  if (raw == null) return null;
  final String normalised = raw.trim().replaceAll(',', '.');
  if (normalised.isEmpty) return null;
  return double.tryParse(normalised);
}

/// Returns an error message in Bahasa Indonesia, or null when valid.
String? validateExerciseName(String? value) {
  final String name = (value ?? '').trim();
  if (name.isEmpty) return 'Nama gerakan wajib diisi';
  if (name.length < 2) return 'Minimal 2 karakter';
  if (name.length > kMaxExerciseNameLength) {
    return 'Maksimal $kMaxExerciseNameLength karakter';
  }
  return null;
}

String? validateProfileName(String? value) {
  final String name = (value ?? '').trim();
  if (name.isEmpty) return 'Nama wajib diisi';
  if (name.length < 2) return 'Minimal 2 karakter';
  if (name.length > kMaxProfileNameLength) {
    return 'Maksimal $kMaxProfileNameLength karakter';
  }
  return null;
}

String? validateMuscleGroup(String? value) {  final String group = (value ?? '').trim();
  if (group.isEmpty || !kMuscleGroups.contains(group)) {
    return 'Pilih kelompok otot';
  }
  return null;
}

/// Session dates may be today or earlier, never in the future.
String? validateSessionDate(DateTime? value, {DateTime? today}) {
  if (value == null) return 'Pilih tanggal sesi';
  final DateTime reference = dateOnly(today ?? DateTime.now());
  if (dateOnly(value).isAfter(reference)) {
    return 'Tanggal tidak boleh di masa depan';
  }
  return null;
}

String? validateWeight(String? value) {
  final double? weight = parseWeight(value);
  if (weight == null) return 'Beban harus angka lebih dari 0';
  if (weight <= 0) return 'Beban harus angka lebih dari 0';
  if (weight > 600) return 'Beban maksimal 600 kg';
  return null;
}

String? validateReps(String? value) {
  final int? reps = int.tryParse((value ?? '').trim());
  if (reps == null || reps < 1 || reps > 100) return 'Repetisi harus 1–100';
  return null;
}

String? validateSetCount(int count) {
  if (count < 1) return 'Tambahkan minimal 1 set';
  return null;
}

String? validateNote(String? value) {
  if (value == null) return null;
  if (value.runes.length > kMaxSessionNoteLength) {
    return 'Catatan maksimal $kMaxSessionNoteLength karakter';
  }
  return null;
}
