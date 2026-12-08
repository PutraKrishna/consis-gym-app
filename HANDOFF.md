# HANDOFF — Consis UAS

Thread desain ditutup di sini. Build dikerjakan di thread baru. Dokumen ini adalah ringkasan keputusan yang **sudah dikunci** supaya thread build tidak perlu mengulang diskusi.

## File di folder ini

- `KETENTUAN PROJECT MOBILE.docx` — syarat UAS asli.
- `RANCANGAN.md` — arsitektur, database, aturan bisnis, unit test, checklist.
- `DESIGN.md` — token warna, tipografi, komponen, wireframe, state, aksesibilitas.
- `HANDOFF.md` — file ini.

## Keputusan yang sudah final

- Flutter stable + Dart 3, Material 3.
- State management: **Provider + ChangeNotifier**.
- Database: **sqflite** (`exercises`, `sessions`, `sets`), foreign key cascade.
- Grafik: **fl_chart**.
- Navigasi: **3 tab bawah** — Beranda, Gerakan, Timer. Tanpa FAB, tanpa tab Catat/Riwayat.
- Catat Sesi: aksi utama berupa kartu putih "Catat Latihan" di Beranda; form membuka layar penuh tanpa navbar.
- Riwayat: dibuka dari gerakan/sesi, layar penuh tanpa navbar.
- Tema: **monokrom** gelap default + tema terang. Aksen putih, PR putih + trofi, error satu-satunya merah fungsional.
- Catat Sesi: input beban/repetisi **inline borderless**; kotak (fill + border 1 px + ring 2 px) hanya muncul saat fokus. Tidak ada bottom sheet edit set.
- 1RM selalu **inline**: `133,3 kg`, unit tidak di bawah angka.
- Border semua **1 px**, ikon **1,5 px**, focus ring **2 px**.
- Radius: 16 input/tombol, 20 kartu, 28 sheet; chip/badge pill.
- 1RM/PR/volume **dihitung ulang** dari set mentah, tidak disimpan.
- Epley: `berat × (1 + rep/30)`, 1 desimal; rep 1 = berat. PR = 1RM lebih besar ketat dari semua sebelumnya.
- Data contoh konsisten: 100×10 = 133,3 kg; PR lama 130,0; volume 3 set = 2.325 kg.

## Urutan build yang disarankan

1. `flutter create consis` (subfolder, bukan root dokumen), pasang `provider`, `sqflite`, `path`, `fl_chart`, `intl`, `flutter_localizations`.
2. `core/`: `app_colors.dart`, `dimens.dart`, `app_theme.dart`, `async_state.dart`, `formatters.dart`.
3. `models/`: Exercise, WorkoutSession, SetEntry + fromMap/toMap.
4. `logic/`: one_rep_max, personal_record, stats, validators. Tulis **13 unit test** di sini sebelum UI (termasuk 100×10, 80×1, 120→125 PR, 120→118 bukan PR).
5. `services/`: database_helper + repositories. Seed contoh lewat tombol di empty state, bukan auto-seed.
6. `state/`: ExerciseController, SessionController, HomeController, RestTimerController.
7. Shell + navbar 3 tab, Beranda, Gerakan (CRUD), Form Gerakan.
8. Form Sesi: picker tanggal/gerakan, set rows inline, add/delete, PR banner, timer strip, dock simpan.
9. Riwayat: kartu 1RM terbaik, grafik fl_chart dengan sumbu Y + tombol Lihat data, timeline PR, daftar sesi.
10. Timer tab: ring, preset, kontrol.
11. Empty/loading/error di semua layar data; dark/light; text scale 1.3; semantics.
12. `flutter analyze` bersih, `flutter test`, README + skrip demo.

## Jangan dilakukan di thread build

- Jangan redesign token/warna/navbar tanpa izin; dokumen sudah final.
- Jangan menambah FAB Catat di navbar.
- Jangan mengembalikan input beban ke kotak permanen.
- Jangan menaruh unit `kg` 1RM di baris bawah.
- Jangan memakai border 1,5/2/3 px atau ikon 1,8 px.
- Jangan menyimpan nilai PR di database.

## Prompt untuk thread baru

> Baca `RANCANGAN.md`, `DESIGN.md`, dan `HANDOFF.md` di folder ini. Bangun aplikasi Flutter **Consis** di subfolder `Consis/` mengikuti keputusan yang sudah dikunci: Provider + sqflite + fl_chart, tema monokrom, navbar 3 tab tanpa FAB, Catat Latihan di Beranda, form sesi input inline focus-only, 1RM inline `133,3 kg`, border 1 px/ikon 1,5 px.
>
> Mulai dari scaffold, theme/token, model, database, logic + 13 unit test. Setelah logic lulus, lanjut Beranda + navbar, CRUD gerakan, form sesi, riwayat + grafik, timer, lalu state kosong/loading/error. Jangan redesign; tanyakan hanya jika ada blocker. Akhiri dengan `flutter analyze` bersih dan `flutter test` lulus.

## Definition of done

- 6 layar + navigasi berjalan; data persist setelah app ditutup.
- CRUD gerakan dan sesi; validasi form jelas.
- Grafik 1RM + PR benar; edit/hapus set membuat PR dihitung ulang.
- Semua state (kosong/loading/error) ada.
- `flutter analyze` tanpa error; minimal 13 test lulus.
- Tema gelap/terang dan text scale 1.3 tidak memotong layout.
