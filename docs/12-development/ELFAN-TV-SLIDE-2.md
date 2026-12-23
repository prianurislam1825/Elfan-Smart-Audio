# ELFAN TV Slide 2 — Dashboard Aktivitas Hari Ini (tahap visual)

Status: **DRAFT** · Terakhir diperbarui: 2026-12-07 · Tahap: **S1 revisi 5 (design system terpadu)**

Dokumen ini mencatat apa yang benar-benar dibangun pada tahap S1 dan apa yang **belum** ada.
Tahap ini hanya kerangka visual: tidak ada endpoint, database, API SI SEKOLAH, atau dependency baru.

> **Revisi 5 (2026-12-07).** Product Owner menetapkan **Slide 1 sebagai acuan identitas visual** dan
> komposisi Slide 2 terbaru sebagai acuan dashboard. Revisi ini mengganti palet emerald khusus Slide 2
> dengan **satu design token bersama** (Deep Navy + Electric Cyan + Emerald hanya untuk status aktif),
> menyelaraskan header/footer dengan Slide 1, meratakan permukaan panel, dan menaikkan teks mikro
> yang terlalu kecil. Komposisi enam panel, fungsi, dan data contoh **tidak berubah**.

## 1. Batas tahap

| Aspek | Kondisi |
| --- | --- |
| Data | Data contoh (`DashboardPreviewData`), ditandai di footer `PRATINJAU · DATA CONTOH` |
| Sumber data | Belum terhubung. Setiap panel menerima view model, bukan JSON |
| Rotasi enam slide | **Tidak** diaktifkan; tidak ada host rotasi |
| Entry point default | Tetap `lib/main.dart` → `Slide1Screen` |
| Entry point Slide 2 | `lib/main_slide2_preview.dart` (terpisah) |
| Dependency | Tidak ada penambahan; hanya `hijri ^3.0.1` yang sudah ada |
| Kanvas | 1920 × 1080, `BoxFit.contain`, safe area 1728 × 972 (5%), tanpa scroll |
| Slide 3–6 | Tidak dikerjakan |
| Backend/API | Tidak diubah dan tidak diintegrasikan |

## 2. Design system terpadu

Sumber warna tunggal: `lib/design/elfan_colors.dart`.

| Token | Nilai | Pemakaian di Slide 2 |
| --- | --- | --- |
| `background` | `#07172B` Deep Navy | Latar slide dan letterbox |
| `surface` | `#102B46` Navy Blue | Enam panel, chip netral |
| `surfaceMuted` | `#0B2137` | Strip “berikutnya”, skeleton, avatar well |
| `primary` | `#27C7D9` Electric Cyan | Ikon seksi, aksen, salat berikutnya, agenda berikutnya, ring kehadiran |
| `success` | `#38D6A5` Emerald | Hanya status nyata: audio diputar, aktivitas berlangsung, agenda berlangsung, layanan audio aktif |
| `text` | `#E8F2F7` | Judul, angka, isi utama |
| `textMuted` | `#8FA6BA` | Metadata, label seksi |
| `textFaint` | `#7E97AB` | Label tersier (masih ≥ 4,5:1 pada `surface`) |
| `border` | `#1D3A54` | Hairline panel dan pemisah |

Kontras pada `surface`: teks utama ≈ 12,4:1, sekunder ≈ 5,3:1, tersier ≈ 4,7:1, cyan ≈ 6,9:1,
emerald ≈ 7,9:1. Tidak ada hex mentah di widget Slide 2.

**Slide 1 dibekukan.** Widget Slide 1 memakai `WelcomeColors` (nilai persis yang disetujui
2026-12-03) di file token yang sama, sehingga render Slide 1 tidak berubah. `WelcomeColors` tidak
boleh dipakai untuk slide baru.

## 3. Komposisi (K-4)

```mermaid
flowchart TB
  H[header 120<br/>identitas ELFAN · tanggal Masehi + Hijriah · jam ringkas]
  H --> G1[24]
  G1 --> R1[baris 1 · 342]
  R1 --> A[Aktivitas Santri 706]
  R1 --> G2[24]
  R1 --> B[Jadwal Salat 414]
  R1 --> G3[24]
  R1 --> C[ELFAN Smart Audio 560]
  R1 --> G4[24]
  G4 --> R2[baris 2 · 342]
  R2 --> D[Informasi Santri 560]
  R2 --> G5[24]
  R2 --> E[Kata Mutiara 560]
  R2 --> G6[24]
  R2 --> F[Jadwal Akademik 560]
  R2 --> G7[24]
  G7 --> FT[footer 96<br/>lokasi · status pratinjau · indikator slide]
```

`706 + 24 + 414 + 24 + 560 = 1728`; `3 × 560 + 2 × 24 = 1728`; `2 × 342 + 24 = 708`.
Semua panel: radius 20, padding 24, hairline 1 unit, baris identitas 44, ikon 22 di tile 40.

## 4. Hierarki dan isi

- **Fokus utama:** jam 92 + “Kajian Kitab” di panel A. Label cyan kecil, judul 40, metadata 18.
- **Sekunder:** Jadwal Salat dan Smart Audio. Salat berikutnya memakai wash + border cyan dan
  satu baris sisa waktu. Audio memakai equalizer emerald yang hanya bergerak saat diputar.
- **Pendukung:** Informasi Santri (avatar, ring kehadiran cyan, bar kehadiran), Kata Mutiara
  (serif miring, 3 baris, aturan sumber), Jadwal Akademik (timeline 3 entri, status Selesai /
  Berlangsung / Berikutnya).
- **Status warna tidak tunggal:** setiap status juga memakai label teks dan/atau bentuk.
- **Ikon:** Material Icons, keluarga outline untuk aksi/meta; tidak ada emoji. Panah dekoratif yang
  tidak punya fungsi dihapus.
- **Header:** bar cyan + `ELFAN TV` + `SMART PESANTREN SYSTEM`, tanggal Masehi + Hijriah di tengah,
  jam ringkas 44 + `WIB` di kanan. Judul slide kecil di header dihapus agar tanggal tidak bersaing.
- **Footer:** posisi dan indikator sama dengan Slide 1 (`SlideIndicator` bersama), ditambah chip
  `PRATINJAU · DATA CONTOH` selama data contoh tampil.

## 5. Responsive dan scaling TV

- Satu kanvas 1920 × 1080, diskalakan **sekali** seragam oleh `SlideStage` (`BoxFit.contain`).
  Proporsi, radius, dan jarak tidak berubah antar-resolusi; tidak ada font autosize per slide.
- Safe area 96 horizontal / 54 vertikal = 5% dari tepi.
- Target terverifikasi: 1280 × 720, 1920 × 1080, 3840 × 2160 (semua 16:9). Letterbox memakai
  `background`; rasio tidak diubah menjadi 16:10.
- `MediaQuery.withNoTextScaling` mencegah text scaler sistem merusak kanvas TV.
- Pada perangkat 4K yang melaporkan 1920 × 1080 logical dengan device pixel ratio 2, kanvas tetap
  1:1 secara logical; pada render 4K penuh, stage memperbesar 2× tanpa reflow.
- Tidak ada scroll, clipping, atau elemen bertumpuk pada tiga resolusi yang diperiksa.

## 6. Motion

| Motion | Durasi | Catatan |
| --- | --- | --- |
| Entrance bertahap | 1000 ms, mulai 0–340 ms | Fade + rise 14 unit, sekali, tidak loop |
| Crossfade detik | 240 ms | Hanya field detik, lebar tetap |
| Ganti aktivitas/audio | 380 ms | Crossfade di tempat, geometri tetap |
| Penekanan salat/agenda | 300 ms | Warna dan border, tinggi baris tetap |
| Equalizer | 2400 ms loop / settle 440 ms | Hanya saat audio diputar; berhenti saat standby |
| Ring kehadiran | 760 ms | Isi sekali saat panel muncul |

`MediaQuery.disableAnimations` melewati entrance, mematikan equalizer, dan membuat transisi warna
instan. Tidak ada animasi dekoratif berulang selain equalizer yang punya fungsi status.

## 7. State data

- `loading`: skeleton statis tanpa shimmer, label `Memuat data…`.
- `empty`: frame, header, dan ukuran panel tetap; ikon + kalimat resmi + satu baris keterangan;
  chip status (mis. `SEDANG BERLANGSUNG`) tidak dirender.
- `error`: ikon + `Data gagal dimuat` + keterangan percobaan berikutnya.
- Satu panel kosong tidak menggeser panel lain.

## 8. File

| File | Perubahan |
| --- | --- |
| `lib/design/elfan_colors.dart` | **Diperbarui.** `ElfanColors` menjadi palet terpadu; `WelcomeColors` menyimpan nilai beku Slide 1 |
| `lib/design/elfan_theme.dart` | **Diperbarui.** Color scheme memakai token terpadu |
| `lib/core/layout/slide_stage.dart` | **Diperbarui.** `letterboxColor` opsional agar Slide 1 tetap identik |
| `lib/ui/components/slide_indicator.dart` | **Diperbarui.** Warna aktif/nonaktif dapat diinjeksi; default tetap nilai Slide 1 |
| `lib/ui/components/slide_backdrop.dart` | **Diperbarui.** Glow memakai token `WelcomeColors` |
| `lib/ui/slides/dashboard/dashboard_slide.dart` | Backdrop navy, satu glow cyan, komposisi K-4 |
| `lib/ui/slides/dashboard/widgets/dashboard_card.dart` | Panel rata, chip `accent/active/neutral/danger` |
| `lib/ui/slides/dashboard/widgets/slide2_chrome.dart` | Header/footer diselaraskan dengan Slide 1; indikator bersama |
| `lib/ui/slides/dashboard/widgets/*.dart` | Warna, ukuran mikro, ikon, dan status diselaraskan |
| `lib/ui/slides/dashboard/slide2_palette.dart` | **Dihapus.** Digantikan `ElfanColors` |
| `test/slide2_preview_test.dart` | Ditambah uji scaling 720p/1080p/4K |
| `lib/main_slide1_compare.dart` | Entry capture sementara untuk perbandingan Slide 1; sudah dihapus setelah verifikasi |

## 9. Verifikasi (2026-12-07)

| Pemeriksaan | Hasil |
| --- | --- |
| `flutter analyze` | No issues found |
| `flutter test` | 26 tes lulus |
| `flutter build web --release -t lib/main_slide2_preview.dart` | Berhasil (ready dan empty) |
| Screenshot 1280 × 720 | `preview/slide2-unified-1280x720.png` |
| Screenshot 1920 × 1080 | `preview/slide2-unified-1920x1080.png` |
| Screenshot 3840 × 2160 | `preview/slide2-unified-3840x2160.png` |
| Empty state 1920 × 1080 | `preview/slide2-unified-empty-1920x1080.png` |
| Overflow/clipping | Tidak ditemukan pada ketiga resolusi dan empty state |
| Perbandingan Slide 1 | 1280 dan 1920 **identik piksel**; 3840 berbeda maksimum 1/255 pada antialias glyph Arab |

Screenshot dirender dari build web Flutter di Chrome headless, viewport tepat 16:9 dan jeda 7 detik
agar entrance selesai. Android TV fisik, overscan nyata, dan keterbacaan 3–5 m **belum** diuji.

## 10. Penyimpangan dan hal terbuka

| Hal | Status |
| --- | --- |
| Slide 1 belum memakai `ElfanColors` (masih `WelcomeColors`) | Sengaja: brief melarang perubahan visual Slide 1. Perlu persetujuan pembaruan visual |
| Teks mikro 11–14 unit di beberapa label | Dinaikkan dari revisi sebelumnya, tetapi masih di bawah minimum 28 unit §5.2 untuk label tersier; dipertahankan agar dashboard tetap muat |
| Jam ringkas di header | Disetujui ulang lewat D-11 revisi 2026-12-07; sebelumnya §12.9.5 menghapusnya |
| Kalender Hijriah | Ditampilkan dari konversi Umm al-Qura; offset pesantren masih asumsi (P-10) |
| Data contoh | Seluruh angka fiktif; bukan data SI SEKOLAH, ELFAN Core, atau jadwal salat resmi |
| Keterbacaan 3–5 m | Belum divalidasi pada TV fisik |
| Slide 3–6 | Belum dikerjakan; token bersama siap dipakai |

## 11. Langkah berikutnya

1. Review Product Owner atas hasil unified design system dan screenshot tiga resolusi.
2. Bila disetujui, putuskan apakah Slide 1 ikut dimigrasikan ke `ElfanColors` (menghapus
   `WelcomeColors`) atau tetap dibekukan.
3. Uji pada Android TV fisik: overscan, jarak pandang, dan performa equalizer.
4. Lanjut ke integrasi API pada tahap terpisah, bukan pada task desain ini.
