import 'package:consis/models/date_only.dart';
import 'package:consis/models/exercise.dart';
import 'package:consis/models/set_entry.dart';
import 'package:consis/models/user_profile.dart';
import 'package:consis/models/workout_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('model mapping', () {
    test('Exercise round-trip mempertahankan semua field', () {
      final Exercise exercise = Exercise(
        id: 7,
        name: 'Bench Press',
        muscleGroup: 'Dada',
        createdAt: DateTime(2026, 12, 8, 14, 30, 15),
      );

      expect(Exercise.fromMap(exercise.toMap()), exercise);
    });

    test('WorkoutSession round-trip mempertahankan tanggal saja + note null', () {
      final WorkoutSession session = WorkoutSession(
        id: 3,
        exerciseId: 7,
        date: DateTime(2026, 12, 8),
        createdAt: DateTime(2026, 12, 8, 16, 5),
      );

      final WorkoutSession decoded = WorkoutSession.fromMap(session.toMap());
      expect(decoded, session);
      expect(decoded.note, isNull);
      expect(decoded.toMap()['date'], '2026-12-08');
    });

    test('SetEntry round-trip mempertahankan beban desimal dan index', () {
      const SetEntry set = SetEntry(
        id: 11,
        sessionId: 3,
        setIndex: 2,
        weightKg: 102.5,
        reps: 8,
      );

      expect(SetEntry.fromMap(set.toMap()), set);
    });

    test('Session membawa set hasil join repository', () {
      const SetEntry set = SetEntry(
        id: 11,
        sessionId: 3,
        setIndex: 1,
        weightKg: 100,
        reps: 10,
      );
      final WorkoutSession session = WorkoutSession(
        id: 3,
        exerciseId: 7,
        date: DateTime(2026, 12, 8),
        sets: const <SetEntry>[set],
        createdAt: DateTime(2026, 12, 8, 16, 5),
      );

      expect(session.volume, 1000);
      expect(session.copyWith(sets: const <SetEntry>[]).volume, 0);
    });

    test('UserProfile round-trip mempertahankan nama dan foto', () {
      const UserProfile profile = UserProfile(
        name: 'Putra Krishna',
        photoPath: '/data/user/0/app/files/avatar.jpg',
      );
      final UserProfile decoded = UserProfile.fromMap(profile.toMap());
      expect(decoded.name, profile.name);
      expect(decoded.photoPath, profile.photoPath);
      expect(UserProfile.fromMap(const <String, Object?>{}).photoPath, isNull);
    });

    test('date_only memformat dan mem-parse tanpa menggeser hari', () {
      final DateTime date = DateTime(2026, 1, 5, 23, 59);
      expect(formatDateOnly(date), '2026-01-05');
      expect(parseDateOnly('2026-01-05'), DateTime(2026, 1, 5));
      expect(dateOnly(date), DateTime(2026, 1, 5));
    });
  });
}
