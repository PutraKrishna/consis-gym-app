import 'package:consis/core/app_theme.dart';
import 'package:consis/screens/profile_screen.dart';
import 'package:consis/services/profile_photo_picker.dart';
import 'package:consis/state/profile_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'support/fakes.dart';

class FakePhotoPicker implements ProfilePhotoPicker {
  FakePhotoPicker({this.nextPath});

  String? nextPath;
  final List<String?> deleted = <String?>[];

  @override
  Future<String?> pick({String? previousPath}) async => nextPath;

  @override
  Future<void> delete(String? path) async => deleted.add(path);
}

Widget host(ProfileController controller, ProfilePhotoPicker picker) {
  return ChangeNotifierProvider<ProfileController>.value(
    value: controller,
    child: MaterialApp(
      theme: AppTheme.dark,
      home: Builder(
        builder: (BuildContext context) {
          return Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => ProfileScreen(photoPicker: picker),
                  ),
                ),
                child: const Text('Buka Profil'),
              ),
            ),
          );
        },
      ),
    ),
  );
}

Future<void> openProfile(WidgetTester tester) async {
  await tester.tap(find.text('Buka Profil'));
  await tester.pumpAndSettle();
}

void main() {
  test('profil default Putra, simpan nama dan foto bertahan', () async {
    final MemoryProfileStore store = MemoryProfileStore();
    final ProfileController controller = ProfileController(store: store);
    addTearDown(controller.dispose);

    await controller.load();
    expect(controller.name, 'Putra');
    expect(controller.photoPath, isNull);

    await controller.saveName('  Rina  ');
    expect(controller.name, 'Rina');
    expect(store.saved?.name, 'Rina');

    await controller.setPhotoPath('/tmp/avatar.jpg');
    expect(store.saved?.photoPath, '/tmp/avatar.jpg');

    final ProfileController reloaded = ProfileController(store: store);
    addTearDown(reloaded.dispose);
    await reloaded.load();
    expect(reloaded.name, 'Rina');
    expect(reloaded.photoPath, '/tmp/avatar.jpg');
  });

  testWidgets('form profil memvalidasi nama dan menyimpannya', (tester) async {
    tester.view.physicalSize = const Size(420, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final MemoryProfileStore store = MemoryProfileStore();
    final ProfileController controller = ProfileController(store: store);
    addTearDown(controller.dispose);
    final FakePhotoPicker picker = FakePhotoPicker();

    await tester.pumpWidget(host(controller, picker));
    await openProfile(tester);
    expect(find.text('Profil'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.text('Simpan Profil'));
    await tester.pump();
    expect(find.text('Nama wajib diisi'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Rina');
    await tester.tap(find.text('Simpan Profil'));
    await tester.pumpAndSettle();

    expect(controller.name, 'Rina');
    expect(store.saved?.name, 'Rina');
    expect(find.text('Buka Profil'), findsOneWidget);
  });

  testWidgets('ganti dan hapus foto profil', (tester) async {
    tester.view.physicalSize = const Size(420, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final MemoryProfileStore store = MemoryProfileStore();
    final ProfileController controller = ProfileController(store: store);
    addTearDown(controller.dispose);
    final FakePhotoPicker picker = FakePhotoPicker(
      nextPath: '/tmp/consis-avatar.jpg',
    );

    await tester.pumpWidget(host(controller, picker));
    await openProfile(tester);

    await tester.tap(find.text('Ganti foto'));
    await tester.pumpAndSettle();
    expect(controller.photoPath, '/tmp/consis-avatar.jpg');
    expect(store.saved?.photoPath, '/tmp/consis-avatar.jpg');
    expect(find.text('Hapus foto'), findsOneWidget);

    await tester.tap(find.text('Hapus foto'));
    await tester.pumpAndSettle();
    expect(controller.photoPath, isNull);
    expect(picker.deleted, <String?>['/tmp/consis-avatar.jpg']);
    expect(find.text('Hapus foto'), findsNothing);
  });
}
