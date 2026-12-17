# Skrip Demo Consis

Durasi ±6 menit. Semua data lokal; tidak perlu internet.

## Persiapan

1. Pastikan APK terbaru terpasang dan data aplikasi kosong (opsional:
   Settings → Apps → Consis → Storage → Clear data).
2. Buka app. Layar Beranda menampilkan empty state dan tombol
   **Isi contoh gerakan**.

## Alur demo

1. **Isi contoh gerakan** — tekan tombol di hero Beranda. Snackbar
   "6 gerakan contoh ditambahkan" muncul. Buka tab **Gerakan**: Bench Press,
   Squat, Deadlift, Overhead Press, Barbell Row, Pull-up tampil dengan 0 sesi.
2. **Validasi duplikat** — tekan `+ Gerakan`, isi nama `bench press`, pilih
   Dada, Simpan. Pesan inline **"Nama gerakan sudah ada"** muncul di bawah field
   (bukan snackbar). Batal.
3. **Sesi pertama** — Beranda → **Catat Latihan** → pilih Bench Press.
   Isi beban `80`, rep `5`. 1RM inline langsung `93,3 kg` dan baris
   **Personal Record · 93,3 kg** muncul. Tekan ikon **?** di sebelah tulisan
   `1RM` untuk memunculkan bubble petunjuk 1RM (rumus Epley + contoh); tap di
   luar bubble untuk menutupnya. Simpan.
4. **Sesi kedua + PR** — Catat Latihan → Bench Press → beban `100`, rep `10`.
   1RM `133,3 kg`, potensi PR tampil. Simpan → snackbar
   **"PR baru: Bench Press 133,3 kg"**. Perhatikan prefill "Sama seperti
   terakhir" pada sesi ini.
5. **Bukan PR** — Catat Latihan → Bench Press → `80` × `1`. 1RM `80,0 kg`
   (bukan 82,7). Tidak ada baris PR. Simpan.
6. **Riwayat + grafik** — Beranda → Bench Press (kartu PR terbaru atau sesi
   terakhir). Tunjukkan:
   - 1RM terbaik `133,3 kg` + badge PR,
   - grafik naik dengan sumbu Y kg, titik PR, label nilai terakhir,
   - chip 1B/3B/1T/Semua,
   - tombol **Lihat data** (tabel alternatif grafik),
   - timeline rekor dan daftar sesi.
7. **PR dihitung ulang** — buka sesi `80 × 5` (sesi paling awal), ubah menjadi
   `105 × 10`, simpan. 1RM menjadi `140,0 kg` dan PR pindah ke sesi itu;
   grafik ikut naik.
8. **Hapus** — dari daftar sesi, `⋮` → Hapus sesi `105 × 10`. Konfirmasi.
   PR kembali ke `133,3 kg` (sesi `100 × 10`), grafik dan badge menyesuaikan.
9. **Timer** — tab Timer, pilih preset `60 d`, tekan play. Tunjukkan ring
   berjalan dengan efek glow tipis yang mengikuti busur progress (menyala
   penuh saat selesai, memudar saat dijeda), pause/reset, lalu **Lewati** untuk memperlihatkan state
   "Istirahat selesai" + tombol "Ulangi 60 d" (bunyi + getar di perangkat).
   Ketuk angka waktu di ring, isi `0` menit `45` detik, **Pakai & Simpan**:
   pill `45 d` muncul dan langsung aktif. Ketuk pill itu untuk memunculkan
   ikon close, lalu hapus — durasi kembali ke 90 d. Tutup-buka app untuk
   menunjukkan preset custom tersimpan.
10. **Persistensi** — tutup app sepenuhnya (recent apps → swipe), buka lagi.
    Beranda tetap menampilkan volume, PR, dan sesi terakhir. Data bertahan.
11. **Profil** — ketuk avatar di kanan atas Beranda, ganti nama menjadi
    `Rina`, pilih foto dari galeri, lalu **Simpan Profil**. Sapaan Beranda
    berubah menjadi "Halo, Rina" dan avatar menampilkan foto. Tutup-buka app
    untuk menunjukkan profil tetap tersimpan.
12. **Tema** — ketuk toggle di samping avatar: ikon bulan di bulatan berganti
    matahari dan seluruh app berganti ke tema terang; ketuk lagi untuk kembali
    gelap. Tutup-buka app untuk menunjukkan pilihan tema tersimpan.
13. **Konsistensi** — gulir Beranda ke bagian Konsistensi: heatmap 52 minggu
    dengan sel yang makin putih sesuai jumlah set per hari, label bulan dan
    Sen/Rab/Jum/Min, ringkasan "X hari · Y set", legenda, dan tooltip tanggal +
    set saat sel ditekan lama. Geser heatmap ke kiri untuk melihat minggu lama.

## Bukti kualitas (bila diminta)

```bash
flutter analyze   # No issues found!
flutter test      # semua test lulus (unit + widget + text scale)
```

- 91 test: logika 1RM/PR/stats/validators, mapping model, database (FK cascade,
  CHECK, persist, transaksi), repository, widget state & validasi.
- Uji text scale 1.3 dan tema terang pada Beranda, Gerakan, Form Sesi, Riwayat,
  dan Timer.
