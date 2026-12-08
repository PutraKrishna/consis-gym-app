import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../core/dimens.dart';

/// Circular avatar: the stored photo when the file exists, otherwise the
/// first letter of the display name.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.name,
    this.photoPath,
    this.size = 44,
    this.onTap,
  });

  final String name;
  final String? photoPath;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final String initial = name.trim().isEmpty
        ? '?'
        : String.fromCharCode(name.trim().runes.first).toUpperCase();
    final bool hasPhoto =
        photoPath != null &&
        photoPath!.isNotEmpty &&
        File(photoPath!).existsSync();

    final Widget child = hasPhoto
        ? Image.file(
            File(photoPath!),
            fit: BoxFit.cover,
            width: size,
            height: size,
            errorBuilder: (_, _, _) => _Initial(
              initial: initial,
              size: size,
            ),
          )
        : _Initial(initial: initial, size: size);

    return Semantics(
      button: onTap != null,
      label: 'Foto profil $name',
      child: Material(
        color: colors.surfaceAlt,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.borderInteractive,
                width: AppSize.border,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _Initial extends StatelessWidget {
  const _Initial({required this.initial, required this.size});

  final String initial;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        initial,
        style: context.type.h3.copyWith(
          fontSize: size * 0.4,
          color: context.colors.text,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
