# Rancangan Desain UI/UX — Consis

Dokumen pasangan dari [RANCANGAN.md](RANCANGAN.md): RANCANGAN.md mengatur arsitektur dan data, dokumen ini mengatur tampilan, komponen, dan pengalaman pemakaian. Preview interaktif enam layar ada di balasan chat.

## 1. Konsep

**"Monochrome Iron."** Hitam pekat, kartu abu berlapis, dan tipografi putih. Tidak ada warna merek: putih dipakai untuk aksi dan progres, abu untuk informasi sekunder, dan satu-satunya warna fungsional adalah merah untuk error/hapus. Efeknya seperti alat ukur: tenang, presisi, dan angka menjadi satu-satunya hal yang "bersuara". Arah ini mengikuti referensi UI hitam-putih dengan kartu melayang dan grafik garis putih.

- **Pengguna**: mahasiswa yang latihan beban 3–5× per minggu, mencatat di sela istirahat antar-set, sering satu tangan sambil memegang botol.
- **Konteks**: cahaya redup, tangan berkeringat, waktu singkat, sinyal tidak selalu ada (semua lokal).
- **Tujuan desain**: mencatat satu set dalam < 10 detik, dan membuat progres terlihat tanpa harus membaca tabel.

## 2. Prinsip

1. **Angka dulu.** Beban, repetisi, 1RM, dan PR punya hierarki visual tertinggi.
2. **Satu tangan.** Aksi utama selalu di jangkauan jempol; target sentuh minimal 48 dp.
3. **Sedikit mengetik.** Prefill beban/repetisi sesi terakhir, stepper −/+, keyboard numerik, chip kelompok otot.
4. **Status tidak boleh ambigu.** PR = badge putih + ikon trofi + teks, bukan warna saja. Error = ikon + pesan merah di bawah field.
5. **Tenang, bukan ramai.** Putih murni hanya untuk aksi dan progres; teks utama memakai putih netral dan sisanya abu. Grafik tanpa dekorasi berlebih, animasi hanya untuk umpan balik.
6. **Konsisten dengan Material 3.** Semua komponen bisa dibangun dari `ThemeData`, bukan custom painting.

## 3. Identitas visual

- **Nama**: Consis. Tagline: "Latih. Catat. Konsisten."
- **Wordmark**: "Consis" putih tebal, tanpa ikon tambahan.
- **App icon**: kotak hitam dengan glyph barbel putih, sudut membulat 22%.
- **Nada suara**: langsung, suportif, tanpa istilah teknis. "Catat Sesi", "Tambah Set", "PR baru!".
- **Ilustrasi**: tidak memakai foto. Empty state memakai ikon garis besar di dalam lingkaran putus-putus.
- **Referensi visual**: kartu hitam bertumpuk dengan gradien abu, border tipis, pill putih, grafik garis putih, dan ring progres putih. Tanpa ilustrasi warna, tanpa gradient pelangi.

## 4. Token warna

### Gelap (default)

| Token | Hex | Pemakaian |
|---|---|---|
| `bg` | `#050506` | Latar aplikasi, hampir hitam |
| `surface` | `#121214` | Kartu utama, input, sheet |
| `surfaceAlt` | `#1C1C1F` | Kartu sekunder, chip tidak aktif, bar grafik |
| `surfaceHighlight` | `#202024` | Awal gradien kartu hero/rekor |
| `surfaceElevated` | `#29292D` | Kartu melayang, highlight, toggle aktif |
| `border` | `#2B2B30` | Garis dekoratif kartu dan divider |
| `borderInteractive` | `#7A7A82` | **Wajib** untuk outline input, stepper, dan kontrol (≥ 3:1 di semua surface) |
| `borderStrong` | `#3A3A40` | Outline hover sekunder pada kartu, bukan input |
| `text` | `#F5F5F7` | Teks utama, angka |
| `textMuted` | `#98989F` | Subtitle, helper, label sumbu |
| `white` | `#FFFFFF` | Aksi utama, seleksi, garis grafik, PR |
| `ink` | `#0A0A0B` | Teks/ikon di atas putih |
| `danger` | `#FF5A5F` | Satu-satunya warna fungsional: error, hapus |
| `chartGrid` | `#232327` | Grid horizontal grafik |

### Terang

| Token | Hex | Catatan |
|---|---|---|
| `bg` | `#F2F2F3` | Abu sangat terang, tidak menyilaukan |
| `surface` | `#FFFFFF` | Kartu |
| `surfaceAlt` | `#E9E9EC` | Input, chip, bar grafik |
| `surfaceHighlight` | `#FFFFFF` | Awal gradien kartu hero/rekor |
| `surfaceElevated` | `#DEDEE2` | Kartu melayang |
| `border` | `#D5D5DA` | Garis dekoratif |
| `borderInteractive` | `#7A7A82` | **Wajib** untuk outline input dan kontrol (≥ 3:1, termasuk di `surfaceElevated`) |
| `text` | `#0A0A0B` | Teks |
| `textMuted` | `#5C5C63` | Subtitle (≥ 4.5:1 juga di atas `surfaceElevated`) |
| `white` | `#0A0A0B` | Aksen terbalik: tombol hitam, grafik hitam |
| `ink` | `#FFFFFF` | Teks di atas aksen |
| `danger` | `#C42B2B` | Error, hapus |

Aturan: tema gelap memakai aksen putih, tema terang membalik aksen menjadi hitam. Putih/hitam hanya untuk aksi, seleksi, dan data progres; abu tidak pernah dipakai untuk teks utama. Merah hanya muncul pada error validasi dan aksi hapus — tidak untuk dekorasi.

**Kontras yang sudah diukur** (WCAG):

| Pasangan | Rasio | Status |
|---|---|---|
| `text` di `bg` / `surface` | 18,7 : 1 / 17,2 : 1 | Lulus AAA |
| `textMuted` di `surfaceElevated` (gelap) | 5,1 : 1 | Lulus AA |
| `textMuted` di `surfaceElevated` (terang) | 4,9 : 1 | Lulus AA |
| `borderInteractive` di `surface` (gelap) | 4,4 : 1 | Lulus non-teks |
| `borderInteractive` di `surface` (terang) | 4,3 : 1 | Lulus non-teks |
| `borderInteractive` di `surfaceElevated` (terang) | 3,2 : 1 | Lulus non-teks |
| `border` dekoratif di `surface` | ±1,3 : 1 | Hanya dekorasi, jangan untuk input |

`border` tipis 1 px tetap dipakai untuk memisahkan kartu, tetapi **input dan kontrol interaktif wajib memakai `borderInteractive`**. Jangan menukar keduanya.

### Tekstur & elevasi

- Kartu memakai gradien halus `surfaceHighlight → surface` dan border dekoratif 1 px, bukan bayangan tebal.
- Elemen melayang (FAB, sheet, kartu PR) memakai `surfaceElevated` + `e2` `0 18 40 rgba(0,0,0,.55)`; kartu daftar memakai `e1` atau tanpa bayangan.
- Grafik garis diberi glow putih tipis (`BoxShadow`/`glow`) agar terbaca di latar hitam.
- Hindari blur/backdrop-filter: tiru kaca dengan gradien dan border, lebih murah di perangkat kelas menengah.

### Hierarki monokrom

Karena tidak ada warna merek, kedalaman dibentuk oleh 4 tingkat kecerahan:

1. **Putih murni** — tombol primer, angka 1RM, garis grafik, badge PR, ring timer.
2. **Putih netral `#F5F5F7`** — teks utama dan judul.
3. **Abu `#98989F`** — metadata, helper, label sumbu.
4. **Hitam `#050506` sampai `#1C1C1F`** — kanvas, kartu, input, track grafik.

Yang perlu ditekankan naik satu tingkat; yang sekunder turun satu tingkat. Tidak perlu menambah warna untuk membuat hierarki.

## 5. Tipografi

**Plus Jakarta Sans** (400, 500, 600, 700, 800), angka memakai `FontFeature.tabularFigures()` agar lebarnya stabil saat berubah.

| Peran | Ukuran / tinggi | Berat | Pemakaian |
|---|---|---|---|
| Display | 40 / 44 | 800 | Angka 1RM di header riwayat |
| H1 | 28 / 34 | 800 | Sapaan beranda, judul layar |
| H2 | 22 / 28 | 700 | Judul kartu besar |
| H3 | 18 / 24 | 700 | Judul seksi |
| Body | 16 / 24 | 400 | Teks umum, label input, isi dialog |
| BodyStrong | 16 / 24 | 600 | Nama gerakan, label nilai |
| Label | 13 / 18 | 600 | Label field, tombol |
| Caption | 12 / 16 | 500 | Helper, tanggal, metadata |
| Overline | 11 / 14 | 700 | Kategori, +1.2 letter spacing, uppercase |

Aturan ukuran minimum: **body dan isi input 16 sp**, metadata minimal **12 sp**, overline minimal **11 sp**. Angka 8–10 px di preview chat hanya kompresi visual mockup — jangan dipakai di kode Flutter. Semua teks harus tetap terbaca pada text scale 1.3.

Fallback: Roboto (bawaan Flutter) bila font tidak dibundel. Jangan memakai `google_fonts` tanpa cache offline; lebih aman menaruh file font di `assets/fonts/` untuk demo tanpa internet.

## 6. Spasi, radius, elevasi

- **Grid**: kelipatan 4. Skala: 4, 8, 12, 16, 20, 24, 32, 40.
- **Padding layar**: 20 kiri-kanan. **Padding kartu**: 20. **Jarak antar-seksi**: 28. **Jarak antar-kartu**: 12.
- **Radius**: hanya 4 nilai — 12 (badge kecil), 16 (input & tombol), 20 (kartu), 28 (sheet). Chip & badge pill 999. Preview chat memakai 11–24 px untuk variasi visual; kode wajib mengikuti 4 nilai ini.
- **Tinggi kontrol**: tombol 52; input 52; chip 36 visual tetapi **area sentuh 48**; ikon tombol visual 40 dengan **area sentuh 48**.
- **Elevasi**: 3 level saja — `e0` tanpa bayangan, `e1` `0 12 26 rgba(0,0,0,.35)`, `e2` `0 18 40 rgba(0,0,0,.55)`. Kartu daftar memakai border, bukan bayangan.
- **Garis**: semua border/divider **1 px**. Ikon **1,5 px**. Focus ring **2 px** dengan opacity rendah. Tidak ada border 1,5/2/3 px. Warna border dekoratif `border`, kontrol `borderInteractive`.
- **Safe area**: aksi bawah selalu diberi jarak 24 + `MediaQuery.padding.bottom`.

## 7. Ikonografi

- **Material Symbols Rounded**, ukuran 20 di dalam teks, 24 untuk aksi, weight 300–400 (tampilan stroke ±1,5 px). Konsisten di semua state.
- Ikon kelompok otot: `fitness_center` (dada), `accessibility_new` (punggung), `directions_run` (kaki), `sports_gymnastics` (bahu), `front_hand` (lengan), `self_improvement` (perut), `more_horiz` (lainnya).
- Ikon status: `emoji_events` (PR), `timer` (istirahat), `trending_up` (grafik), `check_circle` (sukses), `error_outline` (error).
- Ikon dekoratif selalu `ExcludeSemantics`; ikon aksi punya `tooltip`/`semanticLabel`.

## 8. Komponen

| Komponen | Spesifikasi | Catatan |
|---|---|---|
| AppBar | 56 tinggi, judul H3, back visual 44 dengan area sentuh 48, aksi 48 | Latar transparan di atas `bg` |
| Tombol primer | 52, radius 16, isi `white`, teks `ink` 15/600 | Loading = spinner 20 + label disembunyikan |
| Tombol sekunder | 52, isi `surfaceAlt`, border 1 `borderInteractive` | Aksi seperti "Isi contoh" |
| Tombol destruktif | teks `danger` di `surface` | Hanya di dialog konfirmasi |
| Input | 52, isi `surface`, border 1 `borderInteractive`, radius 16, teks 16 | Fokus: border 2 `white`; error: border 2 `danger` + ikon + pesan |
| Stepper angka | − / nilai / + ; tombol visual 40, area sentuh 48; nilai 20/700 tabular | Tombol `surfaceElevated`, outline `borderInteractive` |
| Chip filter | 36 visual, aria/area sentuh 48, radius 999, border `borderInteractive` | Terpilih: isi `white`, teks `ink`, plus ikon centang di layar sempit |
| Kartu | gradien `surfaceHighlight → surface`, border dekoratif, radius 20, padding 20 | Tanpa bayangan kecuali kartu melayang |
| List tile | 64–72, leading 40, trailing metrik + chevron | Nama 16/600, metrik 16/800 tabular, metadata 12 muted — angka harus menang dari nama |
| Stat card | Overline + angka 28/800 + delta chip | Delta netral: putih di gelap, hitam di terang |
| Badge PR | Isi `white`, teks `ink`, ikon trofi 14, "PR" 11/700, pill | Selalu disertai teks, tidak warna saja |
| Baris set | **Satu kartu berborder per set**, radius 15, padding 8. Indeks 26, dua input inline tanpa border (`100 kg × 10`) 19/800, 1RM `133,3 kg` 15/800 di kanan, hapus 44. | Kotak input hanya muncul saat fokus; default terbaca sebagai teks. Unit kg inline, PR di baris bawah kartu |
| Grafik 1RM | Garis putih 2 px + glow halus, area gradien 18%, titik 4, titik PR 9 putih dengan ring luar | Grid horizontal 1 px, **sumbu Y 100/120/140 kg + label langsung titik terakhir** |
| Empty state | Lingkaran 72 putus-putus, judul H3, body 16, CTA | Selalu ada satu aksi utama |
| Loading | 3 skeleton baris + kartu hero | Animasi pulse 1.4 s; mati saat reduced motion |
| Error state | Ikon `cloud_off`/`error_outline`, pesan, "Coba lagi" | Jangan tampilkan stack trace |
| Snackbar | Floating, `surfaceElevated`, ikon putih, aksi | 3 detik; PR 4 detik |
| Dialog | Radius 28, judul H3, body 16, 2 tombol | Hapus: tombol teks `danger` "Hapus" |
| Disabled | Opacity 38%, tanpa bayangan, tanpa aksi | Semantics `enabled: false`; jangan hanya mengandalkan warna |
| Bottom sheet | Radius atas 28, handle 36×4, padding 20 | Untuk menu gerakan & pemilih tanggal |
| Bottom navigation | 76 + safe area, 3 tab, border atas 1 px, ikon 22, label 9.5/600 | Tampil di Beranda, Gerakan, Timer; disembunyikan di form dan riwayat |
| Input inline set | Tinggi 38, padding 5, font 19/800 tabular, border transparan; state fokus: fill `surfaceAlt` + border `borderInteractive` 1 px + ring 2 px | Lebar mengikuti isi (auto-size); unit kg/rep 10 muted; Tab beban → rep → set berikutnya |

## 9. Layar

### 9.0 Navigasi utama

```
┌──────────────────────────────┐
│                              │
│          isi layar           │
│                              │
│                              │
│ ──────────────────────────── │
│  ⌂        🏋        ◷        │
│ Beranda  Gerakan   Timer     │
│  ▔                           │
└──────────────────────────────┘
```

- **Tiga tab tetap**: Beranda, Gerakan, Timer. Tidak ada tab keempat dan tidak ada FAB di navbar.
- **Catat Sesi bukan bagian navbar.** Aksi utamanya ada di Beranda sebagai kartu putih "Catat Latihan" selebar layar, seperti desain awal. Dari situ pengguna masuk ke form dan navbar disembunyikan.
- Riwayat juga bukan tab karena butuh konteks gerakan; dibuka dari daftar gerakan atau sesi terakhir di Beranda.
- Bar: tinggi 76 + safe area, latar `surface`, border atas 1 px, tanpa bayangan. Tiga tab sama lebar.
- Tab aktif: ikon + label putih, garis indikator 2 px di bawah label. Nonaktif: `textMuted`. Jangan memakai pill/box di belakang ikon.
- Navbar muncul di tiga tab utama: Beranda, Gerakan, Timer. Saat masuk form Catat Sesi, Form Gerakan, atau Riwayat, navbar disembunyikan dan diganti tombol kembali. Timer adalah tab, jadi tetap menampilkan navbar.
- Konten memakai padding bawah minimal 96 px agar item terakhir tidak tertutup bar; di Gerakan yang punya FAB tambah, gunakan 118 px agar item terakhir tidak tertutup FAB.
- Di Flutter: `NavigationBar` dengan indicator transparan + garis kustom, atau `BottomAppBar`. Tanpa `FloatingActionButton` di navbar.
- Ikon aktif/nonaktif memakai keluarga yang sama (Material Symbols Rounded), stroke 1.5, tanpa mengubah ketebalan antar-state.
- Aksesibilitas: `selected: true/false` pada tab dan urutan fokus mengikuti kiri → kanan.

### 9.1 Beranda

```
┌──────────────────────────────┐
│ SELASA · 8 DES 2026      (P) │
│ Halo, Putra                  │
│ ┌──────────────────────────┐ │
│ │ Volume minggu ini   +18% │ │
│ │ 12.480 kg                │ │
│ │ ╭──╮   ╭─╮              │ │
│ │ ──╯ ╰──╯ ╰──●            │ │
│ │ 4 sesi · 32 set · 3 PR   │ │
│ └──────────────────────────┘ │
│ ┌──────────────────────────┐ │
│ │ (+) Catat Latihan      → │ │
│ └──────────────────────────┘ │
│ ┌───────────┐ ┌────────────┐ │
│ │ Gerakan   │ │ Timer      │ │
│ └───────────┘ └────────────┘ │
│ PR terbaru              Lihat│
│ 🏆 Bench Press    133,3 kg   │
│ Sesi terakhir           Semua│
│ Bench Press · 2 hari lalu  → │
│ Squat · 4 hari lalu        → │
└──────────────────────────────┘
```

- Hero mingguan: volume, delta vs minggu lalu, grafik garis 7 hari (Sen–Min), ringkasan sesi/set/PR.
- Aksi cepat: "Catat Latihan" selebar kartu (paling sering), "Gerakan" dan "Timer" setengah.
- PR terbaru: kartu abu terangkat dengan ikon trofi putih, nama gerakan + 1RM + tanggal; tap menuju riwayat.
- Sesi terakhir: 3 item; trailing = 1RM terbaik sesi.
- **Empty**: hero diganti ilustrasi + "Belum ada latihan minggu ini." CTA "Catat sesi pertama" + teks "Isi contoh gerakan".
- **Loading**: skeleton hero + 3 baris. **Error**: kartu error dengan "Coba lagi".

### 9.2 Daftar Gerakan

```
┌──────────────────────────────┐
│ Gerakan                  (+) │
│ [ cari gerakan…            ] │
│ (Semua) Dada Punggung Kaki … │
│ ┌──────────────────────────┐ │
│ │ 🏋 Bench Press  133,3 kg │ │
│ │    Dada · 4 sesi       > │ │
│ └──────────────────────────┘ │
│ ┌──────────────────────────┐ │
│ │ 🏋 Squat        160,0 kg │ │
│ │    Kaki · 6 sesi       > │ │
│ └──────────────────────────┘ │
│                        (+ Gerakan)│
└──────────────────────────────┘
```

- Search 52, chip filter horizontal, daftar kartu 72. Karena Gerakan adalah tab utama, tidak ada tombol back; hanya judul dan aksi tambah.
- Trailing: 1RM terbaik (tabular) + chevron. Menu `⋮` membuka sheet Edit / Hapus.
- Tap kartu → Riwayat. FAB extended "+ Gerakan" duduk di atas navbar; navbar tetap terlihat.
- **Empty**: "Belum ada gerakan" + "Tambah gerakan" + "Isi 6 contoh".
- **Search kosong**: "Tidak ada gerakan yang cocok" + "Hapus filter".

### 9.3 Form Gerakan

```
┌──────────────────────────────┐
│ ←  Gerakan Baru              │
│ Nama gerakan                 │
│ [ Bench Press              ] │
│ Contoh: Bench Press          │
│ Kelompok otot                │
│ (Dada) (Punggung) (Kaki)     │
│ (Bahu) (Lengan) (Perut)      │
│                              │
│ ┌──────────────────────────┐ │
│ │      Simpan Gerakan      │ │
│ └──────────────────────────┘ │
└──────────────────────────────┘
```

- Nama autofokus, kapitalisasi kata, maks 60 karakter.
- Kelompok otot berupa wrap chip berikon; wajib satu.
- Error duplikat: border merah + "Nama gerakan sudah ada" tepat di bawah field, bukan snackbar.
- Tombol simpan sticky di bawah, keyboard-aware.
- Mode edit: judul "Edit Gerakan", aksi hapus di pojok kanan.

### 9.4 Form Sesi

```
┌──────────────────────────────┐
│ ←  Catat Sesi                │
│ 📅 Tanggal                >  │
│    Selasa, 8 Des 2026        │
│ 🏋 Gerakan                >  │
│    Bench Press · Dada        │
│  SET  BEBAN × REP   1RM      │
│ ┌──────────────────────────┐ │
│ │ 1  100 kg × 10   133,3 kg│ │
│ │                  🏆 PR    │ │
│ └──────────────────────────┘ │
│ ┌──────────────────────────┐ │
│ │ 2  100 kg × 8    126,7 kg│ │
│ └──────────────────────────┘ │
│ ┌──────────────────────────┐ │
│ │ 3  105 kg × 5    122,5 kg│ │
│ └──────────────────────────┘ │
│ + Tambah set                 │
│ 🏆 Potensi PR 133,3 kg       │
│ ⏱ Istirahat 90 s          >  │
│ ┌──────────────────────────┐ │
│ │ 3 set · 2.325 kg         │ │
│ │ [     Simpan Sesi      ] │ │
│ └──────────────────────────┘ │
└──────────────────────────────┘
```

- Tanggal dan gerakan berupa **kartu berborder** dengan ikon, label kecil, nilai, dan chevron; tap membuka date picker / bottom sheet gerakan.
- Daftar set memakai **satu kartu berborder per set**. Di dalam kartu tidak ada input berbingkai permanen; hanya angka, unit, 1RM, dan ikon hapus.
- Nilai adalah **input inline borderless**: `100 kg × 10` dengan angka 19/800 dan unit 10 muted; 1RM ditulis `133,3 kg` (unit inline di kanan, bukan di bawah). Default terlihat seperti teks; saat fokus, hanya angka yang diedit mendapat fill tipis + border 1 px `borderInteractive` + ring 2 px.
- Lebar input mengikuti isi (auto-size) agar `100` dan `102,5` tidak menyisakan ruang kosong. Tekan Tab/Enter untuk pindah atau selesai.
- Hapus set memakai ikon kecil di ujung baris dengan area sentuh 44; jangan sampai bentrok dengan input.
- Set yang memecahkan rekor diberi **baris "Personal Record · 133,3 kg"** dengan ikon trofi di bawah baris set, bukan hanya teks putih atau tebal. Baris PR hanya muncul pada set yang memegang rekor; tinggi kartu menyesuaikan.
- Prefill dari sesi terakhir gerakan yang sama (beban & rep), dengan penanda "sama seperti terakhir".
- Catatan potensi PR berupa satu baris datar (trofi + teks), bukan kartu berbingkai.
- "Tambah catatan" collapsed di bawah gerakan; maks 200 karakter.
- Simpan: sticky bar berisi ringkasan total set/volume + tombol. Saat menyimpan, tombol menampilkan spinner dan tidak bisa ditekan dua kali.
- Mode edit: judul "Edit Sesi", aksi hapus di AppBar; PR pembanding mengecualikan sesi ini.

### 9.5 Riwayat Gerakan

```
┌──────────────────────────────┐
│ ←  Bench Press           ⋮   │
│    Dada                      │
│ 1RM terbaik                  │
│ 133,3 kg            [🏆 PR]  │
│ 12 sesi · 18,4 t volume      │
│ ┌──────────────────────────┐ │
│ │ Perkembangan 1RM  3B 1T  │ │
│ │        ╭──╮●             │ │
│ │   ╭────╯  ╰──╮           │ │
│ │ ──╯          ╰──          │ │
│ └──────────────────────────┘ │
│ Rekor terbaru                │
│ 8 Des · 100×10 · 133,3 kg PR │
│ Sesi                         │
│ 8 Des 2026   3 set · 2.325 kg│
│ 5 Des 2026   2 set · 1.560 kg│
└──────────────────────────────┘
```

- Header: nama + kelompok otot, 1RM terbaik ukuran Display, badge PR, stat sekunder.
- Grafik 1 titik per sesi (1RM terbaik), range chip 1B/3B/1T/Semua. Titik PR putih dengan ring luar dan label nilai.
- Sumbu Y menampilkan minimal tiga label kg (mis. 100/120/140) dan titik terakhir diberi label langsung; jangan hanya mengandalkan bentuk garis.
- Sediakan tombol "Lihat data" yang membuka tabel tanggal + 1RM + set terbaik sebagai fallback grafik.
- "Butuh minimal 2 sesi untuk grafik" bila data kurang.
- Timeline rekor: tanggal, set pemicu, nilai baru; maks 5 terakhir + "Lihat semua".
- Daftar sesi: tanggal, ringkasan set, volume, badge PR bila ada; tap → edit, `⋮` → hapus dengan konfirmasi.
- Chart dapat disentuh: tooltip tanggal + 1RM + set terbaik; area sentuh tiap titik minimal 48×48 walau titik visualnya 4–9 px.

### 9.6 Timer Istirahat

```
┌──────────────────────────────┐
│ SET 2 · BENCH PRESS          │
│                              │
│          ╭────────╮          │
│         │  01:30   │         │
│         │ tersisa  │         │
│          ╰────────╯          │
│                              │
│   (60) (90) (120) (180)      │
│                              │
│    ↺      ( ⏸ )      ⏭       │
│                              │
│ Bunyi + getar saat selesai   │
│ ──────────────────────────── │
│ Beranda  Gerakan   Timer     │
└──────────────────────────────┘
```

- Timer adalah tab utama, jadi navbar terlihat dan tidak ada tombol tutup. Ring 260–280, ketebalan 10, ujung membulat; sisa waktu 64/800 tabular.
- Preset chip; default 90 detik (bisa diubah di konstanta).
- Kontrol: reset 44 di `surface`, play/pause 72 putih dengan ikon hitam, skip 44.
- Selesai: ring putih penuh, teks "Istirahat selesai", getar + bunyi, tombol "Ulangi 90 s" menjadi putih.
- Timer berjalan di controller agar tetap hidup saat layar ditutup; kembali ke app memulihkan sisa waktu.
- Kurangi kecerahan? Tidak; biarkan mengikuti sistem.

## 10. Interaksi & motion

- Transisi halaman: fade-through 220 ms. Bottom sheet: 280 ms ease-out.
- Tekan tombol: scale 0.98 selama 100 ms; haptic ringan saat menambah set.
- Grafik: garis digambar 600 ms ease-out saat pertama tampil; tidak berulang.
- PR: badge muncul dengan scale 1 → 1.06 → 1 (200 ms) + haptic medium. Tanpa confetti.
- Timer selesai: getar pola notifikasi + bunyi sistem; tidak ada animasi layar penuh.
- Semua animasi menghormati `MediaQuery.disableAnimations` / reduced motion.
- Pull-to-refresh tidak diperlukan (data lokal); sinkronisasi ulang otomatis setelah simpan/hapus.

## 11. Aksesibilitas

- Kontras teks minimal 4.5:1; putih/hitam hanya untuk aksi dan angka, bukan untuk teks paragraf di atas abu muda.
- Kontras non-teks untuk input dan kontrol minimal **3:1** memakai `borderInteractive`; border dekoratif tidak boleh dipakai sebagai satu-satunya penanda field.
- Target sentuh minimal 48×48; jarak antar target 8. Ikon visual boleh 20–40, tetapi hit area tetap 48.
- Jangan mengandalkan warna: PR = ikon + teks; error = ikon + pesan; grafik punya label teks; filter terpilih juga punya status `selected` di semantics.
- `Semantics` untuk grafik: "Grafik 1RM Bench Press, 12 sesi, terakhir 133,3 kilogram"; sediakan tabel data sebagai alternatif.
- Dukung text scale hingga 1.3; hindari tinggi tetap pada teks (kartu memakai padding, bukan `SizedBox` tinggi). Tinggi baris set memakai `minHeight`, bukan `height`.
- Input beban: `keyboardType: TextInputType.numberWithOptions(decimal: true)`, `inputFormatters`; repetisi: angka bulat. Ukuran teks input 16 sp.
- Input inline set: beri `label`/`semanticLabel` "Beban set 1" dan "Repetisi set 1"; state fokus wajib terlihat (fill + border 3:1 + ring), state idle tanpa border tetap dapat difokuskan lewat keyboard.
- Fokus keyboard terlihat (ring putih 2 px di gelap, hitam 2 px di terang); tombol punya label aksi, bukan hanya ikon.
- Teks minimum: body/input 16 sp, caption 12 sp, overline 11 sp. Tidak ada teks 8–10 sp di implementasi.

## 12. Konten & format

- Bahasa Indonesia, sapaan "kamu" tidak dipakai di label teknis; gunakan kalimat perintah singkat.
- Angka: desimal koma, ribuan titik (`12.480 kg`), satu desimal untuk 1RM (`133,3`). Beban bulat tetap tanpa desimal di input (`100`), tetapi 1RM selalu satu desimal (`80,0`).
- Satuan `kg` dan `rep` selalu **inline di samping angka**, tidak pernah turun ke baris bawah. Contoh: `133,3 kg`, bukan `133,3` lalu `kg` di bawah.
- Tanggal: "Selasa, 8 Des 2026"; di daftar pakai relatif "2 hari lalu" bila < 7 hari.
- Volume besar: tampilkan kg sampai 99.999, lalu ton (`18,4 t`).
- Empty copy: "Belum ada latihan minggu ini. Mulai dari sesi pertama, yuk." — selalu diikuti satu aksi.
- Error copy: "Gagal memuat data. Coba lagi."; error validasi spesifik dan di bawah field.

## 13. Implementasi di Flutter

- Tambah `lib/core/dimens.dart` (spacing, radius, durasi, elevasi) dan `lib/core/app_colors.dart`; jangan menaruh hex di widget.
- `ThemeData(useMaterial3: true)` dengan `ColorScheme` eksplisit untuk dark dan light; `scaffoldBackgroundColor: bg`.
- Text theme dari Plus Jakarta Sans, lalu terapkan `FontFeature.tabularFigures()` pada gaya angka (Display, H1, nilai metrik).
- `CardTheme`, `InputDecorationTheme`, `FilledButtonTheme`, `ChipTheme`, `SnackBarTheme`, `DialogTheme` diisi sekali di `app_theme.dart`.
- Komponen bersama: `StatCard`, `PrBadge`, `ExerciseTile`, `SetEditorRow`, `EmptyState`, `ErrorState`, `SkeletonList`, `SectionHeader`, `PrimaryButton`.
- Dark default mengikuti sistem (`ThemeMode.system`), dengan opsi paksa gelap di pengaturan bila diperlukan.
- Status bar transparan, ikon terang di tema gelap; `SystemUiOverlayStyle` di AppBar.
- fl_chart: warna dari token, grid hanya horizontal, label sumbu Y 12 sp muted, tooltip memakai `surfaceAlt`, `touchSpotThreshold` diperbesar agar titik mudah disentuh.
- Font: bundel `Plus Jakarta Sans` di `assets/fonts/` + daftar di `pubspec.yaml` agar demo tetap berjalan tanpa internet.
- **Token semantik, bukan nama warna:** `appColors.accent` (aksi/progres/PR), `appColors.border` (dekoratif), `appColors.borderInteractive` (input/kontrol). Widget tidak boleh memakai `Colors.white` langsung.
- **Radius/elevasi dari token:** `AppRadius.input = 16`, `card = 20`, `sheet = 28`; `AppElevation.e1/e2`. Jangan menulis `BorderRadius.circular(23)`.
- **Satu keluarga ikon:** Material Symbols Rounded untuk seluruh aplikasi; jangan mencampur ikon custom preview dengan Material di kode.
- `FilledButton` dan `IconButton` diberi `minimumSize: Size(48, 48)` / `constraints` 48 agar target sentuh tidak mengecil.
- Simpan 13 test logika + minimal 3 widget test untuk state kosong/loading/error dan validasi form.

## 14. Checklist handoff desain

- [ ] Semua warna dari token semantik, tidak ada `Colors.white` atau hex lepas di widget.
- [ ] Outline input/kontrol memakai `borderInteractive` dan terukur ≥ 3:1 di kedua tema.
- [ ] Teks body/input 16 sp, caption 12 sp; tidak ada teks di bawah 11 sp.
- [ ] Enam layar + dialog konfirmasi + bottom sheet menu sudah mengikuti spesifikasi.
- [ ] Empty, loading, error, dan state "grafik belum cukup data" ada di setiap layar data.
- [ ] PR selalu ikon + teks, termasuk di baris set; bukan hanya putih/tebal.
- [ ] Input inline set tanpa border saat idle, tetapi fokusnya terlihat jelas dan bisa dicapai dengan keyboard.
- [ ] Grafik punya label sumbu Y, label titik terakhir, semantics, dan tabel data alternatif.
- [ ] Semua target sentuh ≥ 48 dp; teks tetap rapi di text scale 1.3.
- [ ] Bottom nav hanya 3 tab di layar utama, tanpa FAB; aksi Catat tetap di Beranda. State aktif punya indikator bentuk, bukan warna saja.
- [ ] Format angka Indonesia konsisten (koma desimal, titik ribuan).
- [ ] `flutter analyze` bersih dan 13 unit test + widget test state lulus sebelum demo.
