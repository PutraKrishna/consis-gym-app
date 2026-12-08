/// Typed errors repositories can raise, so controllers can map them to
/// friendly Indonesian copy without inspecting database strings.
library;

class DuplicateExerciseNameException implements Exception {
  const DuplicateExerciseNameException(this.name);

  final String name;

  @override
  String toString() => 'DuplicateExerciseNameException($name)';
}

class RepositoryException implements Exception {
  const RepositoryException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => 'RepositoryException: $message';
}
