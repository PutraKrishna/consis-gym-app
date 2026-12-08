import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_profile.dart';

/// Persists the display name and avatar path across launches.
abstract class ProfileStore {
  Future<UserProfile?> load();

  Future<void> save(UserProfile profile);
}

class PrefsProfileStore implements ProfileStore {
  static const String nameKey = 'consis.profile.name.v1';
  static const String photoKey = 'consis.profile.photo.v1';

  @override
  Future<UserProfile?> load() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? name = prefs.getString(nameKey);
      final String? photo = prefs.getString(photoKey);
      if (name == null && photo == null) return null;
      return UserProfile(
        name: name ?? '',
        photoPath: (photo == null || photo.isEmpty) ? null : photo,
      );
    } catch (error) {
      debugPrint('ProfileStore.load: $error');
      return null;
    }
  }

  @override
  Future<void> save(UserProfile profile) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(nameKey, profile.name);
      final String? photo = profile.photoPath;
      if (photo == null || photo.isEmpty) {
        await prefs.remove(photoKey);
      } else {
        await prefs.setString(photoKey, photo);
      }
    } catch (error) {
      debugPrint('ProfileStore.save: $error');
    }
  }
}
