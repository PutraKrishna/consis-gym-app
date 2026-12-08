import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';
import '../services/profile_store.dart';

/// Holds the user's display name and avatar path. Falls back to "Putra" when
/// nothing has been saved yet.
class ProfileController extends ChangeNotifier {
  ProfileController({ProfileStore? store})
    : _store = store ?? PrefsProfileStore();

  static const String defaultName = 'Putra';

  final ProfileStore _store;
  String _name = defaultName;
  String? _photoPath;
  bool _loaded = false;
  bool _loading = false;
  bool _disposed = false;

  String get name => _name;
  String? get photoPath => _photoPath;
  bool get loaded => _loaded;
  bool get loading => _loading;

  Future<void> load() async {
    if (_loaded || _loading) return;
    _loading = true;
    final UserProfile? stored = await _store.load();
    if (_disposed) return;
    if (stored != null) {
      final String name = stored.name.trim();
      if (name.isNotEmpty) _name = name;
      _photoPath = stored.photoPath;
    }
    _loaded = true;
    _loading = false;
    notifyListeners();
  }

  Future<void> saveName(String value) async {
    final String trimmed = value.trim();
    if (trimmed.length < 2) return;
    await load();
    if (_disposed) return;
    _name = trimmed;
    notifyListeners();
    await _store.save(UserProfile(name: _name, photoPath: _photoPath));
  }

  Future<void> setPhotoPath(String? path) async {
    await load();
    if (_disposed) return;
    _photoPath = path;
    notifyListeners();
    await _store.save(UserProfile(name: _name, photoPath: _photoPath));
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
