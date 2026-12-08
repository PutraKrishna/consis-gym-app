import '../models/set_entry.dart';

/// Rounds to one decimal, matching the app's display rule (`133,3`).
double roundTo1(double value) => (value * 10).round() / 10;

/// Epley estimate: `weight × (1 + reps / 30)`, rounded to one decimal.
///
/// A single rep is the lifted weight itself, never 1.033 × weight.
///
/// Throws [ArgumentError] when [weightKg] is not positive or [reps] < 1.
double estimateOneRepMax(double weightKg, int reps) {
  if (weightKg <= 0) {
    throw ArgumentError.value(weightKg, 'weightKg', 'Beban harus lebih dari 0');
  }
  if (reps < 1) {
    throw ArgumentError.value(reps, 'reps', 'Repetisi minimal 1');
  }
  if (reps == 1) return roundTo1(weightKg);
  return roundTo1(weightKg * (1 + reps / 30));
}

/// Convenience used by UI and repositories; never persisted.
extension SetEntryX on SetEntry {
  double get oneRepMax => estimateOneRepMax(weightKg, reps);
}
