# ADR-0003 — Adaptive Responsive Layout dan Kerangka Slide TV

Status: **PROPOSED** · Tanggal: 2026-12-02

## Konteks

Arah desain awal ELFAN TV mengunci aplikasi pada rasio **16:9** dengan enam slide berukuran tetap.
Ketentuan itu tercatat di `AGENTS.md` §5 dan `REQUIREMENTS.md` T-01.

Kenyataan perangkat tidak mendukung satu rasio tunggal:

- Android TV dapat melaporkan ukuran logis yang berbeda-beda (mis. 960×540 dp pada density 2.0,
  atau 1920×1080 dp), dan sebagian panel bukan 16:9.
- ELFAN Admin dipakai di desktop (lebar besar, banyak data) dan perlu tetap dapat dipakai di tablet
  serta ponsel untuk aksi cepat.
- Memperkecil layout desktop ke ponsel menghasilkan target sentuh kecil dan hierarki informasi yang
  salah; membesarkan layout tablet ke TV menghasilkan teks tidak terbaca dari 3–5 m dan navigasi
  yang tidak cocok untuk remote.

Revisi arah desain 2026-12-02 menetapkan **Adaptive Responsive Design** sebagai pengganti fixed 16:9,
dengan empat kategori perangkat dan kewajiban kerangka slide TV yang konsisten.

## Keputusan

1. **Adaptive, bukan fixed aspect ratio.** Aplikasi tidak dikunci pada 16:9. Komposisi ditentukan oleh
   kelas ukuran ruang, mode presentasi, dan mode input.
2. **Lima `WindowClass`** untuk layout: `compact` (< 600 dp), `medium` (600–839), `expanded` (840–1199),
   `large` (1200–1599), `extraLarge` (≥ 1600). Nilai ini kandidat dan menunggu persetujuan (P-04).
3. **TV adalah mode presentasi, bukan breakpoint.** Deteksi TV berbasis platform/perangkat
   (Android + leanback, tanpa layar sentuh), bukan lebar dp, karena TV 1080p dapat lebih sempit dari tablet.
4. **Pemisahan komponen dari aturan layout.** Token dan komponen presentasional tidak mengetahui
   perangkat; empat shell (`TvShell`, `DesktopShell`, `TabletShell`, `MobileShell`) yang menentukan
   komposisi, navigasi, dan kedalaman informasi.
5. **Satu sumber kebenaran adaptif.** `WindowClass` dihitung sekali di shell dan dibagikan lewat scope;
   `LayoutBuilder` untuk constraint ruang, `MediaQuery` hanya untuk nilai global.
6. **Kerangka slide TV tetap.** `SlideStage` berkanvas 1920×1080 unit, diskalakan seragam sekali
   (`min(w/1920, h/1080)`, `BoxFit.contain`), dengan area aman overscan 96/54, region header 120 /
   content 708 / footer 96, grid 12×6 (kolom 122, baris 98, gutter 24), dan tipografi terkunci per peran.
   Tidak ada scaling, autosize, atau zoom per slide.
7. **Konten dan fungsi konsisten lintas perangkat.** Yang berbeda hanya komposisi, jumlah kolom,
   kedalaman informasi, dan pola navigasi.

Spesifikasi lengkap: `docs/01-project/DESIGN_SPECIFICATION.md`.

## Konsekuensi

- **Positif**
  - Satu design system dipakai empat perangkat; biaya perawatan token dan komponen lebih rendah.
  - TV tetap konsisten antar-resolusi karena hanya ada satu skala di level stage.
  - Aksesibilitas lebih mudah dipenuhi per konteks (target sentuh, fokus remote, teks besar TV).
  - Penambahan perangkat baru (mis. tablet besar) tidak memerlukan layout baru, cukup pemetaan shell.
- **Negatif / biaya**
  - Empat shell dan matriks pengujian menambah pekerjaan awal dibanding satu layout.
  - Deteksi TV membutuhkan kode platform-specific yang belum dipilih mekanismenya (P-08).
  - Angka breakpoint dan token masih kandidat; implementasi tertahan sampai disetujui.
- **Netral**
  - Kanvas 1920×1080 tetap dipakai **hanya** di dalam slide TV sebagai alat konsistensi, bukan sebagai
    rasio aplikasi. Ini tidak bertentangan dengan keputusan adaptive.

## Alternatif yang Dipertimbangkan

| Alternatif | Alasan ditolak |
| --- | --- |
| Tetap fixed 16:9 untuk semua perangkat | Tidak dapat memenuhi desktop dashboard, tablet touch, dan mobile single-column sekaligus |
| Satu layout desktop yang diskalakan ke semua ukuran | Teks TV tidak terbaca dari jauh; target sentuh mobile terlalu kecil; hierarki informasi salah |
| Layout terpisah total per perangkat | Duplikasi komponen dan design system; inkonsistensi identitas dan biaya perawatan tinggi |
| Deteksi TV berdasarkan lebar layar | TV 1080p dapat melaporkan 960×540 dp sehingga salah diklasifikasikan sebagai tablet |
| Autosize teks per slide agar "selalu muat" | Menyebabkan ukuran teks berbeda antar-slide — dilarang oleh D-07 |

## Risiko dan Mitigasi

| Risiko | Mitigasi |
| --- | --- |
| Breakpoint salah klasifikasi pada perangkat tertentu | Uji batas 599/600/839/840/1199/1200/1599/1600; deteksi TV terpisah dari lebar |
| Layout TV berubah karena setelan font sistem | Normalkan `textScaler` di mode TV; ukuran dasar besar; uji di perangkat nyata |
| Konten slide melebihi slot | Anggaran teks + ellipsis terdefinisi + peringatan mode debug; bukan mengecilkan font |
| Duplikasi aturan layout di layar | Kontrak lapisan: komponen dilarang membaca lebar/`WindowClass`; review kode |
| Token kandidat dipakai sebagai final | Status dokumen `PROPOSED`; P-01…P-07 harus diputuskan sebelum implementasi |
| Overscan memotong UI di TV tertentu | Area aman 5% dan pengujian pada TV nyata |

## Implementasi

Belum ada. `apps/tv` dan `apps/admin` masih kosong. Dokumen ini hanya menetapkan kontrak desain;
tidak ada kode Flutter, dependency, atau perubahan backend.

Rencana modul saat implementasi:

- `core/adaptive`: breakpoint, `WindowClass`, `InputMode`, scope.
- `layouts`: empat shell.
- `ui/slides`: `SlideStage`, region, transisi.
- `ui/components`: komponen tanpa kesadaran perangkat.

## Terbuka

- P-01 warna final; P-02 font; P-03 famili ikon; P-04 breakpoint; P-05 skala tipografi/spacing;
  P-06 dark mode Admin; P-07 durasi rotasi slide dan perilaku jeda; P-08 mekanisme deteksi TV.
- Konvensi lokasi ADR: ADR ini ditempatkan di `docs/adr/` sesuai permintaan eksplisit, sementara
  `AGENTS.md` §4 dan ADR-0001/0002 memakai `docs/02-architecture/decisions/`. Konsolidasi lokasi
  menunggu keputusan pemilik proyek.
- Kebijakan versi design system dan proses persetujuan perubahan token.

## Referensi

- `docs/01-project/DESIGN_SPECIFICATION.md` — spesifikasi lengkap.
- `docs/01-project/REQUIREMENTS.md` — T-01 (direvisi), N-06, N-07.
- `docs/02-architecture/SYSTEM_ARCHITECTURE.md` — batas layanan TV/Admin.
- `AGENTS.md` §5 — aturan UI/UX.
- Skill `ui-ux-pro-max`: panduan `LayoutBuilder`, *Touch Target Size*, *Color Contrast*,
  *Reduced Motion*, *Text Reflow*, *Keyboard Navigation*; palet LMS dan pasangan *Corporate Trust*
  sebagai kandidat.
