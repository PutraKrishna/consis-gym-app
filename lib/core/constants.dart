/// Static app constants that are not design tokens.
library;

/// Muscle groups offered by the exercise form. Order matters in the UI.
const List<String> kMuscleGroups = <String>[
  'Dada',
  'Punggung',
  'Kaki',
  'Bahu',
  'Lengan',
  'Perut',
  'Lainnya',
];

/// Default rest duration in seconds.
const int kDefaultRestSeconds = 90;

/// Rest presets shown as chips on the timer tab.
const List<int> kRestPresets = <int>[60, 90, 120, 180];

/// Minimum custom rest duration the user can set.
const int kMinRestSeconds = 10;

/// Maximum custom rest duration (60 minutes).
const int kMaxRestSeconds = 3600;

/// Maximum note length on a session.
const int kMaxSessionNoteLength = 200;

/// Maximum exercise name length.
const int kMaxExerciseNameLength = 60;

/// Maximum display name length on the profile.
const int kMaxProfileNameLength = 40;

/// Demo exercises the empty state can insert on demand. Never auto-seeded.
const List<({String name, String muscleGroup})> kExampleExercises =
    <({String name, String muscleGroup})>[
      (name: 'Bench Press', muscleGroup: 'Dada'),
      (name: 'Squat', muscleGroup: 'Kaki'),
      (name: 'Deadlift', muscleGroup: 'Punggung'),
      (name: 'Overhead Press', muscleGroup: 'Bahu'),
      (name: 'Barbell Row', muscleGroup: 'Punggung'),
      (name: 'Pull-up', muscleGroup: 'Punggung'),
    ];
