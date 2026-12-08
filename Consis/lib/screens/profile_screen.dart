import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../core/constants.dart';
import '../core/dimens.dart';
import '../logic/validators.dart';
import '../services/profile_photo_picker.dart';
import '../state/profile_controller.dart';
import '../widgets/app_text_field.dart';
import '../widgets/profile_avatar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.photoPicker});

  /// Injection seam for widget tests.
  final ProfilePhotoPicker? photoPicker;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfilePhotoPicker _picker =
      widget.photoPicker ?? DeviceProfilePhotoPicker();
  final TextEditingController _name = TextEditingController();
  String? _nameError;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  Future<void> _load() async {
    final ProfileController controller = context.read<ProfileController>();
    await controller.load();
    if (!mounted) return;
    setState(() {
      _name.text = controller.name;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final ProfileController controller = context.read<ProfileController>();
    final String? path = await _picker.pick(previousPath: controller.photoPath);
    if (!mounted || path == null) return;
    await controller.setPhotoPath(path);
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _removePhoto() async {
    final ProfileController controller = context.read<ProfileController>();
    await _picker.delete(controller.photoPath);
    await controller.setPhotoPath(null);
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _save() async {
    final String? error = validateProfileName(_name.text);
    setState(() => _nameError = error);
    if (error != null) return;

    setState(() => _saving = true);
    await context.read<ProfileController>().saveName(_name.text);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final ProfileController controller = context.watch<ProfileController>();
    final AppColors colors = context.colors;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.lg,
                AppSpacing.screen,
                AppSpacing.xxl,
              ),
              children: <Widget>[
                Center(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      ProfileAvatar(
                        name: controller.name,
                        photoPath: controller.photoPath,
                        size: 96,
                        onTap: _pickPhoto,
                      ),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: colors.accent,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.surface,
                              width: AppSize.focusRing,
                            ),
                          ),
                          child: Icon(
                            Icons.photo_camera_outlined,
                            size: 15,
                            color: colors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Ketuk foto untuk mengganti',
                  textAlign: TextAlign.center,
                  style: context.type.caption.copyWith(
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    OutlinedButton.icon(
                      onPressed: _pickPhoto,
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: const Text('Ganti foto'),
                    ),
                    if (controller.photoPath != null)
                      TextButton(
                        onPressed: _removePhoto,
                        style: TextButton.styleFrom(
                          foregroundColor: colors.danger,
                        ),
                        child: const Text('Hapus foto'),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                AppTextField(
                  controller: _name,
                  label: 'Nama tampilan',
                  hint: 'Nama kamu',
                  maxLength: kMaxProfileNameLength,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  errorText: _nameError,
                  helperText: 'Nama ini tampil di sapaan Beranda.',
                  onChanged: (_) {
                    if (_nameError != null) setState(() => _nameError = null);
                  },
                  onSubmitted: (_) => _save(),
                ),
              ],
            ),
      bottomNavigationBar: _loading
          ? null
          : SafeArea(
              minimum: EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.xs,
                AppSpacing.screen,
                AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
              ),
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Simpan Profil'),
              ),
            ),
    );
  }
}
