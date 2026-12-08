/// The locally stored user profile. There is no account or backend.
class UserProfile {
  const UserProfile({required this.name, this.photoPath});

  final String name;
  final String? photoPath;

  UserProfile copyWith({String? name, String? photoPath, bool clearPhoto = false}) {
    return UserProfile(
      name: name ?? this.name,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
    );
  }
}
