# Cheat Sheet UAS — Consis

Ringkasan materi untuk QnA, demo, dan perubahan aturan kecil saat UAS.

## 1. Identitas & pitch singkat

- **Aplikasi:** Consis — Latih. Catat. Konsisten.
- **Nama / NIM:** I Made Putra Krishna / 2401020040
- **Kelas / Prodi:** IF Pagi 2 / Teknik Informatika
- **Mata kuliah / Dosen:** Pemrograman Mobile / Ida Bagus Kresna Sudiatmika
- **Repo (public):** https://github.com/PutraKrishna/consis-gym-app
- **Stack:** Flutter stable 3.47.9, Dart 3.14.0, Material 3, Provider +
  ChangeNotifier, `sqflite`, `fl_chart`, `shared_preferences`, `intl` (`id_ID`),
  `audioplayers`, `vibration`, `image_picker`, `path_provider`.

Pitch 20 detik: Consis mencatat latihan beban per gerakan dan per set, menghitung
estimasi 1RM dengan rumus Epley, menandai Personal Record secara kronologis,
menampilkan grafik perkembangan 1RM, dan menyimpan semuanya lokal di perangkat
tanpa backend/login/internet.

## 2. Arsitektur

```
Screens / Widgets
      │ baca state, panggil method controller
      ▼
Controllers (Provider + ChangeNotifier) + AsyncState
      │ load / save / delete
      ▼
Repositories (Exercise, Session, Profile, Theme, RestPreset)
      │
      ├── sqflite  → consis.db (exercises, sessions, sets)
      └── shared_preferences (profil, tema, preset timer custom)
      ▲
Models (Exercise, WorkoutSession, SetEntry, UserProfile)
Logic murni (Dart tanpa widget): one_rep_max, personal_record, stats, validators
```

Aturan penting:

- **1RM, PR, dan volume tidak pernah disimpan di database.** Semuanya dihitung
  ulang dari set mentah, jadi edit/hapus set otomatis memperbaiki PR dan grafik.
- Widget tidak menyentuh database. Widget hanya baca state dan memanggil
  controller.
- `lib/logic/` bebas Flutter dan database sehingga bisa diuji murni.
- Semua tanggal sesi dinormalisasi ke tanggal saja (`date_only.dart`).

## 3. Folder & file kunci

| Lokasi | Isi |
|---|---|
| `lib/core/` | `app_colors`, `dimens`, `app_theme`, `async_state`, `constants`, `formatters`, `app_router`, `muscle_icons` |
| `lib/models/` | `exercise`, `workout_session`, `set_entry`, `user_profile`, `date_only` — semua punya `fromMap`/`toMap` |
| `lib/logic/` | `one_rep_max` (Epley), `personal_record` (PR), `stats` (volume, mingguan, grafik, heatmap), `validators` |
| `lib/services/` | `database_helper`, `exercise_repository`, `session_repository`, `profile_store`, `theme_store`, `rest_preset_store`, `timer_alert`, `profile_photo_picker` |
| `lib/state/` | `exercise_controller`, `home_controller`, `session_controller`, `rest_timer_controller`, `profile_controller`, `theme_controller` |
| `lib/screens/` | `app_shell`, `home_screen`, `exercise_list_screen`, `exercise_form_screen`, `session_form_screen`, `exercise_history_screen`, `rest_timer_screen`, `profile_screen` |
| `lib/widgets/` | `empty_state`, `error_state`, `skeleton`, `one_rm_chart`, `sparkline`, `consistency_heatmap`, `press_scale`, `pr_badge`, `theme_toggle`, `inline_number_field`, `timer_ring_glow`, dll. |
| `test/` | 97 test (unit + widget + database + text scale) |
| `docs/` | `RANCANGAN.md`, `DESIGN.md`, `HANDOFF.md`, `BACKLOG.md`, `screenshots/` |

## 4. Aturan bisnis (hafalkan)

- **Epley:** `1RM = beban × (1 + repetisi / 30)`, dibulatkan **1 angka desimal**.
  `lib/logic/one_rep_max.dart`: `roundTo1(value) => (value * 10).round() / 10`.
- **Repetisi 1:** `1RM = beban` (bukan 1,033 × beban).
- **PR:** 1RM set **lebih besar ketat** dari semua 1RM sebelumnya untuk gerakan
  yang sama. Seri bukan PR. Set pertama adalah baseline PR.
- **Urutan kronologis:** tanggal → `created_at` → `set_index`.
  - `analyzePerformance` untuk deretan set.
  - `analyzeSessions` untuk satu sesi (satu titik grafik, `hasPr` per sesi).
  - `prTimeline` untuk daftar rekor.
- **Volume sesi:** `Σ beban × rep`. Volume mingguan Senin–Minggu.
  - Minggu berjalan dibagi `dailyVolume` 7 hari; Beranda hanya menampilkan
    Senin–hari ini (`elapsedDailyVolume`) agar hari yang belum terjadi tidak
    menggambar 0.
  - Delta mingguan: `(volume - previousVolume) / previousVolume × 100`.
- **Validasi:** beban 0 < x ≤ 600 kg; repetisi 1–100; tanggal ≤ hari ini;
  nama gerakan 2–60 karakter; catatan ≤ 200; nama profil 2–40; nama gerakan
  unik case-insensitive (`COLLATE NOCASE UNIQUE`).
- **Timer:** default 90 d; preset 60/90/120/180; custom 10–3600 d; detik 0–59;
  remaining dihitung dari absolute deadline agar tidak drift saat background.
- **Format Indonesia:** desimal koma, ribuan titik; 1RM selalu satu desimal
  (`133,3 kg`); volume `2.755 kg` (atau ton mulai 100.000 kg).

## 5. Database

`lib/services/database_helper.dart`, `consis.db`, schema v1:

```sql
exercises(id, name UNIQUE COLLATE NOCASE, muscle_group, created_at)
sessions(id, exercise_id → exercises ON DELETE CASCADE, date, note, created_at)
sets(id, session_id → sessions ON DELETE CASCADE, set_index,
     weight_kg REAL CHECK > 0, reps INTEGER CHECK 1..100)
```

- `PRAGMA foreign_keys = ON` di `onConfigure`.
- Index: `(exercise_id, date)` di `sessions`, `(session_id)` di `sets`.
- Simpan sesi + set dalam **satu transaksi** (`SqliteSessionRepository.save`).
- Edit sesi: update session, hapus set lama, insert ulang set baru.
- Hapus gerakan: cascade ke semua sesi + set.

## 6. State management

- `AsyncState<T>` = `AsyncLoading` / `AsyncData` / `AsyncError`.
- `ExerciseController` — daftar gerakan + ringkasan (best 1RM, jumlah sesi),
  search/filter, `save`, `delete`, `seedExamples`.
- `HomeController` — load semua data, bangun `WeeklyStats`, heatmap 52 minggu,
  `latestPr`, `recentSessions`.
- `SessionController` — riwayat per gerakan (`ExerciseHistory`), `save` dengan
  hasil `prImproved` kronologis, `delete`, `bestBeforeSession` (ambang PR untuk
  form sesuai posisi tanggal → created_at).
- `RestTimerController` — countdown, preset, custom preset persistence.
- `ProfileController` — nama + foto profil.
- `ThemeController` — mode gelap/terang persisted.
- Provider diset di `lib/app.dart` dengan `MultiProvider`.

## 7. Navigasi & layar

- `AppShell`: 3 tab **Beranda, Gerakan, Timer** (`IndexedStack` + navbar),
  tanpa FAB. Tab ulang memicu reload controller.
- Beranda → Catat/Edit Sesi (`SessionFormScreen`), Riwayat (`ExerciseHistoryScreen`),
  Profil (`ProfileScreen`), quick action ke Gerakan/Timer.
- Gerakan → menu item: Edit / Hapus gerakan; tap tile → Riwayat; FAB `+ Gerakan`
  → `ExerciseFormScreen`.
- Riwayat → Edit/Hapus sesi, `Catat sesi lain`, `Lihat data` bottom sheet.
- Transisi halaman: `AppRouter.fadeThrough` (220 ms), menghormati reduced motion.
- Empty/loading/error tersedia di Beranda, Gerakan, Riwayat:
  `EmptyState`, `Skeleton*`, `ErrorState` + tombol **Coba lagi**.

## 8. Data demo yang sekarang ada di HP

- 7 gerakan: Barbell Row, Bench Press, Deadlift, Dumbbell Curl (custom),
  Overhead Press, Pull-up, Squat.
- 10 sesi, 18 set, 6 hari latihan; volume minggu ini 7.092 kg (+647%), 8 sesi,
  16 set, 8 PR.
- Bench Press: 70×5 (81,7) → 75×5 (87,5) → 80×5 (93,3 PR).
- Squat: 100×5 (116,7) → 105×5 (122,5 PR).
- Deadlift: 120×5 (140,0) → 135×5 (157,5 PR).
- Overhead Press 40×8 (50,7 PR), Barbell Row 60×10 (80,0 PR),
  Dumbbell Curl 14×12 (19,6 PR), Pull-up 0 sesi (empty state).
- Profil: Putra Krishna + foto; tema gelap default.
- Reset bersih: `adb shell pm clear com.putrakrishna.consis` (kalau mau demo
  dari empty state; data demo di HP akan hilang).

## 9. Alur demo yang disarankan (6 menit)

Ikuti `DEMO.md`, ringkasnya:

1. Buka Beranda: tunjukkan volume, sparkline, kartu **Catat Latihan**, heatmap.
2. Gerakan: daftar + pencarian + filter kelompok otot; tambah gerakan baru,
   coba duplikat `bench press` → error inline "Nama gerakan sudah ada"; edit/hapus.
3. Catat sesi Bench Press 80×5 → 1RM inline `93,3 kg`, badge PR, Potensi PR;
   tambah set; simpan → snackbar "PR baru".
4. Catat sesi kedua 100×10 → `133,3 kg` PR; lalu 80×1 → `80,0 kg` bukan PR;
   tunjukkan prefill "Sama seperti terakhir".
5. Riwayat Bench Press: 1RM terbaik, grafik fl_chart dengan sumbu Y + label
   terakhir, filter 1B/3B/1T/Semua, **Lihat data**, timeline rekor, daftar sesi.
6. Edit sesi lama (mis. 80×5 → 105×10) → PR pindah, grafik naik; hapus sesi →
   PR kembali. (Menunjukkan 1RM/PR dihitung ulang dari set mentah.)
7. Timer: preset 60 d, mulai (ring + glow), pause/reset, skip → selesai; ketuk
   angka waktu untuk custom menit/detik, simpan pill, hapus pill.
8. Profil: ganti nama/foto; toggle tema gelap/terang; force-stop lalu buka lagi
   untuk menunjukkan persistensi profil, tema, dan data.

## 10. Bank QnA yang paling mungkin

**Q: Kenapa 1RM/PR tidak disimpan di tabel?**
A: Agar tidak ada data basi. Semua turunan dihitung dari set mentah; edit/hapus
otomatis mengoreksi PR, grafik, volume, dan badge.

**Q: Bagaimana PR untuk sesi yang tanggalnya diisi mundur?**
A: Analisis selalu kronologis tanggal → `created_at`. `bestBeforeSession`
menghitung ambang PR hanya dari sesi yang berada sebelum posisi sesi baru/diedit;
form, snackbar, dan Riwayat memakai analisis yang sama.

**Q: Kenapa `created_at` dipakai tie-breaker?**
A: Kalau ada dua sesi di tanggal sama, urutan dibuat deterministik: yang dibuat
lebih dulu diproses lebih dulu.

**Q: Kenapa set pertama dianggap PR?**
A: Sebagai baseline; belum ada 1RM sebelumnya, jadi set pertama memegang rekor
pertama. Setelah itu hanya 1RM yang lebih tinggi ketat yang PR.

**Q: Bagaimana data tetap ada setelah app ditutup?**
A: Sesi/set/gerakan di `sqflite`; profil, tema, preset custom timer di
`shared_preferences`. Persistensi diuji di `database_helper_test` dan sudah
diverifikasi dengan force-stop/restart di HP.

**Q: Apa bedanya `Exercise` dan `ExerciseSummary`?**
A: `Exercise` model data mentah (id, name, muscleGroup, createdAt).
`ExerciseSummary` adalah view model dari `ExerciseController` yang membawa
best 1RM dan jumlah sesi hasil agregasi.

**Q: Bagaimana transaksi menyimpan sesi + set?**
A: `SqliteSessionRepository.save` membungkus insert/update session, hapus set
lama (saat edit), dan insert set baru dalam `db.transaction`.

**Q: Bagaimana error state dan loading state ditangani?**
A: Controller menyimpan `AsyncLoading` saat load, `AsyncData` saat sukses,
`AsyncError(kLoadErrorMessage)` saat gagal. UI memetakan state ke `Skeleton`,
`ErrorState(onRetry)`, atau `EmptyState`.

**Q: Bagaimana validasi duplikat nama gerakan?**
A: DB memakai `UNIQUE COLLATE NOCASE`; repository memetakan `DatabaseException`
unik menjadi `DuplicateExerciseNameException`; `ExerciseController.save`
mengembalikan pesan `'Nama gerakan sudah ada'` yang ditampilkan inline di form.

**Q: Kenapa timer tidak drift saat app di-background?**
A: `RestTimerController` menyimpan `deadline` absolut (`DateTime.now() +
remaining`); tiap tick menghitung sisa dari deadline, bukan mengurangi counter
berdasarkan jumlah tick. Saat selesai memanggil `TimerAlert` (audio +
vibration).

**Q: Kenapa grafik memakai satu titik per sesi?**
A: `analyzeSessions` mengambil best 1RM tiap sesi lalu `buildChartPoints`;
chart memakai `fl_chart`. Filter 1B/3B/1T/Semua memotong titik berdasarkan
`filterChartPoints` (30/90/365 hari).

**Q: Kenapa `flutter analyze` dan test penting?**
A: `flutter analyze` bersih; `flutter test` 97 test lulus mencakup logika,
database, repository, controller, widget state, text scale 1.3, tema.

**Q: Di mana logika dipisah dari tampilan?**
A: Semua aturan bisnis ada di `lib/logic/` berupa fungsi/kelas Dart murni tanpa
widget; controllers di `lib/state/`; repository di `lib/services/`.

**Q: Apa yang terjadi kalau gerakan dihapus?**
A: FK `ON DELETE CASCADE` menghapus semua sesi dan set gerakan itu; list
kembali kosong / empty state.

**Q: Kenapa pilihan tema/profil/timer custom tetap ada setelah restart?**
A: `ThemeController`/`ThemeStore`, `ProfileController`/`ProfileStore`,
`RestPresetStore` memakai `SharedPreferences`.

## 11. Resep perubahan aturan kecil saat UAS

Prinsip: ubah **logika dulu** (pure function/konstanta), lalu sesuaikan test,
jalankan `flutter test` + `flutter analyze`, rebuild/install APK. Karena 1RM/PR
turunan, tidak perlu migrasi data untuk perubahan rumus.

### A. Ubah rumus/ pembulatan Epley

- File: `lib/logic/one_rep_max.dart`.
- Rumus ada di `estimateOneRepMax` (baris ~19) `weightKg * (1 + reps / 30)`.
  - Contoh: pembagi 30 → 40: ubah `/ 30` menjadi `/ 40`.
  - Contoh: bulatkan 2 desimal: ubah `roundTo1` menjadi
    `(value * 100).round() / 100`; tapi tampilan 1RM masih 1 desimal di
    `Formatters.oneDecimal`/`weight` (`lib/core/formatters.dart`). Ubah format
    jika diminta 2 desimal.
  - Jangan hapus aturan `if (reps == 1) return roundTo1(weightKg);`.
- Test: `test/one_rep_max_test.dart` (100×10=133,3; 80×1=80,0; 102,5×8=129,8;
  105×5=122,5). Update ekspektasi lalu `flutter test`.

### B. Ubah aturan PR (mis. seri dianggap PR / PR hanya jika beban lebih berat)

- File utama: `lib/logic/personal_record.dart` → `isPersonalRecord`
  (`oneRepMax > previousBest`). Jika seri dihitung PR: ganti `>` menjadi `>=`.
- Perlu disamakan di:
  - `lib/logic/personal_record.dart`: `analyzePerformance` (baris ~91) dan
    `analyzeSessions` (baris ~132).
  - `lib/screens/session_form_screen.dart` `_rowPrFlags` (~376) dan
    `_candidatePr` (~387) masih menulis `rm > best` manual → ganti `>=` atau
    panggil `isPersonalRecord`.
  - `lib/state/session_controller.dart` `bestBeforeSession` (~175) dan
    `potentialPrValue` (~227) juga memakai `>`.
  - `lib/state/exercise_controller.dart` (~103) memakai `isPersonalRecord`,
    ikut otomatis.
- Test: `test/personal_record_test.dart` (terutama kasus 120→120 seri),
  `test/session_controller_test.dart`, `test/session_form_test.dart`,
  `test/history_test.dart` jika perlu.
- Jelaskan efeknya: menang seri membuat banyak set bisa PR; baseline tetap.

### C. Ubah timer istirahat

- File: `lib/core/constants.dart`:
  - `kDefaultRestSeconds = 90` (default juga fallback saat hapus custom).
  - `kRestPresets = [60, 90, 120, 180]`.
  - `kMinRestSeconds = 10`, `kMaxRestSeconds = 3600`.
- UI pill dan sheet membaca konstanta ini (`rest_timer_screen.dart`).
- Test: `test/timer_test.dart`, `test/controllers_test.dart`,
  `test/custom_rest_timer_test.dart` (mis. default 90/01:30 dan minimal custom).
- Mengubah preset default tidak merusak data; preset custom tersimpan di
  `shared_preferences`.

### D. Ubah batas validasi

- File: `lib/logic/validators.dart`:
  - `validateExerciseName` memakai `kMaxExerciseNameLength` (60).
  - `validateProfileName` memakai `kMaxProfileNameLength` (40).
  - `validateWeight` hardcoded `> 600` → ganti mis. `> 500` menjadi
    `'Beban maksimal 500 kg'`.
  - `validateReps` hardcoded `> 100` → ganti batas.
  - `validateNote` memakai `kMaxSessionNoteLength` (200).
- **Penting:** batas DB `CHECK (reps BETWEEN 1 AND 100)` dan
  `CHECK (weight_kg > 0)` ada di `database_helper.dart`. Jika batas DB ikut
  diubah, naikkan `schemaVersion` dan tambahkan migrasi/`onUpgrade` (atau
  `pm clear` saat demo).
- Test: `test/validators_test.dart`, `test/database_helper_test.dart`,
  `test/session_form_test.dart`, `test/exercise_form_test.dart`.

### E. Ubah rentang grafik (1B/3B/1T/Semua)

- File: `lib/logic/stats.dart` → `ChartRange` enum dan `filterChartPoints`
  (baris ~139), switch `days = 30/90/365`.
- Label chip di `lib/screens/exercise_history_screen.dart` `_RangeChips`
  (~628-633).
- Contoh: 1B = 14 hari → ubah `ChartRange.oneMonth => 30` menjadi `14`.
- Test: `test/stats_test.dart` (filter range), `test/history_test.dart`.

### F. Ubah heatmap konsistensi

- `home_controller.dart` memanggil `buildConsistency(statSessions, weeks: 52)`.
  Ganti `52` (misal 12/26/52) di sana; fungsi `buildConsistency` di
  `lib/logic/stats.dart` (baris ~210) punya default 12.
- Level warna per hari ada di `ConsistencyDay.level` (`stats.dart`): 1 set 1–4,
  level 2 5–9, level 3 10–14, level 4 15+ set. Ubah ambang di sini.
- Test: `test/consistency_test.dart`, `test/home_screen_test.dart`.

### G. Ubah rumus volume / minggu

- Volume set: `sessionVolume` di `lib/logic/stats.dart` (baris 8) dan
  `WorkoutSession.volume` di `lib/models/workout_session.dart`; ringkasan form
  juga menghitung `weightKg * reps` di `session_form_screen.dart` (cari
  `weightKg * set.reps`). Ubah ketiganya agar konsisten.
- Awal minggu: `computeWeeklyStats` di `lib/logic/stats.dart` (baris ~66-75):
  minggu mulai Senin (`reference.weekday - DateTime.monday`). Jika minggu mulai
  Minggu, ganti ke `% 7` / `DateTime.sunday`; heatmap `buildConsistency` juga
  punya perhitungan `weekday - DateTime.monday`.
- Test: `test/stats_test.dart`, `test/model_mapping_test.dart`,
  `test/consistency_test.dart`.

### H. Ubah jumlah contoh gerakan / kelompok otot

- `kExampleExercises` dan `kMuscleGroups` di `lib/core/constants.dart`;
  icon di `lib/core/muscle_icons.dart`.
- Test: `test/exercise_form_test.dart` (validasi grup), `test/repositories_test.dart`
  (seedExamples mengharapkan 6 gerakan; sesuaikan jika jumlah diubah).

## 12. Perintah penting

```bash
flutter analyze          # harus "No issues found!"
flutter test             # 97 test lulus
flutter run              # jalankan ke HP/emulator
flutter build apk --debug
D:/Android/Sdk/platform-tools/adb.exe -s 671a0b98 install -r build/app/outputs/flutter-apk/app-debug.apk
adb shell pm clear com.putrakrishna.consis   # reset data demo (hati-hati)
```

## 13. Jangan lupa saat demo/QnA

- Sebut istilah: **derived data (1RM, PR, volume)**, **single source of truth
  (raw sets)**, **transaction**, **foreign key cascade**, **Provider +
  ChangeNotifier**, **AsyncState loading/data/error**, **Epley**, **PR strict
  chronology**, **sqflite**, **fl_chart**.
- Jika diminta mengubah aturan: sebut file logika yang diubah, efek ke data
  turunan, lalu jalankan `flutter analyze` dan `flutter test` sebelum demo ulang.
- Jangan reset data HP kecuali memang mau memulai dari empty state.
