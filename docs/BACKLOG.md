# BACKLOG — Issue Plan Consis

Rencana issue untuk repo GitHub. Satu issue = satu unit kerja yang bisa selesai dalam satu branch/PR. Urutan berdasarkan dependency, bukan numbering acak.

## Repo & label

- Repo default: `consis-uas` (private). Ganti nama jika perlu.
- Branch default: `main`.
- Milestone: `MVP UAS`.
- Labels: `area:data`, `area:logic`, `area:ui`, `area:qa`, `priority:p0`, `priority:p1`, `status:ready`, `status:blocked`.
- Format branch: `feat/<issue>-<slug>`; PR body wajib `Closes #<issue>`.

## Daftar issue

| # | Issue | Depends | Labels | Acceptance inti |
|---|---|---|---|---|
| 1 | Scaffold Flutter + dependencies + theme tokens | — | area:ui, p0 | `flutter create consis`, Provider/sqflite/fl_chart/intl, `app_colors`, `dimens`, `app_theme`, dark/light, analyze bersih |
| 2 | Model + fromMap/toMap | 1 | area:data, p0 | Exercise, WorkoutSession, SetEntry; mapping round-trip; unit test model |
| 3 | Database helper + schema | 1,2 | area:data, p0 | 3 tabel, FK cascade, index, transaksi sesi+set, buka/tutup persist |
| 4 | Repositories gerakan & sesi | 3 | area:data, p0 | CRUD gerakan, simpan/edit/hapus sesi, query riwayat, mapping exception duplikat |
| 5 | Logic Epley 1RM + test | 2 | area:logic, p0 | 100×10=133,3; 80×1=80,0; pembulatan; invalid args; minimal 4 test |
| 6 | Deteksi PR + test | 5 | area:logic, p0 | 120→125 PR; 120→118 bukan; seri bukan; PR per gerakan; minimal 5 test |
| 7 | Validasi + stats + test | 2,5 | area:logic, p0 | Validator form; volume; weekly stats; chart points sorted; total 13 test |
| 8 | Controllers + AsyncState | 4,5,6,7 | area:logic, p0 | Exercise/Session/Home/RestTimer controller; loading/data/error; repository injection |
| 9 | App shell + navbar 3 tab + Beranda | 8 | area:ui, p0 | Shell 3 tab; navbar 1 px; Beranda hero/PR/sesi; Catat CTA; empty/loading/error |
| 10 | Daftar gerakan + form CRUD | 4,8 | area:ui, p0 | List, search, filter, add/edit/delete, validasi inline, empty/error, isi contoh |
| 11 | Form sesi inline | 4,5,6,8 | area:ui, p0 | Picker, set card, input focus-only, 1RM inline, add/delete, PR banner, simpan/edit, validasi |
| 12 | Riwayat + grafik + PR | 6,8 | area:ui, p0 | Best 1RM, fl_chart + sumbu Y + Lihat data, timeline PR, daftar sesi, edit/hapus |
| 13 | Timer istirahat | 8 | area:ui, p1 | Countdown, preset, start/pause/reset, getar/bunyi, state controller, dispose |
| 14 | Final QA + README + demo | semua | area:qa, p0 | Analyze bersih, 13 test lulus, widget test state, README, skrip demo, dark/light + text scale 1.3 |

## Aturan pengerjaan oleh AI

1. Baca `RANCANGAN.md`, `DESIGN.md`, `HANDOFF.md`, dan issue yang dipilih.
2. Ambil hanya issue berlabel `status:ready` dengan dependency tertutup.
3. Buat branch `feat/<issue>-<slug>`, implement, jalankan test + `flutter analyze`.
4. Commit kecil dan jelas; buka PR dengan `Closes #<issue>`, ringkas perubahan dan bukti test.
5. Jangan mengerjakan issue berikutnya sebelum PR issue aktif selesai/di-merge, kecuali diminta.
6. Jika ada blocker desain/data, tulis komentar di issue dan tandai `status:blocked`; jangan improvisasi yang mengubah keputusan final di `HANDOFF.md`.

## Perintah awal di thread build

```bash
git init
gh repo create PutraKrishna/consis-uas --private --source . --remote origin
git add .
git commit -m "docs: rancangan dan desain Consis"
git push -u origin main
```

Lalu buat label, milestone, dan 14 issue dari tabel di atas. Issue #1 langsung `status:ready`; sisanya `status:blocked` sampai dependency tertutup.

## Prompt untuk thread build

> Baca RANCANGAN.md, DESIGN.md, HANDOFF.md, dan BACKLOG.md. Buat repo GitHub private `consis-uas` (ganti jika sudah ada), push dokumen, lalu buat milestone, label, dan 14 issue dari BACKLOG.md. Mulai kerjakan issue #1 di branch sendiri, buka PR dengan `Closes #1`, lalu lanjut issue berikutnya yang dependency-nya sudah tertutup. Jangan redesign; ikuti keputusan final di HANDOFF.md. Setiap issue harus selesai dengan test dan `flutter analyze` bersih sebelum lanjut.
