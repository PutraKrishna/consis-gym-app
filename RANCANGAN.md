# Rancangan Project UAS — Consis (Catatan Latihan Gym)

Dokumen ini adalah acuan implementasi. Target: seluruh syarat di *KETENTUAN PROJECT MOBILE.docx* terpenuhi, ditambah bonus timer istirahat.

## 1. Ringkasan produk

Consis mencatat latihan beban per gerakan, menghitung estimasi 1RM (Epley), menandai Personal Record (PR), dan menampilkan grafik perkembangan kekuatan. Semua data lokal, tanpa backend dan tanpa login.

Alur utama: **Beranda → pilih/tambah gerakan → catat sesi (beberapa set) → lihat riwayat + grafik 1RM + PR**.

## 2. Keputusan teknis

| Kebutuhan | Pilihan | Alasan |
|---|---|---|
| Framework | Flutter stable terbaru, Dart 3, Material 3 | Syarat UAS |
| State management | Provider + `ChangeNotifier` | Paling ringkas untuk CRUD + status loading/error; mudah dijelaskan saat demo |
| Penyimpanan | `sqflite` + `path` | Data relasional (gerakan → sesi → set), query riwayat, `ON DELETE CASCADE` |
| Grafik | `fl_chart` | Line chart 1RM + marker PR |
| Navigasi | `Navigator` + `MaterialPageRoute` (helper di `core/app_router.dart`) | 6 layar, tanpa dependensi tambahan; `go_router` opsional |
| Format tanggal/angka | `intl` + locale `id_ID` | Tanggal dan angka konsisten |
| Unit test | `flutter_test` | Logika murni tanpa Flutter/DB |
| Lint | `flutter_lints` (default) | `flutter analyze` bersih |

Dependensi (`flutter pub add ...`, pakai versi terbaru yang kompatibel):

```yaml
dependencies:
  provider
  sqflite
  path
  fl_chart
  intl
  flutter_localizations: { sdk: flutter }
dev_dependencies:
  flutter_test: { sdk: flutter }
  flutter_lints
```

Target platform: Android (utama). `sqflite` tidak berjalan di web, jadi jangan targetkan web.

## 3. Arsitektur

```
Screens/Widgets  →  Controllers (Provider)  →  Repositories  →  sqflite
        ↑                    ↑
     Models  ←──────────  logic/ (Dart murni: 1RM, PR, stats, validators)
                              ↑
                         Unit tests
```

Aturan:

- Widget tidak pernah menyentuh database; hanya membaca state controller dan memanggil method controller.
- Controller menangani `AsyncState` (loading/data/error) dan memetakan exception database ke pesan ramah.
- `logic/` hanya import `dart:*` dan `models/` — tanpa Flutter, tanpa DB → mudah diuji.
- Repository berupa abstract class + implementasi sqflite, supaya controller bisa diuji dengan fake bila diperlukan.
- 1RM, PR, dan volume **tidak disimpan**; selalu dihitung ulang dari set mentah. Dengan begitu edit/hapus set lama tidak meninggalkan PR yang basi.

## 4. Struktur folder

```
lib/
├─ main.dart                    # runApp, init locale, MultiProvider
├─ app.dart                     # MaterialApp, tema, daftar provider
├─ core/
│  ├─ app_router.dart           # helper push ke tiap layar
│  ├─ app_theme.dart            # ColorScheme.fromSeed, light/dark
│  ├─ async_state.dart          # sealed AsyncState + AsyncStateView
│  ├─ constants.dart            # daftar kelompok otot, durasi timer default
│  └─ formatters.dart           # DateFormat id_ID, format 1 desimal
├─ models/
│  ├─ exercise.dart
│  ├─ workout_session.dart
│  └─ set_entry.dart
├─ logic/
│  ├─ one_rep_max.dart          # estimateOneRepMax, roundTo1
│  ├─ personal_record.dart      # analyzePerformance, isPersonalRecord
│  ├─ stats.dart                # volume, ringkasan mingguan, titik grafik
│  └─ validators.dart           # validasi form (pesan Bahasa Indonesia)
├─ services/
│  ├─ database_helper.dart      # buka DB, onCreate, PRAGMA foreign_keys
│  ├─ exercise_repository.dart
│  └─ session_repository.dart
├─ state/
│  ├─ exercise_controller.dart
│  ├─ session_controller.dart
│  ├─ home_controller.dart
│  └─ rest_timer_controller.dart
├─ screens/
│  ├─ home_screen.dart
│  ├─ exercise_list_screen.dart
│  ├─ exercise_form_screen.dart
│  ├─ session_form_screen.dart
│  ├─ exercise_history_screen.dart
│  └─ rest_timer_screen.dart
└─ widgets/
   ├─ async_state_view.dart     # loading / error / empty
   ├─ empty_state.dart
   ├─ error_state.dart
   ├─ exercise_tile.dart
   ├─ set_editor_row.dart
   ├─ one_rm_chart.dart
   ├─ pr_badge.dart
   └─ stat_card.dart
test/
├─ one_rep_max_test.dart
├─ personal_record_test.dart
├─ validators_test.dart
├─ stats_test.dart
└─ model_mapping_test.dart
```

## 5. Model data

Semua model punya `fromMap`/`toMap`; `DateTime` disimpan sebagai string ISO 8601 (tanggal sesi cukup `yyyy-MM-dd`).

```dart
class Exercise {
  final int? id;
  final String name;          // di-trim, unik case-insensitive
  final String muscleGroup;
  final DateTime createdAt;

  factory Exercise.fromMap(Map<String, Object?> map);
  Map<String, Object?> toMap();
  Exercise copyWith({int? id, String? name, String? muscleGroup});
}

class WorkoutSession {
  final int? id;
  final int exerciseId;
  final DateTime date;        // tanggal saja
  final String? note;
  final List<SetEntry> sets;  // diisi repository saat membaca

  factory WorkoutSession.fromMap(Map<String, Object?> map);
  Map<String, Object?> toMap();
  WorkoutSession copyWith({int? id, DateTime? date, String? note, List<SetEntry>? sets});
}

class SetEntry {
  final int? id;
  final int? sessionId;
  final int setIndex;         // 1-based
  final double weightKg;
  final int reps;

  factory SetEntry.fromMap(Map<String, Object?> map);
  Map<String, Object?> toMap();
}
```

`SetEntry` sengaja "bodoh" (tanpa getter 1RM). Perhitungan ada di `logic/one_rep_max.dart` sebagai extension:

```dart
extension SetEntryX on SetEntry {
  double get oneRepMax => estimateOneRepMax(weightKg, reps);
}
```

## 6. Database (versi 1)

```sql
CREATE TABLE exercises (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  name         TEXT NOT NULL COLLATE NOCASE UNIQUE,
  muscle_group TEXT NOT NULL,
  created_at   TEXT NOT NULL
);

CREATE TABLE sessions (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  exercise_id INTEGER NOT NULL REFERENCES exercises(id) ON DELETE CASCADE,
  date        TEXT NOT NULL,              -- yyyy-MM-dd
  note        TEXT,
  created_at  TEXT NOT NULL
);

CREATE TABLE sets (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  session_id INTEGER NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
  set_index  INTEGER NOT NULL,
  weight_kg  REAL NOT NULL CHECK (weight_kg > 0),
  reps       INTEGER NOT NULL CHECK (reps BETWEEN 1 AND 100)
);

CREATE INDEX idx_sessions_exercise_date ON sessions(exercise_id, date);
CREATE INDEX idx_sets_session ON sets(session_id);
```

- `onConfigure`: `PRAGMA foreign_keys = ON`.
- Simpan sesi + semua set dalam satu transaksi (`db.transaction`), termasuk saat edit: update baris sesi, hapus set lama, insert set baru.
- Hapus gerakan → semua sesi & set ikut terhapus (cascade); tampilkan dialog konfirmasi.
- Tidak ada auto-seed. Empty state menawarkan tombol **"Isi 6 gerakan contoh"** (Bench Press, Squat, Deadlift, Overhead Press, Barbell Row, Pull-up) agar demo cepat tanpa merusak tampilan data kosong.

Query riwayat:

```sql
SELECT st.id, st.set_index, st.weight_kg, st.reps, s.id, s.date, s.note
FROM sets st
JOIN sessions s ON s.id = st.session_id
WHERE s.exercise_id = ?
ORDER BY s.date ASC, s.created_at ASC, st.set_index ASC;
```

## 7. Aturan bisnis (Dart murni)

```dart
double estimateOneRepMax(double weightKg, int reps) {
  if (weightKg <= 0) throw ArgumentError.value(weightKg, 'weightKg');
  if (reps < 1) throw ArgumentError.value(reps, 'reps');
  if (reps == 1) return roundTo1(weightKg);          // 80 × 1 = 80,0
  return roundTo1(weightKg * (1 + reps / 30));       // Epley
}

double roundTo1(double value) => (value * 10).round() / 10;
```

- **Epley**: `beban × (1 + repetisi / 30)`, dibulatkan 1 desimal.
- **Repetisi 1**: 1RM = beban (bukan 1,033 × beban).
- **PR**: 1RM set **lebih besar ketat** dari semua 1RM sebelumnya untuk gerakan yang sama. Seri bukan PR. Set pertama adalah PR baseline.
- **Urutan**: tanggal sesi → `created_at` → `set_index`, supaya perbandingan deterministik.
- **PR dihitung ulang** setiap riwayat dibaca (`analyzePerformance`), jadi aman saat set lama diedit/dihapus.
- **Volume sesi**: `Σ (beban × repetisi)`.
- **Grafik**: satu titik per sesi = 1RM terbaik di sesi itu; titik PR ditandai. Detail per set tetap tampil di daftar.

API analisis:

```dart
class SetPerformance {
  final int setEntryId;
  final DateTime date;
  final int setIndex;
  final double weightKg;
  final int reps;
  final double oneRepMax;
  final bool isPr;
}

List<SetPerformance> analyzePerformance(List<SetEntryWithDate> sets); // sorted, PR ditandai
bool isPersonalRecord(double oneRepMax, double previousBest);         // strict >
double sessionVolume(Iterable<SetEntry> sets);
List<ChartPoint> buildChartPoints(List<WorkoutSession> sessions);      // per sesi, terurut
```

## 8. Layar & navigasi

| Layar | Isi utama | Empty / loading / error |
|---|---|---|
| **Beranda** | Ringkasan minggu ini (sesi, volume, PR), 5 sesi terakhir, tombol cepat: Catat Latihan / Gerakan / Timer | Empty "Belum ada latihan" + CTA; spinner; error + Coba lagi |
| **Daftar Gerakan** | Pencarian, filter kelompok otot, daftar dengan 1RM terbaik, menu edit/hapus, FAB tambah | Empty + tombol isi contoh; spinner; error + retry |
| **Form Gerakan** | Nama + dropdown kelompok otot; mode tambah/edit; validasi duplikat dari DB | Error simpan tampil inline; tombol simpan disabled saat proses |
| **Form Sesi** | Tanggal (tidak boleh masa depan), gerakan, catatan, set dinamis beban × rep, preview 1RM & potensi PR, tombol timer per set; mode tambah/edit | Minimal 1 set; error simpan; konfirmasi saat keluar dengan perubahan |
| **Riwayat Gerakan** | Statistik (PR terbaik, total sesi, volume), grafik 1RM fl_chart dengan marker PR, daftar sesi + set + badge PR, edit/hapus sesi | Empty "Belum ada sesi"; spinner; error + retry |
| **Timer Istirahat** | Countdown besar, preset 60/90/120/180 detik, start/pause/reset, bunyi + getar saat habis | Bonus; state dijaga controller |

Navigasi:

- Beranda → Daftar Gerakan → Form Gerakan / Riwayat Gerakan
- Beranda → Form Sesi (dari gerakan mana pun) → Timer
- Riwayat → Form Sesi mode edit
- Form/riwayat kembali dengan hasil simpan → snackbar, daftar refresh otomatis

Detail form sesi:

- Baris set berisi dua `TextFormField` (beban, repetisi) + tombol hapus; tombol **Tambah Set** menambah baris.
- Preview 1RM muncul langsung saat mengetik; jika melebihi PR lama, tampil banner "Potensi PR 127,5 kg".
- Saat edit, PR pembanding mengecualikan set dari sesi yang sedang diedit.
- Setelah simpan, jika ada PR baru: snackbar "PR baru: Bench Press 127,5 kg".

## 9. State management & error

```dart
sealed class AsyncState<T> { const AsyncState(); }
class AsyncLoading<T> extends AsyncState<T> { const AsyncLoading(); }
class AsyncData<T> extends AsyncState<T> { final T data; const AsyncData(this.data); }
class AsyncError<T> extends AsyncState<T> { final String message; const AsyncError(this.message); }
```

- `AsyncStateView<T>` merender spinner, `ErrorState` (pesan + tombol coba lagi), `EmptyState` (ikon + teks + aksi), atau konten.
- Controller: `ExerciseController`, `SessionController`, `HomeController`, `RestTimerController`; semuanya `ChangeNotifier`, dipasang lewat `MultiProvider` di `app.dart`.
- Exception khusus `DuplicateExerciseNameException` → pesan "Nama gerakan sudah ada" di field nama.
- Error database lain → "Gagal memuat data. Coba lagi." (detail hanya `debugPrint` di mode debug).
- Timer memakai `Timer.periodic`, dibatalkan di `dispose`; notifikasi selesai dengan `SystemSound` + `HapticFeedback`.

## 10. Validasi form

| Field | Aturan | Pesan |
|---|---|---|
| Nama gerakan | wajib, 2–60 karakter, unik (case-insensitive) | "Nama gerakan wajib diisi" / "Minimal 2 karakter" / "Nama gerakan sudah ada" |
| Kelompok otot | wajib dipilih | "Pilih kelompok otot" |
| Tanggal sesi | wajib, tidak boleh setelah hari ini | "Tanggal tidak boleh di masa depan" |
| Beban | wajib, angka, > 0, ≤ 600 | "Beban harus angka lebih dari 0" |
| Repetisi | wajib, bilangan bulat 1–100 | "Repetisi harus 1–100" |
| Daftar set | minimal 1 set valid | "Tambahkan minimal 1 set" |
| Catatan | opsional, maks 200 karakter | "Catatan maksimal 200 karakter" |

Kelompok otot: Dada, Punggung, Kaki, Bahu, Lengan, Perut, Lainnya.

## 11. Rencana unit test (minimal 5, target 12+)

Semua di `test/`, tanpa DB dan tanpa widget.

| # | File | Kasus | Ekspektasi |
|---|---|---|---|
| 1 | one_rep_max_test | 100 kg × 10 | 133,3 |
| 2 | one_rep_max_test | 80 kg × 1 | 80,0 |
| 3 | one_rep_max_test | 102,5 kg × 8 | 129,8 (pembulatan) |
| 4 | one_rep_max_test | repetisi 0 / beban ≤ 0 | `ArgumentError` |
| 5 | personal_record_test | set pertama 120 | PR (baseline) |
| 6 | personal_record_test | riwayat 120 → set 125 | PR |
| 7 | personal_record_test | riwayat 120 → set 118 | bukan PR |
| 8 | personal_record_test | 120 → 120 (seri) | bukan PR |
| 9 | personal_record_test | PR gerakan lain | tidak memengaruhi gerakan ini |
| 10 | stats_test | volume 100×10 + 80×8 | 1.640 kg |
| 11 | stats_test | titik grafik dari tanggal acak | terurut kronologis |
| 12 | validators_test | nama kosong, tanggal besok, rep 0 | 3 pesan error sesuai |
| 13 | model_mapping_test | `toMap` → `fromMap` Exercise/Session/Set | semua field sama |

Contoh uji dari dokumen wajib ada persis: **#1, #2, #6, #7**.

## 12. Urutan pengerjaan (7 hari)

1. **Hari 1 — Fondasi**: `flutter create`, dependensi, tema, model + `fromMap/toMap`, `database_helper`, repository kerangka, locale `id_ID`.
2. **Hari 2 — CRUD gerakan**: daftar + form + validasi + duplikat + empty/loading/error + isi contoh.
3. **Hari 3 — Form sesi**: pemilih tanggal/gerakan, set dinamis, preview 1RM, simpan transaksi.
4. **Hari 4 — Riwayat + PR**: query riwayat, `analyzePerformance`, badge PR, edit/hapus sesi.
5. **Hari 5 — Grafik**: `buildChartPoints`, fl_chart, marker PR, guard data kosong.
6. **Hari 6 — Beranda + timer**: ringkasan mingguan, sesi terakhir, timer istirahat, polish UI/dark mode.
7. **Hari 7 — Kualitas**: 12+ unit test, `flutter analyze` bersih, README + skrip demo, uji jalan/tutup app (data persist).

## 13. Checklist syarat UAS

| Syarat | Bukti |
|---|---|
| Flutter stable + Dart 3 | `flutter --version`, `pubspec.yaml` |
| ≥ 4 layar dengan navigasi | 6 layar, `core/app_router.dart` |
| Model + `fromMap`/`toMap` | `models/exercise.dart`, `workout_session.dart`, `set_entry.dart` |
| Data lokal persisten | `sqflite`, `database_helper.dart` |
| CRUD entitas utama | Gerakan: tambah/lihat/ubah/hapus; Sesi: tambah/lihat/ubah/hapus |
| Validasi + pesan error | `logic/validators.dart`, validator tiap form |
| State management | Provider + `ChangeNotifier` |
| Logika terpisah dari tampilan | `logic/` bebas Flutter; `models/services/screens/widgets` |
| ≥ 5 unit test (contoh wajib) | 12+ test di `test/` |
| Empty / loading / error | `AsyncStateView`, `EmptyState`, `ErrorState` di semua layar data |
| `flutter analyze` bersih | jalankan sebelum kumpul |
| 1RM Epley + pembulatan | `logic/one_rep_max.dart` + test #1–#3 |
| PR | `logic/personal_record.dart` + test #5–#9 |
| Grafik 1RM | `widgets/one_rm_chart.dart`, fl_chart |
| Bonus timer | `screens/rest_timer_screen.dart`, `state/rest_timer_controller.dart` |

## 14. Risiko & mitigasi

- **Timezone menggeser tanggal** → simpan tanggal sebagai `yyyy-MM-dd`, jangan `DateTime` UTC penuh.
- **PR basi setelah edit/hapus** → PR selalu dihitung ulang, tidak disimpan.
- **fl_chart crash saat data kosong** → tampilkan empty state, jangan render chart dengan list kosong.
- **Nama gerakan duplikat** → UNIQUE `COLLATE NOCASE` + tangkap `DatabaseException` → pesan field.
- **`BuildContext` setelah await** → cek `mounted` sebelum `Navigator`/`ScaffoldMessenger` (agar analyze bersih).
- **Timer bocor** → batalkan `Timer` di `dispose`, lepas listener.

## 15. Skrip demo (untuk presentasi)

1. Buka app (data kosong) → isi 6 gerakan contoh.
2. Tambah gerakan "Bench Press" → coba nama duplikat (validasi tampil).
3. Catat sesi 100 kg × 10 → preview 133,3 → simpan (PR pertama).
4. Catat sesi 80 kg × 1 → 80,0; lalu 105 kg × 5 → 122,5 (PR baru).
5. Buka riwayat → grafik naik, badge PR di set 122,5.
6. Edit set lama jadi 130 kg × 5 → PR berpindah dengan benar.
7. Hapus sesi → grafik dan PR ikut menyesuaikan.
8. Jalankan timer 90 detik, tutup app, buka lagi → data tetap ada.
