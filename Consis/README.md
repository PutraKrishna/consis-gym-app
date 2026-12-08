# Consis — Flutter app

Aplikasi Flutter **Consis** (catatan latihan gym, 1RM, PR, grafik, timer).
Dokumentasi lengkap, arsitektur, skema DB, dan skrip demo ada di
[README utama](../README.md) dan [DEMO.md](../DEMO.md).

## Quick start

```bash
flutter pub get
flutter run            # Android (sqflite tidak mendukung web)
flutter analyze
flutter test
```

APK: `flutter build apk --release` → `build/app/outputs/flutter-apk/`.

## Struktur singkat

- `lib/core/` — token warna/tema, dimensi, formatter Indonesia, AsyncState, router.
- `lib/models/` — Exercise, WorkoutSession, SetEntry + `fromMap`/`toMap`.
- `lib/logic/` — Epley 1RM, deteksi PR, statistik mingguan, validator (Dart murni).
- `lib/services/` — database sqflite + repository.
- `lib/state/` — controller Provider.
- `lib/screens/` — 6 layar + app shell 3 tab.
- `lib/widgets/` — komponen bersama (chart, badge PR, input inline, state).

## Catatan

- 1RM/PR/volume **tidak disimpan**; dihitung ulang dari set mentah.
- Data contoh hanya dimasukkan lewat tombol "Isi contoh gerakan", tidak
  auto-seed.
- Font Plus Jakarta Sans dibundel di `assets/fonts/` agar demo tetap jalan
  tanpa internet.
