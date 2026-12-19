/// The locally stored user profile. There is no account or backend.
class UserProfile {
  const UserProfile({required this.name, this.photoPath});

  final String name;
  final String? photoPath;

  factory UserProfile.fromMap(Map<String, Object?> map) {
    final String? photo = map['photo_path'] as String?;
    return UserProfile(
      name: map['name'] as String? ?? '',
      photoPath: (photo == null || photo.isEmpty) ? null : photo,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'name': name,
      'photo_path': photoPath,
    };
  }

  UserProfile copyWith({String? name, String? photoPath, bool clearPhoto = false}) {
    return UserProfile(
      name: name ?? this.name,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
    );
  }
}
