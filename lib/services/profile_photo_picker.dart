import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Picks a profile photo from the gallery and copies it into the app's
/// documents directory so the path survives cache cleanup.
abstract class ProfilePhotoPicker {
  Future<String?> pick({String? previousPath});

  Future<void> delete(String? path);
}

class DeviceProfilePhotoPicker implements ProfilePhotoPicker {
  DeviceProfilePhotoPicker({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<String?> pick({String? previousPath}) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null) return null;

      final Directory documents = await getApplicationDocumentsDirectory();
      final Directory profileDir = Directory(
        p.join(documents.path, 'profile'),
      );
      await profileDir.create(recursive: true);

      final String extension = p.extension(picked.name).isEmpty
          ? '.jpg'
          : p.extension(picked.name);
      final String target = p.join(
        profileDir.path,
        'avatar_${DateTime.now().millisecondsSinceEpoch}$extension',
      );
      await picked.saveTo(target);
      await delete(previousPath);
      return target;
    } catch (error) {
      debugPrint('ProfilePhotoPicker.pick: $error');
      return null;
    }
  }

  @override
  Future<void> delete(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final File file = File(path);
      if (await file.exists()) await file.delete();
    } catch (error) {
      debugPrint('ProfilePhotoPicker.delete: $error');
    }
  }
}
