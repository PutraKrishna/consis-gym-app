# Consis

**Latih. Catat. Konsisten.**

Consis adalah aplikasi Flutter untuk mencatat latihan beban: setiap sesi berisi
beberapa set, estimasi 1RM dihitung dengan rumus Epley, Personal Record (PR)
ditandai otomatis, dan perkembangan kekuatan tampil sebagai grafik. Semua data
disimpan lokal dengan `sqflite` — tanpa backend, tanpa login, dan tetap jalan
tanpa internet.

Aplikasi dibangun untuk UAS Mobile dengan 7 layar, data persisten, CRUD lengkap,
grafik 1RM, PR, profil, dan bonus timer istirahat.

## Identitas

| Item | Keterangan |
|---|---|
| Nama lengkap | I Made Putra Krishna |
| NIM | 2401020040 |
| Kelas / Program Studi | IF Pagi 2 / Teknik Informatika |
| Mata kuliah | Pemrograman Mobile |
| Dosen pengampu | Ida Bagus Kresna Sudiatmika |
| Judul aplikasi | Consis — Latih. Catat. Konsisten. |

## Fitur

- **Beranda** — volume minggu ini + delta, sparkline volume harian sampai
  hari ini, PR terbaru, sesi terakhir, kalender konsistensi 52 minggu (scroll
  horizontal), kartu putih **Catat Latihan**, dan aksi cepat Gerakan/Timer.
- **Gerakan** — daftar dengan pencarian, filter kelompok otot, 1RM terbaik,
  tambah/edit/hapus, dan tombol isi 6 gerakan contoh.
- **Catat/Edit Sesi** — tanggal, pemilih gerakan, set dinamis dengan input
  beban/repetisi **inline tanpa border**, 1RM `133,3 kg` di kanan, penanda PR,
  potensi PR, catatan, ringkasan volume, dan tombol **?** di header 1RM yang
  membuka bubble petunjuk singkat (rumus Epley + contoh); tap di luar untuk
  menutup.
- **Riwayat** — 1RM terbaik, grafik fl_chart dengan sumbu Y kg + label titik
  terakhir, filter 1B/3B/1T/Semua, tabel "Lihat data", timeline rekor, daftar
  sesi dengan edit/hapus.
- **Timer** — countdown ring, preset 60/90/120/180 detik, start/pause/reset/skip,
  bunyi + getar saat selesai; tetap akurat setelah app di-background. Ketuk
  angka waktu di ring untuk membuat preset custom (menit + detik) yang
  tersimpan; pill custom yang aktif menampilkan ikon close untuk menghapusnya.
  Saat countdown berjalan, busur yang bergerak memancarkan glow tipis; seluruh
  ring menyala saat istirahat selesai, dan glow memudar ketika dijeda.
- **Profil** — avatar di Beranda membuka layar profil; ganti nama tampilan dan
  foto dari galeri (disalin ke dokumen app), hapus foto, nama langsung dipakai
  di sapaan "Halo, <nama>".
- **Tema** — toggle gelap/terang di header Beranda dengan ikon bulan/matahari
  di dalam bulatan; pilihan tersimpan dan dipakai seluruh aplikasi.
- **Gerak & animasi** — transisi halaman fade-through 220 ms, press-scale
  ringan saat kartu/tombol ditekan, transisi tab navbar 160 ms dengan haptic,
  busur timer bergerak halus 250 ms, dan skeleton pulse; semuanya menghormati
  pengaturan kurangi animasi.
- Tema monokrom gelap (default) dan terang, aksen putih, merah hanya untuk
  error/hapus. Semua state kosong/loading/error tersedia.

## Tangkapan layar

Semua screenshot diambil langsung dari aplikasi di perangkat Android
(1080×2400) dengan data demo.

| Beranda | Konsistensi & PR |
|---|---|
| <img src="docs/screenshots/01-beranda.png" width="320" alt="Beranda Consis"> | <img src="docs/screenshots/02-konsistensi-heatmap.png" width="320" alt="Konsistensi dan PR terbaru"> |
| **Gerakan** | **Form Gerakan** |
| <img src="docs/screenshots/03-gerakan.png" width="320" alt="Daftar gerakan"> | <img src="docs/screenshots/04-form-gerakan.png" width="320" alt="Form tambah gerakan"> |
| **Form Sesi** | **Riwayat & Grafik 1RM** |
| <img src="docs/screenshots/05-form-sesi.png" width="320" alt="Form catat sesi dengan 1RM inline"> | <img src="docs/screenshots/06-riwayat-chart.png" width="320" alt="Riwayat dengan grafik 1RM"> |
| **Data 1RM** | **Timer Istirahat** |
| <img src="docs/screenshots/07-riwayat-data.png" width="320" alt="Tabel data 1RM"> | <img src="docs/screenshots/08-timer.png" width="320" alt="Timer istirahat berjalan dengan glow"> |
| **Profil** | **Tema Terang** |
| <img src="docs/screenshots/09-profil.png" width="320" alt="Layar profil"> | <img src="docs/screenshots/10-tema-terang.png" width="320" alt="Beranda mode terang"> |

Lihat [DEMO.md](DEMO.md) untuk alur presentasi.

## Stack

| Kebutuhan | Pilihan |
|---|---|
| Framework | Flutter stable, Dart 3, Material 3 |
| State | Provider + `ChangeNotifier` |
| Database | `sqflite` + `path` |
| Grafik | `fl_chart` |
| Format | `intl` locale `id_ID` |
| Font | Plus Jakarta Sans (dibundel, 400–800) |
| Timer | `audioplayers` + `vibration` (aset bunyi dibundel), `shared_preferences` untuk preset custom |
| Profil | `image_picker` (galeri) + `path_provider`, metadata di `shared_preferences` |
| Test | `flutter_test`, `sqflite_common_ffi` untuk test DB |

## Cara menjalankan

Prasyarat: Flutter stable, Android SDK, dan perangkat/emulator Android
(`sqflite` tidak berjalan di web).

```bash
git clone https://github.com/PutraKrishna/consis-gym-app.git
cd consis-gym-app
flutter pub get
flutter run                 # pilih perangkat Android
flutter build apk --release # APK: build/app/outputs/flutter-apk/
```

Install APK debug langsung ke HP yang terhubung:

```bash
flutter build apk --debug
D:/Android/Sdk/platform-tools/adb.exe install -r build/app/outputs/flutter-apk/app-debug.apk
```

## Test & analisis

```bash
flutter analyze   # harus "No issues found!"
flutter test      # unit + widget test
```

Cakupan test:

- Logika murni: Epley 1RM (100×10=133,3; 80×1=80,0), deteksi PR (120→125 PR,
  120→118 bukan, seri bukan), validasi form, volume, ringkasan mingguan,
  titik grafik, formatter Indonesia.
- Data: mapping model, skema + FK cascade + CHECK + persist + transaksi,
  repository CRUD/duplikat.
- Widget: Beranda kosong/loading/error, validasi form gerakan, form sesi
  (1RM inline + PR), riwayat + grafik + tabel data, timer, profil, serta
  seluruh layar pada text scale 1.3 dan tema terang.

## Arsitektur

```
Screens/Widgets → Controllers (Provider) → Repositories → sqflite
       ↑                  ↑
    Models ←─────────── logic/ (Dart murni: 1RM, PR, stats, validators)
```

Aturan penting:

- Widget tidak pernah menyentuh database; hanya membaca state dan memanggil
  method controller.
- `logic/` bebas Flutter dan DB, sehingga bisa diuji murni.
- **1RM, PR, dan volume tidak pernah disimpan**; selalu dihitung ulang dari set
  mentah. Edit/hapus set otomatis memperbaiki PR dan grafik.

Struktur utama:

```
lib/
├─ core/        app_colors, dimens, app_theme, async_state, formatters, router
├─ models/      exercise, workout_session, set_entry, user_profile
├─ logic/       one_rep_max, personal_record, stats, validators
├─ services/    database_helper, repositories, profile/timer stores
├─ state/       exercise/session/home/rest_timer/profile controllers
├─ screens/     app_shell, home, exercise_list, exercise_form,
│               session_form, exercise_history, rest_timer, profile
└─ widgets/     empty/error/skeleton, pr_badge, one_rm_chart, set inputs, dll.
```

## Skema database (v1)

```sql
exercises(id, name UNIQUE COLLATE NOCASE, muscle_group, created_at)
sessions(id, exercise_id → exercises ON DELETE CASCADE, date, note, created_at)
sets(id, session_id → sessions ON DELETE CASCADE, set_index,
     weight_kg REAL CHECK > 0, reps INTEGER CHECK 1..100)
```

Index: `(exercise_id, date)` pada `sessions`, `(session_id)` pada `sets`.
`PRAGMA foreign_keys = ON`; simpan sesi + set dalam satu transaksi.

## Aturan bisnis

- **Epley**: `1RM = beban × (1 + rep/30)`, dibulatkan 1 desimal; rep 1 = beban.
- **PR**: 1RM set lebih besar **ketat** dari semua 1RM sebelumnya untuk gerakan
  yang sama; set pertama adalah baseline; seri bukan PR.
- **Volume sesi**: `Σ beban × rep`. Volume mingguan memakai Senin–Minggu.
- Urutan analisis: tanggal → `created_at` → `set_index`.
- Format angka: desimal koma, ribuan titik; 1RM selalu satu desimal
  (`133,3 kg`).
