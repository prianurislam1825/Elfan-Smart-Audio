# ELFAN TV — Slide 1 (Salam)

Status: **IMPLEMENTED** · Tanggal: 2026-12-03 (revisi konten Product Owner 2026-12-03) · Lingkup: `apps/tv/` saja

Dokumen ini mencatat implementasi nyata Slide 1 ELFAN TV dengan Flutter. Semua angka hasil
pemeriksaan di §9 diambil dari perintah yang benar-benar dijalankan pada mesin pengembangan ini.

## 1. Ruang Lingkup dan Hasil

- Proyek Flutter dibuat di `apps/tv/` (sebelumnya kosong). Tidak ada proyek Flutter kedua.
- Slide 1 diimplementasikan penuh dengan Flutter Widgets — **tanpa** WebView, HTML, atau CSS.
- **Revisi 2026-12-03:** judul “Welcome / Salam”, salam Latin, dan kalimat sambutan Indonesia
  dihapus. Basmalah, satu salam Arab lengkap, dua logo resmi, identitas ELFAN SMART AUDIO, jam
  digital, dan tanggal Hijriah **aktual** tetap tampil.
- Slide 2–6 **belum** disentuh. Tidak ada backend, database, API, atau konfigurasi server yang diubah.
- Prototype HTML lama (`docs/01-project/slide1_prototype.html`, `slide1_exploration_preview.html`)
  tidak dihapus dan tidak dijadikan acuan kode.

## 2. File yang Dibuat / Diubah

### 2.1 Proyek dan konfigurasi

| File | Perubahan |
| --- | --- |
| `apps/tv/pubspec.yaml` | Nama paket `elfan_tv`, deklarasi `assets/branding/`, dependency `hijri: ^3.0.1` (kalender Hijriah). `cupertino_icons` tidak dipakai. |
| `apps/tv/android/app/src/main/AndroidManifest.xml` | `uses-feature` leanback + touchscreen opsional, `android:banner`, kategori `LEANBACK_LAUNCHER`, orientasi landscape, label `ELFAN TV`. |
| `apps/tv/assets/branding/logo alwustho.png` | Salinan byte-identik dari `assets/branding/` root repo (nama file asli dipertahankan). |
| `apps/tv/assets/branding/Elfan AI Academy Logo Transparent 2.png` | Salinan byte-identik dari `assets/branding/` root repo. |
| `apps/tv/android/`, `apps/tv/windows/`, `apps/tv/web/` | Scaffolding hasil `flutter create`. |
| `apps/tv/test/widget_test.dart` | Test Slide 1: batas `WindowClass`, `PresentationMode`, aset logo, konversi Hijriah, kanvas TV 1920×1080, letterbox, compact, dua panel. |

### 2.2 Kode aplikasi

| File | Isi |
| --- | --- |
| `lib/main.dart` | Entry point; full-screen kiosk (`immersiveSticky`). |
| `lib/app.dart` | `MaterialApp` + tema ELFAN + host Slide 1. |
| `lib/design/elfan_colors.dart` | Token warna semantik (dark-first). |
| `lib/design/elfan_spacing.dart` | Skala spacing, radius, motion. |
| `lib/design/elfan_typography.dart` | `TextRole` + `ElfanTypeScale` per konteks (tv/desktop/tablet/mobile). |
| `lib/design/elfan_theme.dart` | `ThemeData` gelap dari token. |
| `lib/core/adaptive/adaptive.dart` | `WindowClass` (breakpoint) + `PresentationMode` (tvSlides/adaptive). |
| `lib/core/layout/slide_canvas.dart` | Geometri kanvas 1920×1080, safe area 96/54, region 120/708/96, grid 12×6, K-1 998+24+706. |
| `lib/core/layout/slide_stage.dart` | `SlideStage`: satu kali skala `BoxFit.contain`, letterbox berwarna background, `textScaler` dinormalkan. |
| `lib/core/format/indonesian_date.dart` | Format tanggal/jam Indonesia tanpa package `intl`. |
| `lib/core/format/hijri_date.dart` | Konversi Umm al-Qura (`hijri` 3.0.1) → `HijriDate` + nama bulan Indonesia, offset institusi, fallback di luar rentang tabel. |
| `lib/ui/components/hijri_date_label.dart` | Label tanggal Hijriah live (refresh tiap menit), `FittedBox` agar tidak terpotong. |
| `lib/ui/components/hijri_date_placeholder.dart` | Placeholder lama; **tidak lagi dipakai** (dipertahankan, tidak dihapus). |
| `lib/ui/components/brand_logo.dart` | Logo asli dalam slot persegi, `BoxFit.contain`, fallback wordmark teks. |
| `lib/ui/components/digital_clock.dart` | Jam `HH:mm` + detik sebagai satu komponen: detik `0.38 ×` jam, sejajar baseline, slot lebar tetap; tabular figures; tick per detik hanya pada subtree ini. |
| `lib/ui/components/slide_indicator.dart` | Indikator posisi (6 bar + `1 / 6`). |
| `lib/ui/components/slide_backdrop.dart` | Latar gradien statis (tanpa blur filter). |
| `lib/ui/slides/welcome/welcome_copy.dart` | Seluruh teks yang disetujui + path aset. |
| `lib/ui/slides/welcome/welcome_layout.dart` | Kontrak layout Slide 1 untuk TV dan adaptive. |
| `lib/ui/slides/welcome/welcome_slide.dart` | Komposisi Slide 1 (header, dua panel, footer). |
| `lib/screens/slide1_screen.dart` | Host: `SlideStage` (TV) atau layout adaptif + binding D-pad. |

## 3. Struktur Widget

```
ElfanTvApp (MaterialApp, ElfanTheme.dark)
└─ Slide1Screen                 mode: tvSlides | adaptive
   ├─ [tvSlides] SlideStage     kanvas 1920×1080, skala tunggal
   │  └─ WelcomeSlide           WelcomeLayout.tv
   └─ [adaptive] SafeArea + LayoutBuilder
      └─ WelcomeSlide           WelcomeLayout.adaptive(WindowClass)

WelcomeSlide
└─ SlideBackdrop
   └─ Padding(safe area)
      └─ Column
         ├─ header  (SizedBox 120) : _SlideHeader
         │                            ├─ aksen vertikal (primary)
         │                            ├─ eyebrow "ELFAN TV" (tanpa judul slide)
         │                            └─ _DateLabel (tanggal Indonesia, refresh tiap menit)
         ├─ content (Expanded / 708)
         │   ├─ _GreetingPanel : basmalah → salam Arab lengkap (2 baris display, di-fit)
         │   └─ _IdentityPanel : _BrandLockup (2 logo + divider) → "ELFAN SMART AUDIO"
         │                        → DigitalClock → HijriDateLabel
         └─ footer  (SizedBox 96)  : lokasi TV (placeholder) + SlideIndicator 1 / 6
```

Komponen presentasional (logo, jam, tanggal, indikator, backdrop) tidak membaca lebar layar atau
`WindowClass`; keputusan komposisi hanya ada di `WelcomeLayout` + `Slide1Screen`.

## 4. Token Desain

Warna, spacing, radius, motion, dan tipografi diambil dari `DESIGN_SPECIFICATION.md` §5–§7 apa adanya
(palet masih `PROPOSED`, P-01). Tidak ada hex atau ukuran font hardcoded di layar.

Peran tipografi TV (unit kanvas): `display 104`, `heading1 80`, `heading2 64`, `heading3 48`,
`bodyLarge 40`, `body 36`, `caption 28`. Jam memakai `display`; salam Arab memakai batas atas
`1.08 × display` dengan `height 1.72` agar harakat tidak menyentuh baris kedua. Blok salam di-fit ke
panel dengan `FittedBox(scaleDown)` — satu-satunya penyesuaian ukuran otomatis, dan hanya ke bawah,
sehingga teks tidak pernah di-ellipsis atau terpotong. Ukuran tanggal Hijriah memakai `heading3`
dengan `FittedBox` yang sama di dalam kartu.

Detik bukan angka terpisah: di dalam [DigitalClock] detik dirender pada baseline jam, berukuran
`0.38 ×` ukuran jam, dengan jarak `0.08 ×` ukuran jam dan slot lebar tetap dua digit tabular.
Kartu identitas membagi sisa ruang vertikal secara merata lewat dua `Spacer` (antara identitas dan
jam, serta di bawah tanggal Hijriah), sehingga jarak identitas→jam tidak lagi menjadi ruang kosong
terbesar di kartu.

## 5. Layout Adaptif

| Konteks | Dua panel | Tipe | Padding luar | Header/Footer | Catatan |
| --- | --- | --- | --- | --- | --- |
| TV (`tvSlides`) | Ya (998 + 24 + 706) | kanvas (104/80/64/48/40/36/28) | 96×54 (overscan) | 120 / 96 | `SlideStage`, skala sekali, rasio 16:9 |
| `expanded` (840–1199) | Ya (7 : 5) | tablet | 32×24 | 80 / 68 | |
| `large` (1200–1599) | Ya (7 : 5) | desktop | 40×28 | 88 / 72 | |
| `extraLarge` (≥1600) | Ya (7 : 5) | desktop | 48×32 | 96 / 80 | |
| `medium` (600–839) | Tidak, stacked + scroll | tablet | 28×20 | 64 / 56 | tanggal panjang |
| `compact` (<600) | Tidak, stacked + scroll | mobile | 20×16 | 56 / 48 | tanggal pendek |

`WindowClass` dihitung sekali dari constraint (`LayoutBuilder`) di `Slide1Screen`; lebar ≥840
dengan tinggi <600 diperlakukan `compact` (§4.2 aturan 4).

## 6. Kepatuhan Kerangka TV

- Kanvas 1920×1080 unit, skala tunggal `min(w/1920, h/1080)`; layar non-16:9 hanya letterbox.
- Region tetap: header 120 + gap 24 + content 708 + gap 24 + footer 96 = 972 (area aman).
- K-1: 998 + 24 + 706 = 1728.
- Tanpa scroll, tanpa sidebar, tanpa hover; indikator slide dan lokasi TV di footer area aman.

## 7. Konten

| Elemen | Sumber |
| --- | --- |
| Basmalah + satu salam Arab lengkap | Teks disetujui (konstanta di `welcome_copy.dart`); salam dipecah menjadi dua baris display dengan kata dan urutan identik |
| Logo Alwustho Technologies & Elfan AI Academy | File resmi dari Product Owner, dirender apa adanya (`BoxFit.contain`) |
| `ELFAN SMART AUDIO` | Identitas sistem yang disetujui |
| Jam | `DateTime.now()` perangkat, diperbarui tiap detik |
| Tanggal Masehi | `DateTime.now()`, format `id-ID` manual |
| Tanggal Hijriah | **Dihitung** dari tanggal lokal perangkat (Umm al-Qura, `hijri` 3.0.1), format `23 Jumadil Akhir 1448 H`; offset institusi `0` |
| Lokasi TV | **Placeholder** “Lokasi TV · belum dikonfigurasi” |
| Indikator | `1 / 6` |

Tidak ada lagi judul slide, salam Latin (`Assalamu'alaikum …`), atau kalimat sambutan Indonesia.

## 8. Navigasi Remote

Slide 1 tidak memiliki kontrol interaktif (tidak ada yang perlu difokuskan), sehingga remote tidak
memiliki target palsu. Tombol panah kiri–kanan baru aktif jika host rotasi memberi
`onNextRequested` / `onPreviousRequested` pada `Slide1Screen`; wiring enam slide belum dibuat.

## 9. Hasil Verifikasi (dijalankan 2026-12-03)

| Pemeriksaan | Perintah | Hasil |
| --- | --- | --- |
| Analisis statis | `flutter analyze` | **No issues found!** |
| Test | `flutter test` | **14 test lulus** — batas `WindowClass`, `PresentationMode`, anchor konversi Hijriah + offset institusi, integritas teks salam, aset logo, kanvas TV 1920×1080, letterbox 21:9, compact 390×844, dua panel 840×600 / 1024×768 / 1200×600 / 1280×720 / 1440×700 |
| Build web | `flutter build web --release --dart-define=ELFAN_PRESENTATION=tv` | **Berhasil** (`build/web`) |
| Render nyata (TV) | Chrome headless 1920×1080 pada build release, tunggu decode aset | Slide 1 tampil sesuai komposisi §3; kedua logo, basmalah, salam Arab, jam, dan tanggal Hijriah terlihat; tidak ada teks terpotong |
| Build Android | `flutter build apk --debug` | **Berhasil** — `build/app/outputs/flutter-apk/app-debug.apk` |

Catatan verifikasi:

- Screenshot final: `apps/tv/build/screenshots/slide1-1920x1080.png` (di dalam `build/` yang
  di-gitignore, jadi tidak ikut commit). Chrome headless kadang menangkap frame sebelum aset logo
  selesai di-decode (`--virtual-time-budget` tidak menunggu decode gambar); capture final diambil
  dengan anggaran waktu lebih panjang dan diverifikasi piksel logo benar-benar tergambar. Ini
  artefak capture, bukan perilaku aplikasi di perangkat.
- Build Windows **tidak** dijalankan: `flutter doctor` melaporkan Visual Studio 2019 tidak lengkap.
- Emulator Android TV tidak tersedia di mesin ini, sehingga tampilan belum diverifikasi pada
  perangkat TV nyata dan font Arab fallback Android (Noto Naskh) belum diperiksa di perangkat.
- `flutter test` memakai font uji Ahem (monospace, lebar 1 em per glyph). Angka layout pada test
  karena itu bukan ukuran produksi; `FittedBox`/`maxLines` menjaga layout tetap tidak overflow.

## 10. Cara Menjalankan

```bash
cd apps/tv

# Pratinjau TV 16:9 (desktop/web) — paksa mode TV
flutter run -d chrome --dart-define=ELFAN_PRESENTATION=tv

# Layout adaptif (desktop/tablet/mobile) — default di non-Android
flutter run -d chrome --dart-define=ELFAN_PRESENTATION=adaptive

# Android TV / perangkat Android (mode TV otomatis)
flutter build apk --debug
flutter install

# Pemeriksaan
flutter analyze
flutter test
```

Tanpa `--dart-define`: Android → `tvSlides`, platform lain → `adaptive`.

## 11. Asumsi dan Hal yang Belum Tervalidasi

Ditandai eksplisit agar tidak dianggap keputusan final:

1. **Deteksi TV (P-08)** belum dibuat. Mode TV di-resolve dari `--dart-define` atau asumsi
   “build Android = permukaan TV”. Deteksi leanback sesungguhnya menunggu P-08.
2. **Font (P-02)** belum dibundel; aplikasi memakai font sistem. Pasangan Lexend + Source Sans 3 +
   Noto Naskh Arabic masih kandidat, dan lisensi OFL belum diverifikasi untuk dibundel. Di web,
   Arab dirender oleh font fallback browser.
3. **Lokasi aset logo** belum disetujui formal. Implementasi memakai `apps/tv/assets/branding/`
   dengan nama file asli karena Flutter hanya dapat memuat aset di dalam paket aplikasi; file asli
   di `assets/branding/` root repo tetap utuh. Perlu persetujuan / keputusan duplikasi.
4. **Kalender Hijriah (P-10)**: konversi memakai Umm al-Qura yang dihitung di muka, sedangkan
   kalender resmi pesantren ditentukan hisab/rukyat. Kesesuaian untuk bulan berjalan **belum**
   dikonfirmasi; koreksi diterapkan lewat `hijriInstitutionOffsetDays` (kini `0`).
5. **Sinkronisasi waktu** belum ada; jam dan tanggal mengikuti waktu sistem perangkat.
6. **Lokasi TV** masih placeholder; model konfigurasi perangkat/pesantren belum ada.
7. **Tanggal Masehi di header** mengikuti D-11; tanggal hanya ditampilkan sekali (header) agar tidak
   duplikatif dengan tanggal Hijriah di kartu.
8. **Rotasi otomatis & durasi Slide 1 (P-07)** belum diimplementasikan. `Slide1Screen` sudah
   menerima `slideIndex`/`slideCount` dan callback navigasi untuk host rotasi di masa depan.
9. **AGENTS.md §1** masih menyatakan `apps/tv` kosong; dokumen aturan itu tidak diubah pada tugas
   ini dan perlu pembaruan terpisah oleh pemilik proyek.
10. **Font Arab di perangkat TV** belum diuji dengan font Naskh asli; tinggi baris salam diset 1.72
    untuk memberi ruang harakat.
11. **Jadwal salat dan kiblat tidak diimplementasikan.** Repository referensi Falah Mobile masih
    berisi stub untuk ketiganya (§12.9.4.2), sehingga tidak ada logika yang bisa diadopsi.

## 12. Referensi

- `docs/01-project/DESIGN_SPECIFICATION.md` §5–§7, §12.2–§12.9.4.2.
- `docs/adr/ADR-0003-adaptive-responsive-layout.md`.
- `docs/01-project/ROADMAP.md`, `docs/02-architecture/TECH_STACK.md`.
- Repository referensi: `https://github.com/Roqak/falah-mobile` (MIT).
