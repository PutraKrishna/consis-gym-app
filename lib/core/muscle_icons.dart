import 'package:material_ui/material_ui.dart';

/// Line icon per muscle group, matching DESIGN.md §7.
IconData muscleGroupIcon(String group) {
  return switch (group) {
    'Dada' => Icons.fitness_center,
    'Punggung' => Icons.accessibility_new,
    'Kaki' => Icons.directions_run,
    'Bahu' => Icons.sports_gymnastics,
    'Lengan' => Icons.front_hand,
    'Perut' => Icons.self_improvement,
    _ => Icons.more_horiz,
  };
}
