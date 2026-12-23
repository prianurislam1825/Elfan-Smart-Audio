# Design Specification — ELFAN Smart Audio

Status: **PROPOSED** · Tanggal: 2026-12-02 · Lingkup: ELFAN TV (Android TV) dan ELFAN Admin (Flutter)

Dokumen ini adalah acuan desain dan arsitektur layout. **Belum ada kode Flutter yang dibuat.**
Semua angka pada dokumen ini adalah baseline yang diusulkan; angka yang belum disetujui pemilik
produk ditandai eksplisit sebagai *kandidat* pada §14.

## 0. Dasar dan Batas Dokumen

### 0.1 Yang sudah disetujui (arahan revisi 2026-12-02)

| ID | Keputusan | Status |
| --- | --- | --- |
| D-01 | Aplikasi memakai **Adaptive Responsive Design**, bukan layout fixed 16:9 | Disetujui |
| D-02 | Empat kategori perangkat: Android TV, desktop, tablet, mobile | Disetujui |
| D-03 | Layout menyesuaikan ukuran ruang layar dan karakteristik perangkat | Disetujui |
| D-04 | Komponen UI dipisahkan dari aturan layout perangkat | Disetujui |
| D-05 | Konten dan fungsi utama konsisten; komposisi tampilan boleh berbeda | Disetujui |
| D-06 | TV: navigasi remote dan keterbacaan jarak jauh diprioritaskan | Disetujui |
| D-07 | Enam slide TV memakai kerangka layout konsisten; tidak boleh ada perubahan ukuran/zoom antar-slide | Disetujui |
| D-08 | Tidak menggunakan emoji sebagai ikon; tidak memaksakan layout dashboard web ke TV | Disetujui (berlaku sejak AGENTS.md) |
| D-09 | Urutan, nama, dan fungsi enam slide TV tetap: Welcome / Salam, Dashboard Aktivitas Hari Ini, Informasi Kehadiran Santri, Jadwal Kegiatan Akademik, Prestasi Santri, Karya Santri | Disetujui (2026-12-02, spesifikasi konten) |
| D-10 | Konten, tujuan, sumber data, dan aturan penayangan Slide 1–6 disetujui Product Owner, termasuk antrean prestasi 8–12 detik, paginasi karya 6 per halaman/8 detik, dan persistent cursor | Disetujui (2026-12-02) |
| D-11 | Header TV memuat identitas ELFAN, tanggal, dan jam ringkas; jam besar tetap menjadi fokus di kartu A Slide 2 | Disetujui (revisi 2026-12-07) |
| D-12 | Palet identitas terpadu seluruh slide: Deep Navy `#07172B`, Navy Blue `#102B46`, Electric Cyan `#27C7D9`, Soft White `#E8F2F7`, Slate `#8FA6BA`, Emerald `#38D6A5` (status aktif saja) | Disetujui (2026-12-07) |
| D-13 | Slide 1 dibekukan secara visual; nilai warna lamanya dipertahankan sebagai token `WelcomeColors` sampai pembaruan visual Slide 1 disetujui | Disetujui (2026-12-07) |

### 0.2 Yang belum disetujui (kandidat)

Palet warna TV sudah diputuskan (D-12, §6.1) dan tidak lagi kandidat. Pasangan font Lexend + Source
Sans 3, ikon Phosphor, nilai breakpoint, dan angka tipografi/spacing lain di dokumen ini masih
**usulan**. Jangan menganggapnya identitas final dan jangan menggunakannya sebagai alasan menambah
dependency.

### 0.3 Di luar lingkup

Backend, database, API, Socket.IO, konfigurasi deployment, dan implementasi widget. Dokumen ini tidak
mengubah satu pun requirement fungsional selain T-01 (lihat §13).

### 0.4 Sumber

- `AGENTS.md` §5 (UI/UX), `docs/01-project/REQUIREMENTS.md`, `docs/01-project/PROJECT_OVERVIEW.md`,
  `docs/02-architecture/SYSTEM_ARCHITECTURE.md`.
- Skill `ui-ux-pro-max` (pencarian read-only, tanpa `--persist`):
  - `--domain color` → palet LMS (teal + amber) sebagai kandidat warna.
  - `--domain typography` → pasangan *Corporate Trust* (Lexend + Source Sans 3).
  - `--domain style` → pola *data-dense dashboard* untuk Admin desktop.
  - `--domain ux` → *Color Contrast* (High), *Touch Target Size* (High), *Reduced Motion* (High),
    *Keyboard Navigation* (High), *Text Reflow and Spacing* (Critical).
  - `--stack flutter` → gunakan `LayoutBuilder`; hindari ukuran tetap (`Container(width: 375)`).
- Batasan dataset: skill **tidak memiliki** pedoman Android TV/10-foot UI. Angka TV di §12 adalah
  prinsip platform umum dan ditandai sebagai rekomendasi, bukan hasil verifikasi dataset.

---

## 1. Design Principles

1. **Satu sistem, banyak komposisi.** Token dan komponen tunggal; shell perangkat yang berbeda.
2. **Adaptif, bukan diperkecil.** Mobile bukan desktop yang di-zoom-out; TV bukan tablet yang dibesarkan.
3. **Konteks mengalahkan ukuran layar.** TV ditentukan oleh mode perangkat dan jarak pandang, bukan lebar dp.
4. **Informasi dulu, dekorasi kemudian.** TV menampilkan inti yang terbaca sekilas; Admin menampilkan kedalaman data.
5. **Remote-first untuk TV.** Setiap aksi dapat dicapai dengan D-pad; fokus selalu terlihat.
6. **Tenang dan konsisten.** Sedikit animasi, transisi seragam, tanpa kejutan visual.
7. **Token-driven.** Tidak ada warna/ukuran hardcoded di layar; semua lewat token semantik.
8. **Aksesibel sejak desain.** Kontras, target sentuh, fokus, dan teks yang dapat diperbesar bukan tambahan akhir.
9. **Jujur pada status.** Layar kosong, offline, gagal, dan memuat harus punya keadaan yang dirancang.
10. **Tanpa emoji sebagai ikon.** Ikon vektor satu famili; tanpa aset raster untuk ikon.

---

## 2. Adaptive Responsive Architecture

### 2.1 Tiga sumbu keputusan

| Sumbu | Nilai | Penentu |
| --- | --- | --- |
| `WindowClass` | `compact`, `medium`, `expanded`, `large`, `extraLarge` | Lebar ruang yang tersedia (constraint), bukan lebar fisik perangkat |
| `InputMode` | `remote`, `touch`, `pointerKeyboard` | Platform + keberadaan layar sentuh + mode leanback |
| `PresentationMode` | `tvSlides`, `dashboard` | Mode aplikasi: ELFAN TV selalu `tvSlides`; Admin selalu `dashboard` |

Alur keputusan di shell:

```mermaid
flowchart TD
  A["Aplikasi start"] --> B{"Aplikasi mana?"}
  B -->|"ELFAN TV"| C["PresentationMode = tvSlides<br/>InputMode = remote<br/>SlideStage 1920x1080"]
  B -->|"ELFAN Admin"| D["PresentationMode = dashboard"]
  D --> E["LayoutBuilder: ukur constraint"]
  E --> F{"Lebar"}
  F -->|< 600| G["compact"]
  F -->|"600-839"| H["medium"]
  F -->|"840-1199"| I["expanded"]
  F -->|"1200-1599"| J["large"]
  F -->|">= 1600"| K["extraLarge"]
  G --> L["MobileShell"]
  H --> M["TabletShell (drawer)"]
  I --> M2["TabletShell (rail)"]
  J --> N["DesktopShell"]
  K --> N
```

### 2.2 Mengapa TV tidak ditentukan lebar

Android TV 1080p dapat melaporkan sekitar **960×540 dp** (density 2.0). Dengan breakpoint biasa,
perangkat itu akan salah diklasifikasikan sebagai `medium` (tablet). Karena itu:

- Mode TV ditentukan oleh **platform/perangkat**: Android + mode leanback/televisi + tidak ada layar sentuh.
- Mode TV memakai **kanvas slide tetap** (§12), sehingga dp perangkat tidak memengaruhi komposisi.
- Deteksi perangkat adalah keputusan implementasi Phase 7; mekanismenya (mis. platform channel ke
  `UiModeManager`/fitur leanback) belum dipilih dan tidak diimplementasikan sekarang.

### 2.3 Aturan satu sumber kebenaran

- Konstanta breakpoint hanya ada di satu modul (`core/adaptive`), tidak diduplikasi di layar.
- `WindowClass` dihitung **sekali** di shell, lalu dibagikan ke bawah melalui scope/InheritedWidget.
- Komponen presentasional **dilarang** membaca lebar layar atau `WindowClass`.
- `LayoutBuilder` dipakai untuk ukuran **ruang yang tersedia** (pane, slot, panel); `MediaQuery`
  hanya untuk hal global (`textScaler`, `padding`/safe area, `viewInsets`, orientasi).
- `MediaQuery.sizeOf` tidak dipakai sebagai pengganti constraint di dalam pane.

---

## 3. Layout per Kategori Perangkat

### 3.1 Android TV — `tvSlides`

| Aspek | Ketentuan |
| --- | --- |
| Orientasi | Landscape; aplikasi tidak mendukung portrait |
| Navigasi | D-pad/remote; tanpa sidebar, tanpa tab bar, tanpa scroll bebas |
| Struktur | Slide full-screen + indikator posisi slide + footer status |
| Jarak baca | 3–5 m; ukuran teks mengikuti kanvas §12, bukan dp |
| Kepadatan | Lapang; maksimum satu gagasan utama per slide |
| Konten | Hanya informasi sekilas dan status; tidak ada form, tabel kompleks, atau menu bertingkat |
| Fokus | Urutan fokus eksplisit; ring fokus 4 unit kanvas; skala fokus 1.03–1.05 tanpa menggeser layout |
| Aksi | Minimal: slide berikutnya/sebelumnya, jeda rotasi, info status audio (jika diperlukan) |

Larangan: sidebar, hover-only affordance, tooltip sebagai satu-satunya pembawa informasi, toast
sebagai status penting, gestur swipe sebagai satu-satunya cara navigasi.

### 3.2 Desktop — ELFAN Admin (`large`/`extraLarge`)

| Aspek | Ketentuan |
| --- | --- |
| Struktur | Sidebar persisten (264; collapse 72) + top bar 64 + area konten |
| Grid | 12 kolom, gutter 24; margin 32–48 mengikuti kelas |
| Kepadatan | Compact: tinggi baris tabel 36–40, padding kartu 12–16 |
| Pola utama | Dashboard monitoring: KPI row → tren → tabel perangkat → aktivitas |
| Pola pendukung | Master–detail untuk perangkat/audio; filter di panel kiri/atas; bulk action di toolbar tabel |
| Lebar baca | Form/dokumen dibatasi (disarankan 720–960 untuk teks panjang) |
| Input | Mouse + keyboard; hover state, shortcut, fokus keyboard terlihat |
| Konten | Seluruh fungsi admin: perangkat, audio, jadwal, pengumuman, pengguna, test suara |

### 3.3 Tablet (`medium`/`expanded`)

| Aspek | Ketentuan |
| --- | --- |
| Navigasi | `medium`: drawer + app bar; `expanded`: navigation rail |
| Grid | 8 kolom; kartu memakai `maxCrossAxisExtent` (disarankan 320) bukan jumlah kolom tetap |
| Orientasi | Portrait dan landscape; landscape pendek → rail + konten scroll, bukan grid padat |
| Input | Touch; target ≥ 48dp; tanpa ketergantungan hover |
| Pola | Daftar–detail dua panel bila lebar cukup; aksi utama di sheet/FAB kontekstual |
| Konten | Subset monitoring + aksi cepat (test suara, ubah jadwal); tabel penuh tetap di desktop |

### 3.4 Mobile (`compact`)

| Aspek | Ketentuan |
| --- | --- |
| Struktur | Satu kolom; `NavigationBar` maksimum 5 tujuan |
| Grid | 4 kolom, margin 16 |
| Kepadatan | Nyaman; satu tugas utama per layar |
| Input | Touch; target ≥ 48dp, jarak antar target ≥ 8dp |
| Pola | Kartu bertumpuk, detail sebagai halaman/sheet, filter sebagai sheet |
| Konten | Ringkasan status, peringatan, aksi cepat; tabel kompleks diganti daftar ringkas |

### 3.5 Matriks konsistensi konten

| Fungsi | TV | Desktop | Tablet | Mobile |
| --- | --- | --- | --- | --- |
| Status perangkat | Indikator footer | Tabel + filter | Daftar | Daftar ringkas |
| Jadwal | Ringkasan slide | Tabel + editor | Daftar + editor | Daftar + editor |
| Audio/playlist | Status putar | Manajemen penuh | Manajemen terbatas | Aksi cepat |
| Test suara | Konfirmasi visual | Tombol + riwayat | Tombol | Tombol |
| Pengumuman | Teks slide | Editor penuh | Editor ringkas | Editor ringkas |
| Pengguna/RBAC | — | Penuh | Lihat + aksi terbatas | Lihat |

---

## 4. Breakpoint Strategy

### 4.1 Tabel breakpoint (kandidat, menunggu persetujuan)

| `WindowClass` | Lebar (dp) | Shell | Navigasi | Kolom grid | Margin | Target sentuh |
| --- | --- | --- | --- | --- | --- | --- |
| `compact` | < 600 | MobileShell | Bottom navigation | 4 | 16 | ≥ 48dp |
| `medium` | 600–839 | TabletShell | Drawer | 8 | 24 | ≥ 48dp |
| `expanded` | 840–1199 | TabletShell | Rail | 8–12 | 32 | ≥ 48dp |
| `large` | 1200–1599 | DesktopShell | Sidebar 264 | 12 | 32 | 36–40 baris |
| `extraLarge` | ≥ 1600 | DesktopShell | Sidebar + panel kanan | 12 + max-width | 48 | 36–40 baris |
| `tv` | Tidak berbasis lebar | TvShell | D-pad/fokus | Kanvas 12×6 | Aman 96/54 | Ring fokus 4 |

### 4.2 Aturan penerapan

1. Batas kelas bersifat **inklusif di kiri**: 599 → `compact`, 600 → `medium`, 839 → `medium`, 840 → `expanded`.
2. Perubahan kelas tidak boleh mengubah **fungsi**; hanya komposisi, jumlah kolom, dan kedalaman.
3. Transisi ukuran (resize desktop, rotasi tablet) tidak boleh kehilangan state; pilihan tab/filter dipertahankan.
4. Orientasi dan tinggi ikut dipertimbangkan: lebar ≥ 840 tetapi tinggi < 600 (landscape ponsel) tetap
   `compact` dengan layout satu kolom dan navigasi ringkas.
5. Breakpoint diuji pada nilai batas: 359, 360, 599, 600, 839, 840, 1199, 1200, 1599, 1600.
6. Angka di atas adalah usulan; perubahan angka tidak boleh mengubah kontrak komponen.

---

## 5. Typography System

### 5.1 Famili font (kandidat)

| Peran | Font | Alasan | Status |
| --- | --- | --- | --- |
| Heading/display | **Lexend** | Dirancang untuk keterbacaan; dataset menandainya cocok untuk aksesibilitas | Kandidat |
| Body/UI | **Source Sans 3** | Sans humanis, netral, bobot lengkap | Kandidat |
| Teks Arab | **Noto Naskh Arabic** | Naskh nyaman untuk kutipan/jadwal berbahasa Arab | Kandidat |
| Angka | tabular figures dari font body | Angka jadwal tidak bergeser saat berubah | Kandidat |

Font harus dibundel di aplikasi (bukan diambil dari jaringan saat runtime) agar TV tetap konsisten
saat offline. Lisensi (OFL) wajib diverifikasi saat implementasi. Jika pemilik produk menolak kandidat,
ganti famili tanpa mengubah skala dan token peran.

### 5.2 Skala per kelas (kandidat)

| Peran | Mobile | Tablet | Desktop | TV (unit kanvas) |
| --- | --- | --- | --- | --- |
| `caption` | 12 | 13 | 12 | 28 |
| `body` | 14 | 15 | 14 | 36 |
| `bodyLarge` | 16 | 17 | 16 | 40 |
| `heading3` | 20 | 22 | 20 | 48 |
| `heading2` | 24 | 26 | 28 | 64 |
| `heading1` | 28 | 30 | 36 | 80 |
| `display` | — | — | — | 104 |

Line-height: display 1.1 · heading 1.15–1.25 · body 1.4 · caption 1.35. Teks panjang dibatasi
60–75 karakter per baris di desktop/tablet.

### 5.3 Aturan tipografi

- Ukuran ditentukan oleh **peran**, bukan oleh layar tempat teks berada.
- TV: ukuran terkunci pada unit kanvas; tidak ada autosize per slide (§12.6).
- Mobile/tablet/desktop: hormati `textScaler` sistem hingga 2.0; layout harus reflow, bukan clip.
- Tidak ada teks di dalam kotak dengan tinggi tetap yang memotong konten (temuan dataset: *Text Reflow*, Critical).
- Maksimum dua bobot per layar (mis. 400 body, 600 heading) agar hierarki jelas.
- Angka besar memakai pemisah ribuan; durasi/jadwal memakai format konsisten `HH:mm`.

---

## 6. Color System

### 6.1 Palet identitas terpadu (disetujui 2026-12-07)

Seluruh slide TV memakai satu sumber warna: `lib/design/elfan_colors.dart` → `ElfanColors`.
Palet ini menggantikan kandidat teal/amber untuk TV.

| Token | Nilai | Peran |
| --- | --- | --- |
| `background` | `#07172B` Deep Navy | Latar utama seluruh slide |
| `surface` | `#102B46` Navy Blue | Panel dan kartu |
| `primary` | `#27C7D9` Electric Cyan | Aksen identitas ELFAN, ikon, penekanan netral |
| `text` | `#E8F2F7` Soft White | Teks utama |
| `textMuted` | `#8FA6BA` Slate | Teks sekunder |
| `success` | `#38D6A5` Emerald | **Hanya** status aktif: audio diputar, aktivitas/agenda berlangsung, keberhasilan |
| `border` | `#1D3A54` | Garis pemisah tipis |
| `textFaint` | `#7E97AB` | Label tersier, tetap ≥ 4,5:1 pada `surface` |
| `surfaceMuted` | `#0B2137` | Strip “berikutnya”, skeleton, avatar well |
| `danger` | `#FCA5A5` | Galat data |

Kontras pada `surface`: `text` ≈ 12,4:1, `textMuted` ≈ 5,3:1, `textFaint` ≈ 4,7:1,
`primary` ≈ 6,9:1, `success` ≈ 7,9:1.

**Pengecualian Slide 1.** Slide 1 sudah disetujui dan tidak boleh berubah secara visual. Widget
Slide 1 memakai token beku `WelcomeColors` di file yang sama (nilai `#0B1220`, `#111C2E`,
`#2DD4BF`, `#E6F4F1`, `#94A3B8`, amber `#F59E0B`). Token itu tidak boleh dipakai untuk slide baru,
dan dihapus setelah pembaruan visual Slide 1 disetujui.

### 6.2 Aturan warna

- TV **dark-first** (glare ruang aula, panel besar); Admin **light-first**, dark mode opsional dan
  belum disetujui sebagai kebutuhan.
- Warna status tidak boleh menjadi satu-satunya pembeda; selalu disertai ikon dan/atau label.
- Electric Cyan adalah satu-satunya aksen identitas. Emerald tidak boleh menjadi warna tema,
  latar panel, atau dekorasi: hanya status aktif/keberhasilan yang benar-benar terjadi.
- Tidak ada gradient panel; permukaan kartu rata (flat) dengan hairline. Gradient hanya untuk latar
  slide yang sangat halus dan tidak lebih dari satu lapisan glow dekoratif.
- Kontras minimum: teks normal 4.5:1, teks besar/non-teks 3:1; TV ditargetkan 7:1.
- Tidak ada hex hardcoded di layar; semua lewat token semantik dan `ThemeExtension`.
- Warna harus tetap terbaca pada mode terang dan gelap secara independen (bukan hasil inferensi).

---

## 7. Spacing, Radius, Elevation, Motion

### 7.1 Spacing (kandidat)

Skala 4/8: `space0=0`, `space1=4`, `space2=8`, `space3=12`, `space4=16`, `space5=24`, `space6=32`,
`space7=48`, `space8=64`, `space9=96`, `space10=128`.

| Konteks | Nilai |
| --- | --- |
| Padding kartu (mobile/tablet) | 16–20 |
| Padding kartu (desktop) | 12–16 |
| Gap antar kartu | 12–16 (desktop), 16–24 (mobile/TV) |
| Section spacing | 24 / 32 / 48 |
| TV | Kelipatan 24 pada kanvas 1920×1080 |

### 7.2 Radius

`radiusSm=8` (tombol, input), `radiusMd=12` (kartu), `radiusLg=16` (panel), `radiusFull=999` (chip/avatar).
TV dapat memakai radius lebih besar (12–24) agar bentuk terbaca dari jauh.

### 7.3 Elevation

| Level | Desktop | TV |
| --- | --- | --- |
| 0 | Flat + border | Flat + border |
| 1 | Shadow halus (1–2) | Tidak dipakai |
| 2 | Panel/menu (4) | Tidak dipakai |
| 3 | Dialog/sheet (8) | Tidak dipakai |

TV memakai pemisahan lewat `surface`, `border`, dan kontras — bukan shadow, karena shadow tidak
terbaca pada jarak 3–5 m.

### 7.4 Motion (kandidat)

| Token | Durasi | Pemakaian |
| --- | --- | --- |
| `motionFast` | 120 ms | Umpan balik tekan |
| `motionBase` | 200 ms | Fokus, hover, perubahan status |
| `motionSlow` | 300 ms | Panel, sheet, drawer |
| `motionSlide` | 400 ms | Transisi antar-slide TV |

Easing: standar `easeOutCubic`-setara untuk masuk, `easeIn` untuk keluar; keluar lebih cepat dari masuk.
Aturan: maksimum 1–2 elemen dianimasikan per tampilan (temuan dataset: *Excessive Motion*, High);
tidak ada animasi yang mengubah ukuran teks; hormati mode kurangi gerak (durasi 0–150 ms, tanpa
translasi/scale).

---

## 8. Navigation dan Interaction Patterns

### 8.1 Model navigasi

| Perangkat | Model | Aturan |
| --- | --- | --- |
| TV | Fokus D-pad + slide | Tanpa sidebar; urutan fokus tetap; `back` = keluar dari overlay, bukan keluar aplikasi |
| Desktop | Sidebar + top bar | Item aktif terlihat; shortcut keyboard; breadcrumb untuk detail dalam |
| Tablet | Drawer (medium) / rail (expanded) | Pilihan navigasi dipertahankan saat rotasi |
| Mobile | Bottom navigation ≤ 5 | Label selalu tampil; tab aktif jelas; hindari hierarki > 2 level |

### 8.2 Keadaan interaksi

Setiap kontrol wajib punya: `default`, `focused`, `pressed`, `disabled`, `loading` (bila memicu proses),
dan `error` (bila gagal). Fokus tidak boleh hilang setelah aksi; fokus kembali ke pemicu saat dialog ditutup.

### 8.3 Umpan balik

- Tekan: perubahan opacity/elevation/warna dalam 80–150 ms, **tanpa** menggeser layout.
- Fokus TV: ring 4 unit kanvas + skala 1.03–1.05; tidak memicu scroll yang menggeser konteks.
- Aksi > 400 ms: indikator progres; aksi > 10 s: dapat dibatalkan atau diberi status.
- Status penting (audio gagal, perangkat offline) tampil persisten, bukan toast.

### 8.4 Keadaan layar

`loading` (skeleton, bukan spinner penuh layar untuk daftar), `empty` (penjelasan + aksi),
`error` (pesan + coba lagi + kode/request id bila ada), `offline` (data cache + waktu sinkron terakhir).
TV wajib memiliki keadaan offline yang jelas karena requirement N-06.

---

## 9. Accessibility

| Area | Ketentuan | Sumber |
| --- | --- | --- |
| Kontras teks | ≥ 4.5:1 normal, ≥ 3:1 teks besar | Dataset *Color Contrast* (High) |
| Kontras non-teks | ≥ 3:1 untuk ikon bermakna dan batas kontrol | Prinsip WCAG |
| Target sentuh | ≥ 48dp Android; jarak antar target ≥ 8dp | Dataset *Touch Target Size* (High) |
| Fokus | Selalu terlihat; urutan sesuai urutan visual; tidak terhalang sticky bar | Dataset *Keyboard Navigation* (High) |
| Teks | Reflow saat diperbesar hingga 2.0; tanpa clipping | Dataset *Text Reflow* (Critical) |
| Gerak | Hormati kurangi gerak; tanpa autoplay yang tidak bisa dijeda | Dataset *Reduced Motion* (High) |
| Semantik | Label untuk kontrol ikon; status `selected/disabled/expanded` diumumkan | Dataset *Icons/ARIA* |
| TV | Dapat dioperasikan penuh dengan remote; TalkBack tetap berfungsi | Prinsip platform |
| Arab | Arah teks dan pemotongan baris diuji terpisah; jangan memaksa LTR pada kutipan Arab | Prinsip i18n |
| Auto-advance slide | Rotasi otomatis dapat dijeda dari remote dan berhenti saat berinteraksi | Prinsip WCAG 2.2.2 |

TV memakai skala teks tetap (bukan mengikuti `textScaler` sistem) karena kanvas slide harus identik
antar-perangkat; kompensasinya adalah ukuran dasar yang sudah besar dan pengujian jarak pandang.

---

## 10. Flutter Component Architecture (rencana, belum dibuat)

### 10.1 Struktur direktori yang diusulkan

```
apps/
  tv/     (belum ada)
  admin/  (belum ada)

lib/
  design/          token warna, tipografi, spacing, radius, motion, ThemeExtension
  core/adaptive/   breakpoints, WindowClass, InputMode, AdaptiveScope, SlideScale
  ui/components/   tombol, kartu, badge status, baris jadwal, indikator koneksi
  ui/slides/       SlideStage, SlideRegion, SlideTransition (khusus TV)
  layouts/         TvShell, DesktopShell, TabletShell, MobileShell
  features/        layar per domain: devices, audio, schedules, announcements, users
```

### 10.2 Kontrak lapisan

| Lapisan | Boleh tahu | Dilarang |
| --- | --- | --- |
| Token | Tidak tahu apa pun | Bergantung pada widget/layar |
| Komponen | Data, callback, `variant`, `size` | Membaca lebar layar, `WindowClass`, atau rute |
| Shell | `WindowClass`, `InputMode`, navigasi | Berisi logika domain/bisnis |
| Feature/screen | Data domain + shell + komponen | Menentukan breakpoint sendiri |

### 10.3 Aturan komposisi

- Varian ukuran komponen dipetakan **oleh shell** (mis. `ButtonSize.md` di desktop → `lg` di TV),
  bukan oleh komponen yang membaca lebar.
- Satu komponen boleh memiliki varian komposisi (mis. kartu horizontal/vertikal), tetapi isi dan
  semantiknya sama.
- Tidak ada `if (width < 600)` di dalam komponen; hanya `WindowClass` di shell.
- Gunakan `LayoutBuilder` untuk pane/slot dan `SizedBox` untuk jarak (bukan `Container` hanya untuk gap).
- Semua warna/ukuran berasal dari token; tidak ada angka ajaib di widget.

### 10.4 Konsekuensi pengujian

Karena komponen tidak sadar perangkat, kebenaran layout dapat diuji dengan memberi constraint berbeda
pada komponen yang sama — ini yang membuat golden test per ukuran menjadi murah (§11).

---

## 11. Testing Strategy untuk Berbagai Ukuran Layar

| Level | Yang diuji | Contoh kasus |
| --- | --- | --- |
| Unit | Resolusi `WindowClass` dari lebar; matematika `SlideScale` | 599→compact, 600→medium, 840→expanded, 1200→large, 1600→extraLarge |
| Widget | Komponen pada 5 kelas; tidak ada overflow; state lengkap | Tombol/kartu/badge pada compact…extraLarge |
| Golden | Matriks ukuran tetap | 360×800, 600×960, 800×1280, 1024×768, 1280×800, 1600×900 |
| Golden TV | Stage pada 720p, 1080p, 4K | Rasio ukuran teks terhadap stage identik di ketiga resolusi |
| Integrasi layar | Shell menampilkan navigasi yang benar | Drawer vs rail vs sidebar vs bottom nav |
| Aksesibilitas | Semantik + target + teks diperbesar | `textScaler` 1.0 dan 2.0 tanpa clipping |
| Manual | TV nyata + remote + overscan | Keterbacaan 3–5 m; tidak ada UI terpotong tepi |
| Regresi visual | Perubahan token tidak menggeser layout | Diff golden disetujui sadar |

Kriteria lulus untuk Phase 7/8: tidak ada overflow error pada seluruh matriks; tidak ada teks terpotong
pada `textScaler` 2.0; keenam slide TV memiliki ukuran teks dan posisi region identik setelah normalisasi
skala; semua kontrol TV dapat difokuskan dan diaktifkan hanya dengan remote.

Catatan: pengujian ini belum dijalankan karena `apps/tv` dan `apps/admin` belum ada.

---

## 12. Enam Slide Android TV

### 12.1 Prinsip

Keenam slide adalah **satu panggung dengan enam isi**, bukan enam halaman dengan ukuran berbeda.
Yang boleh berbeda hanya isi slot; yang wajib sama: kanvas, margin aman, grid, tinggi header/footer,
skala tipografi, dan durasi transisi.

### 12.2 SlideStage dan scaling

- Kanvas desain: **1920×1080 unit** (bukan rasio aplikasi; hanya alat konsistensi slide TV).
- Skala dihitung sekali di level stage: `scale = min(lebarTersedia / 1920, tinggiTersedia / 1080)`.
- Konten stage ditransformasikan sebagai satu kesatuan (`FittedBox`/`Transform.scale`, `BoxFit.contain`).
- Sisa ruang (letterbox) diisi `background`; tidak ada peregangan (`BoxFit.fill`).
- Tidak ada scaling kedua di dalam slide. 720p dan 4K hanya berbeda satu faktor skala.
- Rasio layar non-16:9 (mis. 16:10, 21:9) menghasilkan letterbox/pillarbox, bukan komposisi berbeda.

### 12.3 Safe area

- Overscan aman: **96 unit** horizontal dan **54 unit** vertikal (5%).
- Area aman efektif: **1728×972 unit**.
- Tidak ada teks, ikon, atau indikator penting di luar area aman.
- Indikator slide dan status audio berada di dalam footer area aman.

### 12.4 Grid dan komposisi

Grid dihitung dari area aman, sehingga seluruh angka konsisten:

- 12 kolom × 6 baris.
- Kolom: `(1728 − 11×24) / 12 = 122`; total `12×122 + 11×24 = 1728`.
- Baris: `(708 − 5×24) / 6 = 98`; total `6×98 + 5×24 = 708`.
- Gutter: 24 horizontal dan vertikal.

Pembagian vertikal area aman (972):

| Region | Tinggi | Catatan |
| --- | --- | --- |
| Header | 120 | Judul slide, posisi dan baseline tetap |
| Spacer | 24 | Tetap |
| Content | 708 | Grid 6 baris |
| Spacer | 24 | Tetap |
| Footer | 96 | Status audio/perangkat, indikator slide |

Keenam slide wajib memakai region ini. Variasi hanya di dalam `content` (mis. 2 kolom teks + 1 kolom
media), dengan slot yang tetap berada pada garis grid.

### 12.5 Tipografi TV

Ukuran dalam unit kanvas (lihat §5.2): `display 104`, `heading1 80`, `heading2 64`, `heading3 48`,
`bodyLarge 40`, `body 36`, `caption 28`. Minimum absolut: **28 unit**.

- Judul: maksimum 1 baris, ≤ 40 karakter.
- Subjudul: maksimum 1 baris, ≤ 80 karakter.
- Daftar: maksimum 5 baris **per kolom**; setiap baris ≤ 60 karakter; tinggi baris 98 unit (satu sel grid).
- Baris ringkas di dalam kartu dashboard (jadwal salat, layanan audio, agenda) boleh 44–48 unit dengan
  teks minimum 28 unit; ini bukan pengganti baris daftar penuh dan tidak boleh dipakai di luar kartu.
- Angka memakai tabular figures agar tidak bergeser.
- Tidak ada autosize, tidak ada `FittedBox` per teks, tidak ada pengurangan ukuran untuk "memaksa muat".

### 12.6 Aturan anti-zoom / anti-perubahan ukuran

1. Satu stage, satu skala; skala tidak boleh dihitung ulang per slide.
2. Ukuran font ditetapkan per peran, bukan per slide atau per panjang teks.
3. `textScaler` sistem dinormalkan untuk mode TV; perubahan ukuran font sistem tidak boleh mengubah stage.
4. Tidak ada `AnimatedScale`, `Transform.scale` per elemen, atau parallax antar-slide.
5. Transisi hanya opacity (crossfade); tidak ada slide/geser yang mengubah posisi elemen.
6. Media mengisi slot dengan aspek tetap; tidak ada perubahan crop antar-slide.
7. Tinggi header/footer dan posisi indikator sama di semua slide.
8. Konten berlebih dipotong dengan ellipsis terdefinisi dan dicatat sebagai pelanggaran konten saat
   mode debug — bukan diperkecil.
9. Tidak ada scroll di dalam slide.
10. Perubahan token tipografi hanya boleh lewat versi design system, bukan penyesuaian lokal per slide.

### 12.7 Transisi antar-slide

- Crossfade 400 ms antar-slide dan antar-isi di dalam slide; tidak ada gerak posisi.
- Jeda tampil Slide 1–4 belum diputuskan (P-07; usulan 15–20 detik).
- Slide 5: **8–12 detik per prestasi**; Slide 6: **8 detik per halaman** (disetujui, D-10).
- Setelah Slide 6 selesai, rotasi kembali ke **Slide 2**, bukan ke Slide 1 (disetujui, D-10).
- Rotasi dapat dijeda dari remote dan berhenti saat pengguna berinteraksi; lanjut setelah idle.
  Jeda tidak boleh mereset cursor Slide 5 atau Slide 6.
- Mode kurangi gerak: transisi 0–150 ms tanpa perubahan posisi.
- Animasi dibatasi pada opacity dan tidak boleh memicu layout ulang setiap frame.

### 12.8 Yang boleh berbeda antar-slide

Isi dan komposisi di dalam `content` (mis. dashboard enam kartu, daftar dua kolom, sorotan prestasi,
grid karya enam kartu), ikon pendukung, dan jumlah elemen selama tetap pada slot grid dan anggaran
teks. **Yang tidak boleh berbeda:** kanvas, margin aman, tinggi header/footer, ukuran font per peran,
posisi indikator, ukuran kartu pada pola yang sama, dan durasi transisi dasar.

### 12.9 Spesifikasi konten enam slide

Konten, tujuan informasi, sumber data, dan aturan penayangan keenam slide **disetujui Product Owner
pada 2026-12-02** (D-10). Urutan dan nama tetap (D-09) dan tidak boleh diganti, ditukar, atau
ditambah. Slide 5 adalah **Prestasi Santri** dan slide 6 adalah **Karya Santri**; keduanya bukan
jadwal salat maupun informasi audio.

Layout, komposisi kartu, hierarki visual, tipografi, warna, ukuran komponen, transisi, perilaku
responsif, keadaan loading/empty/error/offline, dan navigasi remote adalah tanggung jawab UI/UX dan
dijelaskan di sini sebagai rancangan. Product Owner tidak diminta menentukan posisi atau ukuran tiap
kartu. Bagian ini **tidak menetapkan** endpoint API, struktur database, nama repository, atau data
sekolah mana pun. Hal yang belum diketahui ditandai **TBD** dan dilacak di P-09/P-10 (§14.2).

Slide 2 mengacu pada **referensi dashboard Home Assistant yang diberikan Product Owner** sebagai
acuan pola enam area informasi. Acuan ini bukan instruksi menyalin tema, warna, komponen, atau layout
Home Assistant; komposisi akhirnya mengikuti kanvas dan design system ELFAN.

#### 12.9.1 Inventaris slide

| # | Nama slide | Isi yang disetujui | Pola |
| --- | --- | --- | --- |
| 1 | Salam | Basmalah, salam Arab lengkap, tanggal Masehi dan Hijriah, jam, identitas visual (logo + ELFAN SMART AUDIO), nama gedung/lokasi TV. Tanpa judul slide, salam Latin, dan pesan sambutan (revisi 2026-12-03) | K-1 |
| 2 | Dashboard Aktivitas Hari Ini | Enam area: waktu & aktivitas santri, jadwal salat, layanan audio, student spotlight, kata mutiara, agenda akademik | K-4 |
| 3 | Informasi Kehadiran Santri | Rekap kumulatif bulan berjalan + daftar santri perlu diperhatikan + santri teladan | K-3 |
| 4 | Jadwal Kegiatan Akademik | Seluruh kegiatan akademik satu hari, bukan hanya pelajaran formal | K-2 |
| 5 | Prestasi Santri | Seluruh prestasi terverifikasi dalam satu antrean bergantian, tanpa batas tiga | K-5 |
| 6 | Karya Santri | Paginasi enam karya per halaman, tanpa batas total, cursor persisten | K-6 |

#### 12.9.2 Kerangka global header dan footer

Kerangka ini berlaku untuk keenam slide dan tidak boleh berbeda posisi atau tingginya (D-07, D-11).

| Region | Isi | Catatan |
| --- | --- | --- |
| Header 120 | Kiri: judul slide (`heading2`, maksimum 1 baris, ≤ 40 karakter). Kanan: tanggal + nama hari (`body 36`) dan wordmark ELFAN | **Tidak ada jam digital di header** (D-11). Jam hanya ada di kartu A Slide 2. Identitas ELFAN dipertahankan. |
| Footer 96 | Kiri: nama gedung/lokasi TV + status koneksi/sinkronisasi. Kanan: indikator posisi slide | Slide 6 menambahkan indikator halaman (mis. `2/3`) di samping indikator slide. |

- Tanggal ditampilkan di header pada semua slide; format locale dan kalender Hijriah masih TBD (P-10).
- Header/footer hanya boleh berbeda **teks**, bukan tinggi, posisi, atau gaya dasar.
- Nama gedung/lokasi TV berasal dari konfigurasi perangkat/pesantren (TBD) dan tampil di footer kiri.
- Aset logo/wordmark ELFAN belum tersedia; sampai ada, gunakan wordmark teks sesuai token tipografi.

#### 12.9.3 Pola komposisi konten

Semua pola berada di dalam region `content` (1728×708), memakai grid §12.4 (kolom 122, baris 98,
gutter 24), dan tidak mengubah header, footer, margin, atau skala. Kartu memakai padding dalam 24.

| Pola | Geometri (unit kanvas) | Dipakai oleh |
| --- | --- | --- |
| K-1 Sorotan + identitas | 998 (7 kolom) + 24 + 706 (5 kolom) = 1728; tinggi penuh 708 | Slide 1 |
| K-2 Daftar dua kolom | 852 + 24 + 852 = 1728; 5 baris × 98 + 4×24 = 586 per kolom, ditambah baris header 48 + 24 | Slide 4 |
| K-3 Statistik + dua panel daftar | 560 + 24 + 560 + 24 + 560 = 1728; tinggi penuh 708 | Slide 3 |
| K-4 Dashboard enam kartu | Baris 1: 706 (5 kolom) + 414 (3 kolom) + 560 (4 kolom) + 2×24. Baris 2: 3×560 + 2×24. Tinggi kartu 342; 2×342 + 24 = 708 | Slide 2 |
| K-5 Sorotan prestasi tunggal | 998 media + 24 + 706 teks = 1728; tinggi penuh 708 | Slide 5 |
| K-6 Grid karya enam kartu | 3×560 + 2×24 = 1728; 2×342 + 24 = 708 | Slide 6 |

Verifikasi geometri: `342 = 3×98 + 2×24`; `414 = 3×122 + 2×24`; `560 = 4×122 + 3×24`;
`706 = 5×122 + 4×24`; `852 = 6×122 + 5×24` (setengah area aman dikurangi satu gutter);
`998 = 7×122 + 6×24`.

Catatan: kartu 560×342 dan 560×200 adalah slot di dalam kanvas, bukan rasio aplikasi. Stage tetap
1920×1080 dan diskalakan satu kali (§12.2); tidak ada perubahan ukuran kartu antar-slide.

#### 12.9.4 Slide 1 — Salam

**Elemen wajib (revisi Product Owner 2026-12-03, menggantikan daftar 2026-12-02):**

| # | Elemen | Status | Keterangan |
| --- | --- | --- | --- |
| 1 | Logo Alwustho Technologies | Tersedia (logo resmi) | Logo resmi Alwustho Technologies, salah satu brand pendiri. File resmi: `Logo/logo alwustho.png` dari arsip ZIP Product Owner (`D:/Alwustho/Logo.zip`, terakhir dimodifikasi 2026-11-26 15:25). Logo adalah PNG RGBA dengan transparan, 1264 × 1264 piksel, non-interlaced. Tidak boleh digambar ulang atau dimodifikasi oleh AI; bentuk, warna, dan konten asli dipertahankan. Jika logo akan dimasukkan ke project, ekstrak/duplikasi file dengan nama dan format yang sama sesuai persetujuan tempat penyimpanan (lihat §12.9.4.1). Bila file tidak tersedia di project, gunakan wordmark teks sesuai token tipografi sebagai fallback, bukan placeholder gambar. |
| 2 | Logo Elfan AI Academy | Tersedia (logo resmi) | Logo resmi Elfan AI Academy. File resmi: `Logo/Elfan AI Academy Logo Transparent 2.png` dari arsip ZIP Product Owner (`D:/Alwustho/Logo.zip`, terakhir dimodifikasi 2026-11-26 15:25). Logo adalah PNG RGBA dengan transparan, 852 × 1064 piksel, non-interlaced. Tidak boleh digambar ulang atau dimodifikasi oleh AI; bentuk, warna, dan konten asli dipertahankan. Aturan yang sama seperti logo brand pendiri: nama tidak diganti menjadi nama lain. Jika logo akan dimasukkan ke project, ekstrak/duplikasi file dengan nama dan format yang sama sesuai persetujuan tempat penyimpanan (lihat §12.9.4.1). Bila file tidak tersedia di project, gunakan wordmark teks sesuai token tipografi sebagai fallback, bukan placeholder gambar. |
| 3 | Basmalah Arab | Disetujui teks | بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ |
| 4 | Salam | Disetujui teks (revisi 2026-12-03) | السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ — satu salam Arab lengkap. Tanpa transliterasi Latin, tanpa judul “Welcome / Salam”. |
| 5 | Pesan sambutan | Dihapus (revisi 2026-12-03) | Kalimat sambutan berbahasa Indonesia tidak lagi tampil. |
| 6 | Identitas ELFAN AI ACADEMY | Disetujui | Nama resmi pesantren/instansi: Elfan AI Academy |
| 7 | Identitas ELFAN Smart Audio | Disetujui | Nama sistem/solusi: ELFAN Smart Audio |
| 8 | Tanggal Hijriah | Terimplementasi (2026-12-03) | Tanggal Hijriah **aktual**, dihitung dari tanggal lokal perangkat dengan tabel Umm al-Qura (`hijri` 3.0.1), format `23 Jumadil Akhir 1448 H`. Koreksi kalender institusi tersedia via `hijriInstitutionOffsetDays` (kini `0`). Sinkronisasi waktu server tetap TBD (P-10). Rincian: §12.9.4.2. |
| 9 | Indikator posisi slide | Disetujui | Contoh `1/6`. Posisi slide ditampilkan di footer kanan (kerangka footer §12.9.2 berlaku di semua slide). |
| 10 | Navigasi slide (Android TV) | Disetujui | Mekanisme navigasi remote D-pad sesuai §3.1 dan §8.1; indikator posisi di footer kanan; tanpa sidebar, tanpa scroll, tanpa hover. |

**Pembagian status:**

- **Sudah disetujui:** elemen 3, 4, 6, 7, 9, 10 (teks baku dan mekanisme navigasi). Revisi 2026-12-03 menghapus judul “Welcome / Salam”, salam Latin, dan kalimat sambutan Indonesia; basmalah dan salam Arab lengkap dipertahankan.
- **Terimplementasi:** elemen 8 (tanggal Hijriah aktual, §12.9.4.2). Masih TBD: sinkronisasi waktu (P-10) dan koreksi kalender institusi. Logo elemen 1 dan 2 status tersedia (logo resmi), namun tempat penyimpanan final masih menunggu persetujuan (§12.9.4.1).

Catatan tes aset brand telah dilakukan terhadap 
`D:/Alwustho/Logo.zip` (ZIP penyediaan Product Owner, terakhir dimodifikasi 2026-11-26 15:25).
Berikut hasil pemeriksaan:

| File (nama dalam ZIP) | Jenis | Dimensi | Mode | Status |
| --- | --- | --- | --- | --- |
| `Logo/Elfan AI Academy Logo Transparent 2.png` | PNG (RGBA, non-interlaced) | 852 × 1064 | 8-bit RGBA (transparan) | Tersedia |
| `Logo/logo alwustho.png` | PNG (RGBA, non-interlaced) | 1264 × 1264 | 8-bit RGBA (transparan) | Tersedia |

Kedua file adalah sampul PNG yang memiliki tanda pari (PNG signature), bagian IEND, dan tidak
interlaced. Tidak ada modifikasi bentuk, warna, atau konten yang dilakukan pada kedua file ini.

Catatan ketiga: kedua file berada di luar direktori project ELFAN (`D:/Alwustho/`) dan masih dalam
bentuk arsip ZIP. Status "tersedia" di sini bermakna **logo resmi sudah disediakan oleh Product
Owner**, bukan bermakna logo sudah berada di project.

Konsentrasi path dalam ZIP menggunakan huruf drive `Logo/` dan file `logo alwustho.png` serta
`Elfan AI Academy Logo Transparent 2.png`. Jangan mengubah nama file atau memindahkan logo ke
project tanpa persetujuan; rekomendasi lokasi penyimpanan ada di §12.9.4.1.

**Elemen UI dan komposisi (kandidat desain UI/UX — Freebuff):**

- Pola K-1 (998 + 24 + 706 = 1728 unit kanvas; tinggi penuh 708).
- Panel kiri 998: basmalah Arab (typografi Arab khusus, `bodyLarge`) di atas salam Arab besar (`display`). Tidak ada transliterasi Latin dan tidak ada kalimat sambutan; blok salam di-fit ke panel (tidak dipotong, tidak di-ellipsis). Identitas ELFAN Smart Audio tampil di panel kanan.
- Panel kanan 706: identitas visual (logo/wordmark) di atas; jam besar (`heading1`, tabular figures) dan caption waktu di bawah.
  Jam menampilkan `HH:mm` sebagai elemen utama dan detik (`ss`) sebagai bagian dari komponen jam
  yang sama: ukuran `0.38 ×` jam, sejajar baseline, jarak rapat `0.08 ×` ukuran jam, dan slot lebar
  tetap dua digit tabular agar tick per detik tidak menggeser komposisi. Sisa ruang vertikal kartu
  dibagi rata oleh dua spacer (antara identitas dan jam, serta di bawah tanggal Hijriah) sehingga
  tidak ada ruang kosong berlebihan di antara identitas dan jam.
- Tanggal Hijriah: informasi utama yang wajib tampil; posisi ditentukan oleh komposisi desain (bisa di panel kanan, header, atau area terpisah kecil), namun selalu tampil — tidak boleh hilang.

**Usulan komposisi visual Slide 1 (alasan desain):**

1. Rekomendasi layout **panel ganda K-1**: panel kiri lebih lebar (7 kolom) untuk narasi sambutan; panel kanan (5 kolom) untuk identitas visual dan jam — meniru komposisi umum selamat datang yang seimbang antara teks sambutan dan elemen visual waktu.
2. Hirarki teks: salam dibaca dulu (ukuran terbesar, `display`/104), basmalah Arab mengikuti sebagai pengantar spiritual (typografi Arab dengan penampilan hormat, ukuran disesuaikan agar tetap terbaca dari jauh), kemudian identitas sistem di panel kanan.
3. Identitas merek: logo brand jika tersedia ditempatkan di panel kanan bersama jam; jika tidak tersedia, wordmark teks nama brand dengan tipografi yang konsisten, ditambah tanggal Hijriah yang tetap tampil.
4. Warna dan dekorasi: latar belakang tenang (dark-first; TV butuh kontras tinggi dan glare rendah), aksen warna brand pada elemen identitas atau border halus; tanpa dekorasi berlebihan yang mengganggu keterbacaan jarak jauh.
5. Navigasi dan indikator: indikator posisi slide (mis. `1/6`) di footer kanan sesuai aturan footer; navigasi remote standar tanpa interaksi lebih dari yang diperlukan.
6. Animasi masuk dan transisi: crossfade 400 ms seperti aturan transisi antar-slide (§12.7); elemen identitas dan waktu dapat muncul secara bertahap namun tanpa mengubah layout atau ukuran; maksimal 1–2 elemen beranimasi per tampilan.
7. Keterbacaan dan aksesibilitas TV: semua teks memenuhi anggaran tipografi §12.5, tabular figures untuk jam dan tanggal, kontras tinggi, font Arab terpisah/dibilang sebagai famili kandidat, dan jarak baca 3–5 m.

**Sumber data:**

- Nama pesantren, pesan, identitas visual, logo — konfigurasi pesantren/perangkat (TBD; belum ada model data/endpoint).
- Basmalah dan salam — teks disetujui langsung (tidak bergantung data eksternal).
- Tanggal Hijriah — tanggal lokal perangkat + tabel Umm al-Qura (`hijri` 3.0.1); rincian §12.9.4.2.
- Jam — waktu sistem perangkat; sinkronisasi waktu TBD.

**Perilaku tampilan dan interaksi:**

- Tidak ada aksi wajib dari pengguna pada slide ini.
- Jam diperbarui tanpa pergeseran layout (tabular figures).
- Rotasi otomatis berjalan sesuai P-07; jika durasi Slide 1 disetujui nanti, masukkan nilai final.

**Kondisi kosong / tidak tersedia:**

- Logo tidak tersedia di project atau gagal dimuat: gunakan wordmark teks brand (bukan gambar placeholder); kebutuhan aset sudah tercantum di §12.9.4 dan status logo sebagai tersedia. Logo yang tersedia hanya berlaku bila file logo benar-benar berupa logo asli (sudah disediakan Product Owner) dan dimasukkan ke project sesuai §12.9.4.1.
- Identitas visual kosong → bidang warna token + wordmark teks.
- Nama gedung kosong → label footer disembunyikan, status tetap.
- Tanggal Hijriah di luar rentang tabel Umm al-Qura (sebelum 1356 H / sesudah 1500 H) → tampilkan `Di luar rentang kalender` alih-alih tanggal tebakan; slot tanggal tidak dihilangkan.

**TBD / perlu konfirmasi:**

- Penyimpanan logo di project dan persetujuan tempat penyimpanan (§12.9.4.1).
- Koreksi kalender institusi (hisab/rukyat) dan sinkronisasi waktu (P-10); format dan zona tanggal Hijriah sudah diputuskan di §12.9.4.2.
- Sumber/zone waktu dan basis sinkronisasi jam.
- Sumber konfigurasi pesantren/gedung dan model datanya.
- Revisi durasi tampil Slide 1 (P-07).

**Catatan desain (Freebuff):** Slide 1 berfungsi sebagai salaman identitas pesantren. Logo adalah nilai tambah, namun semua elemen teks wajib sudah lengkap; komposisi yang diusulkan adalah contoh yang dapat ditinjau Product Owner. Logo bukan elemen yang diubah bentuk/warnanya; jika logo tersedia di project, pakai sesuai aturan di bawah. Jika melihat screenshot referensi yang diberikan Product Owner, Freebuff akan menyesuaikan komposisi tanpa mengubah konten/disetujui yang sudah ada.

#### 12.9.4.1 Aturan penggunaan logo dan kebutuhan aset brand (Slide 1)

- **Status tersedia:** Logo Alwustho Technologies dan logo Elfan AI Academy adalah logo resmi yang disediakan Product Owner dalam arsip ZIP `D:/Alwustho/Logo.zip` (terakhir dimodifikasi 2026-11-26 15:25). Status "tersedia" di sini bermakna logo resmi sudah disediakan, bukan bermakna logo sudah berada di project.
- **Tidak boleh dimodifikasi:** Logo tidak boleh digambar ulang, diubah bentuk, diubah warnanya, dirotasi, ditambahkan efek, atau digabungkan dengan elemen lain oleh AI atau alat apa pun. Bentuk, warna, dan konten asli logo dipertahankan.
- **Penyimpanan:** Logo yang akan digunakan di project harus disimpan dalam workspace dengan nama dan format yang sama.
File logo dari ZIP menggunakan nama asli:
  - `logo alwustho.png` (logo Alwustho Technologies)
  - `Elfan AI Academy Logo Transparent 2.png` (logo Elfan AI Academy)
Lokasi final dan struktur folder menunggu persetujuan; usulan lokasi adalah `assets/branding/` atau
`assets/logo/`. Hieraarki yang disarankan:
  - `assets/branding/alwustho/logo alwustho.png`
  - `assets/branding/elfan-ai-academy/Elfan AI Academy Logo Transparent 2.png`
  - Atau satu folder: `assets/logo/logo alwustho.png` dan `assets/logo/Elfan AI Academy Logo Transparent 2.png`.
Lokasi sebaiknya tidak di bawah `docs/` karena logo adalah aset aplikasi, bukan dokumen. Penempatan
di `assets/` mengikuti konvensi aset aplikasi dan memungkinkan build/framework memuatnya. Hieraarki
folder yang lebih spesifik (per brand) memudahkan pelacakan asal aset.
- **Ukuran dan proporsi:** Logo harus ditampilkan dengan proporsi asli (rasio aspek file). Jangan meregangkan (distort) logo dengan rasio yang berbeda; gunakan `BoxFit.contain` atau aturan yang setara agar logo terisi penuh dalam slot tanpa distorsi.
- **Slot dan area aman:** Logo ditempatkan di panel identitas visual Slide 1 (panel kanan 706 unit kanvas). Logo harus berada di dalam area aman 1728×972 (overscan 96/54). Ukuran logo disarankan tidak lebih dari tinggi/lebar slot yang tersedia; jika logo terlalu besar, kurangi ukuran dengan menjaga proporsi, bukan memangkas bagian logo yang penting.
- **Skala responsif:** Logo menyesuaikan ukuran slot yang tersedia agar tetap terbaca di berbagai ukuran layar, namun tetap memakai proporsi asli dan tidak boleh lebih besar dari slot yang ditentukan. Jika ukuran layar berubah, logo diskalakan dengan `scale` stage yang sama (§12.2), bukan dengan aturan ukuran terpisah per perangkat.
- **Transparansi:** Logo menggunakan saluran alpha (transparan). Pastikan latar di belakang logo tidak mengganggu keterbacaan logo atau membuat logo tidak terlihat jelas; logo harus tetap terbaca dengan latar yang dipilih.
- **Hierarki bersama elemen lain:** Logo ditempatkan di panel kanan bersama jam dan identitas visual; jika logo terlalu besar, sesuaikan ukuran slot identitas visual agar masih nyaman dengan elemen lain (jam, tanggal). Logo dan elemen identitas lainnya tidak boleh saling tumpang tindih.
- **Fallback:** Jika logo tidak tersedia di project atau gagal dimuat, gunakan wordmark teks nama brand dengan token tipografi yang disepakati (bukan placeholder gambar). Status logo sebagai tersedia tetap dicatat; fallback hanya diterapkan bila file tidak ada di project.

#### 12.9.4.2 Tanggal Hijriah Slide 1 (keputusan implementasi 2026-12-03)

Status: **IMPLEMENTED** (aplikasi). Dasar: revisi Product Owner 2026-12-03 dan pemeriksaan
repository referensi Falah Mobile.

| Butir | Keputusan / temuan |
| --- | --- |
| Sumber konversi | Paket `hijri` 3.0.1 (MIT, pub.dev) — tabel awal bulan Umm al-Qura (MCJDN, ±1356–1500 H). Konversi berjalan offline di perangkat, tanpa API jaringan. |
| Format | `<hari> <nama bulan Indonesia> <tahun> H`, mis. `23 Jumadil Akhir 1448 H`. Nama bulan memakai ejaan Kemenag (Muharram … Dzulhijjah). |
| Zona waktu | Tanggal **lokal perangkat**: hanya `year`/`month`/`day` lokal yang dibaca, sehingga tanggal Hijriah berganti bersama tanggal Masehi pada tengah malam lokal (WIB bila zona TV disetel Asia/Jakarta). |
| Koreksi institusi | `hijriInstitutionOffsetDays` (kini `0`) menggeser hari Gregorian sebelum konversi bila kalender resmi pesantren (hisab/rukyat) berbeda dari Umm al-Qura, umumnya ±1 hari. |
| Fallback | Di luar rentang tabel, label menampilkan `Di luar rentang kalender` — tidak ada tanggal tebakan. |
| Repository referensi Falah Mobile | `Roqak/falah-mobile` (MIT, branch `main`). `lib/features/hijri_calendar/hijri_calendar_screen.dart` masih stub 334 byte; `prayer_times_screen.dart` (328 B) dan `qibla_screen.dart` (309 B) juga stub. **Tidak ada logika kalender, jadwal salat, atau kiblat yang dapat diambil**, jadi hanya pilihan dependensi `hijri` yang diikuti. Jadwal salat dan kiblat **tidak** diimplementasikan pada tugas ini. |
| Validasi | Dicocokkan dengan anchor Umm al-Qura: 2024-03-11 → 1 Ramadan 1445 H; 2024-04-10 → 1 Syawal 1445 H; 2025-06-26 → 1 Muharram 1447 H; 2026-12-03 → 23 Jumadil Akhir 1448 H. Dijadikan test di `apps/tv/test/widget_test.dart`. |

**Asumsi yang belum tervalidasi:** kesesuaian Umm al-Qura dengan kalender resmi pesantren untuk
bulan berjalan belum dikonfirmasi; bila berbeda, setel `hijriInstitutionOffsetDays`. Sinkronisasi
waktu server (P-10) dan font Arab yang dibundel (P-02) masih terbuka.

#### 12.9.5 Slide 2 — Dashboard Aktivitas Hari Ini

Enam area berikut adalah konten yang disetujui, mengikuti pola informasi referensi dashboard Home
Assistant yang diberikan Product Owner. Susunan kartu mengikuti K-4; hierarki dan ukuran teks
ditetapkan desain, bukan Product Owner.

| Area | Kartu | Isi yang disetujui | Sumber data |
| --- | --- | --- | --- |
| A. Waktu dan Aktivitas Santri | 706×342 (5 kolom) | Jam digital besar · aktivitas santri yang sedang berlangsung · aktivitas santri berikutnya · mengacu pada **jadwal kegiatan harian santri**, bukan jadwal akademik | TBD — sumber jadwal kegiatan harian belum ditetapkan |
| B. Jadwal Salat | 414×342 (3 kolom) | Subuh, Zuhur, Asar, Magrib, Isya · penanda waktu salat saat ini dan berikutnya | Repository GitHub yang digunakan proyek; **nama repository dan endpoint TBD** |
| C. ELFAN Smart Audio | 560×342 (4 kolom) | Informasi layanan audio dari server ELFAN: Murottal · Kajian · Adzan · Iqamah · Pengingat waktu salat · Bel pergantian pelajaran | Server ELFAN (endpoint TBD) |
| D. Student Spotlight | 560×342 (baris 2) | Informasi atau profil santri · informasi kehadiran santri sesuai data yang tersedia | API SI SEKOLAH |
| E. Kata-Kata Mutiara | 560×342 (baris 2) | Kutipan Al-Qur'an · Hadis · Nasihat ulama | Server ELFAN |
| F. Agenda Akademik | 560×342 (baris 2) | Jadwal kegiatan akademik selama satu hari | API SI SEKOLAH |

| Aspek | Ketentuan |
| --- | --- |
| Tujuan dan fungsi | Ringkasan satu layar untuk hari ini: waktu, aktivitas, ibadah, layanan audio, sorotan santri, kutipan, dan agenda akademik. |
| Aturan header (disetujui 2026-12-07) | Jam digital besar tetap di kartu A. Header menampilkan identitas ELFAN, tanggal Masehi, tanggal Hijriah, dan jam ringkas 44 unit; hierarki tetap milik kartu A. |
| Elemen UI dan komposisi | K-4: baris 1 kartu A (706), B (414), C (560); baris 2 kartu D, E, F (masing-masing 560). Setiap kartu punya judul `caption/heading3` dan isi ringkas. Kartu A: jam 92 unit (angka terbesar di slide); maksimum 2 baris aktivitas (`body 36`, ≤ 32 karakter per baris). Kartu B: 5 baris × 44. Kartu C: 3 kolom × 2 baris chip layanan, label `caption`. Kartu D: nama `heading3`, kelas/kehadiran `body`, ring kehadiran. Kartu E: kutipan serif miring, maksimum 3 baris + sumber `caption`. Kartu F: maksimum 3 entri (`body 36` + `caption`). |
| Sumber data | Lihat tabel area. API SI SEKOLAH masih bergantung pada C-12 (**BLOCKED**); ketersediaan field belum dikonfirmasi. |
| Perilaku tampilan dan interaksi | Data diambil sekali per siklus rotasi. Jam berdetak tanpa layout shift. Kartu F menampilkan maksimum 3 entri terdekat; bila lebih, tampilkan penanda "+N kegiatan lain" dan daftar lengkap tersedia di Slide 4 (keputusan desain, bukan pengurangan konten). Tidak ada scroll. |
| Kondisi kosong / tidak tersedia | A: "Belum ada aktivitas hari ini". B: "Jadwal salat belum tersedia". C: "Layanan audio belum tersedia". D: "Belum ada data spotlight". E: "Belum ada kutipan". F: "Tidak ada agenda akademik hari ini". Setiap empty state mengisi kartunya sendiri; kartu lain dan kerangka tidak bergeser. |
| TBD / perlu konfirmasi | Sumber jadwal kegiatan harian santri (A) · nama repository dan endpoint jadwal salat (B) · status per layanan audio dari server (C) · kriteria pemilihan santri spotlight (D) · rotasi kutipan (E) · perilaku bila entri agenda > 3 (F) · kalender Hijriah (P-10) · zona waktu · ketersediaan API SI SEKOLAH |

**Perbedaan yang wajib dijaga:** A memakai jadwal **kegiatan harian santri**; F dan Slide 4 memakai
**agenda akademik**; B adalah jadwal salat; D adalah kehadiran santri dari API SI SEKOLAH. Keempatnya
bukan sumber yang sama dan tidak boleh saling menggantikan.

#### 12.9.6 Slide 3 — Informasi Kehadiran Santri

| Aspek | Ketentuan |
| --- | --- |
| Tujuan dan fungsi | Menampilkan rekap kumulatif kehadiran seluruh santri untuk **bulan berjalan**, sekaligus menyoroti santri yang perlu diperhatikan dan santri teladan. |
| Informasi utama (disetujui) | Total santri · total kehadiran · total izin · total sakit · total alpa · persentase kehadiran |
| Daftar A — Santri yang Perlu Diperhatikan | Santri dengan persentase kehadiran **di bawah 80%**: nama · kelas/asrama · jumlah kehadiran dan ketidakhadiran · persentase |
| Daftar B — Santri Teladan Kehadiran | Santri dengan kehadiran **100%** pada periode bulanan: nama · kelas/asrama · jumlah kehadiran · rekor kehadiran berturut-turut bila tersedia |
| Elemen UI dan komposisi | K-3: panel kiri 560×708 berisi persentase (`display 104`) + 5 baris statistik; dua panel kanan masing-masing 560×708 untuk daftar A dan B. Setiap baris daftar tinggi 98, dua baris teks: nama + kelas (`body 36`), lalu angka dan persentase (`caption 28`). Maksimum 5 baris per panel. |
| Sumber data | API SI SEKOLAH. Periode: bulan berjalan (disetujui). Cara agregasi dan ketersediaan field TBD. |
| Perilaku tampilan dan interaksi | Urutkan daftar A dari persentase terendah; daftar B dari kehadiran tertinggi atau rekor terpanjang (urutan TBD). Tidak ada scroll. Bila lebih dari 5 baris, perilaku paginasi/rotasi belum diputuskan (TBD) dan tidak boleh mengubah kerangka. |
| Kondisi kosong / tidak tersedia | Tidak ada data: "Data kehadiran bulan ini belum tersedia". Daftar A kosong: "Tidak ada santri di bawah 80%". Daftar B kosong: "Belum ada santri dengan kehadiran 100%". Jangan menampilkan `0` sebagai pengganti data yang tidak ada. |
| TBD / perlu konfirmasi | Satuan hitung kehadiran (hari/sesi) · batas bulan dan zona waktu · definisi izin/sakit/alpa · definisi rekor berturut-turut · perilaku bila baris > 5 · field yang tersedia di API SI SEKOLAH |

#### 12.9.7 Slide 4 — Jadwal Kegiatan Akademik

| Aspek | Ketentuan |
| --- | --- |
| Tujuan dan fungsi | Menampilkan **seluruh** kegiatan akademik selama satu hari, bukan hanya pelajaran formal. |
| Cakupan (disetujui) | Pelajaran formal · Tahfiz Al-Qur'an · Kajian kitab · Praktik pembelajaran · Ujian dan evaluasi · Kegiatan akademik lainnya |
| Informasi per entri (disetujui) | Tanggal dan hari (header) · waktu mulai dan selesai · nama kegiatan · pengajar/pembimbing · kelas atau kelompok · lokasi · status kegiatan |
| Elemen UI dan komposisi | K-2: dua kolom 852, masing-masing 5 baris × 98 + header baris 48. Urutan kolom-mayor (kolom kiri pagi, kolom kanan siang). Baris 1: waktu + nama kegiatan (`body 36`); baris 2: pengajar · kelas · lokasi (`caption 28`) + label status. Kapasitas 10 entri per hari. |
| Sumber data | API SI SEKOLAH; data mengikuti sinkronisasi API. Ketersediaan field dan jadwal sinkronisasi TBD. |
| Perilaku tampilan dan interaksi | Urut berdasarkan waktu. Kegiatan berlangsung diberi penanda bentuk + teks "Berlangsung"; kegiatan berikutnya diberi penekanan visual; kegiatan selesai tetap terlihat dengan label "Selesai" dan warna sekunder yang tetap memenuhi kontras 4.5:1. Tidak ada scroll. |
| Kondisi kosong / tidak tersedia | Empty state informatif: "Tidak ada kegiatan akademik terjadwal untuk <hari>, <tanggal>" + keterangan sinkronisasi terakhir bila tersedia. Header dan footer tetap. |
| TBD / perlu konfirmasi | Perilaku bila entri > 10 dalam sehari (paginasi/rotasi) · cara menentukan status berlangsung/berikutnya/selesai · format nama pengajar · field yang benar-benar tersedia di API SI SEKOLAH |

#### 12.9.8 Slide 5 — Prestasi Santri

| Aspek | Ketentuan |
| --- | --- |
| Tujuan dan fungsi | Memberi kesempatan tampil kepada **seluruh prestasi terverifikasi**, bukan hanya tiga, dan tanpa memprioritaskan popularitas. |
| Informasi per prestasi (disetujui) | Nama santri · foto bila tersedia · nama prestasi · nama kompetisi/kegiatan · bidang prestasi · tingkat kompetisi · peringkat/penghargaan · tanggal atau tahun pencapaian |
| Bidang (disetujui) | Akademik · Olahraga · Seni · Keagamaan · Teknologi · Kompetisi lainnya |
| Elemen UI dan komposisi | K-5: media 998×708 di kiri (foto `BoxFit.contain`, tanpa distorsi; bila tidak ada foto → bidang token + inisial), teks 706×708 di kanan. Teks: nama `heading1`, nama prestasi `heading2`, kompetisi `bodyLarge`, bidang/tingkat `body`, peringkat `heading1`, tahun `caption`, posisi antrean `caption` (mis. `12/87`). |
| Sumber data | Utama: API SI SEKOLAH jika tersedia. Alternatif: ELFAN Admin bila API belum menyediakan data prestasi. Ketersediaan dan field TBD. |
| Perilaku tampilan dan interaksi | Satu prestasi tampil pada satu waktu. Seluruh prestasi masuk **satu antrean** dan ditampilkan bergantian. Durasi **8–12 detik per prestasi**, disesuaikan dengan banyaknya informasi: usulan desain 8 detik untuk 4 field terisi, +1 detik per field tambahan, maksimum 12 detik. Setelah antrean selesai, kembali ke awal. Prestasi baru masuk setelah sinkronisasi. Transisi antar-prestasi hanya crossfade 400 ms. |
| Kondisi kosong / tidak tersedia | "Belum ada prestasi terverifikasi" menggantikan area sorotan; header dan footer tetap. Bila foto tidak tersedia, tetap tampilkan prestasi tanpa slot media kosong. |
| TBD / perlu konfirmasi | Ketersediaan API SI SEKOLAH · status "terverifikasi" dan field-nya · urutan antrean · izin tampil foto/nama · posisi antrean saat slide dipanggil lagi (lanjut atau mulai awal) · persetujuan formula durasi |

#### 12.9.9 Slide 6 — Karya Santri

| Aspek | Ketentuan |
| --- | --- |
| Tujuan dan fungsi | Menampilkan karya santri (desain atau dokumentasi) dalam halaman berisi enam karya, tanpa batas total jumlah karya. |
| Informasi per kartu | Media karya (desain/dokumentasi) · judul karya · pembuat/kelas · jenis karya. Field final TBD; tidak ada asumsi endpoint. |
| Elemen UI dan komposisi | K-6: 6 kartu 560×342 dalam grid 3×2. Setiap kartu: slot media 560×200 (`BoxFit.contain`, latar token, tanpa distorsi) + area teks 142: judul `body 36` 1 baris, pembuat `caption 28` 1 baris, jenis/tahun `caption 28` 1 baris. Semua kartu berukuran identik. |
| Durasi | **8 detik per halaman** (disetujui). Tidak ada batas total karya. Contoh 18 karya: halaman 1 karya 1–6, halaman 2 karya 7–12, halaman 3 karya 13–18; total 3×8 = 24 detik. |
| Sumber data | **TBD** — sumber data dan mekanisme pengelolaan karya belum ditentukan. Jangan mengasumsikan API SI SEKOLAH menyediakan data karya. |
| Perilaku halaman | Halaman menampilkan enam karya sesuai urutan antrean. Halaman terakhir boleh berisi kurang dari enam karya; tampilkan sisa karya tanpa card kosong atau placeholder. Setelah halaman terakhir, kembali ke awal untuk siklus berikutnya. Setelah seluruh antrean selesai, slide kembali ke **Slide 2 — Dashboard Aktivitas Hari Ini** (bukan Slide 1). |
| Kondisi kosong / tidak tersedia | "Belum ada karya dipublikasikan" menggantikan seluruh area kartu; header dan footer tetap. Media yang gagal dimuat menampilkan bidang token + judul, bukan ikon rusak. |
| TBD / perlu konfirmasi | Sumber data dan pengelolaan karya · field kartu · penyimpanan media · moderasi/izin publikasi · hak cipta · urutan karya · mekanisme penyimpanan cursor (Phase 7) |

**Persistent pagination (wajib, disetujui):**

| Aturan | Ketentuan |
| --- | --- |
| Cursor | Posisi terakhir disimpan persisten: identitas karya terakhir yang tampil + posisi halaman, bukan sekadar indeks array. Bertahan saat berpindah slide dan saat aplikasi restart. |
| Contoh alur | Tayangan pertama karya 1–18 (3 halaman). Setelah selesai, slide kembali ke Slide 2. Saat Slide 6 dipanggil lagi, mulai dari karya 19 (bila daftar masih memiliki karya setelah 18), bukan karya 1. |
| Tidak di-reset | Posisi tidak di-reset ketika berpindah slide. Reset hanya terjadi setelah mencapai akhir daftar, untuk siklus berikutnya. |
| Halaman terakhir | Bila kurang dari enam karya, tampilkan sisa karya saja tanpa card kosong; ukuran card tetap. |
| Karya baru | Masuk antrean setelah halaman yang sedang tampil selesai; tidak mengganggu halaman berjalan; urutan dan cursor yang berjalan dipertahankan. |
| Karya dihapus | Cursor berbasis identitas: bila karya acuan hilang, majukan ke karya berikutnya yang ada. Halaman yang sedang tampil diselesaikan tanpa mengisi slot kosong; data baru berlaku pada halaman berikutnya. |
| Urutan berubah | Cursor tetap pada identitas karya acuan; jangan memulai ulang dari karya pertama. |
| Akhir daftar | Setelah halaman terakhir selesai, cursor kembali ke awal untuk siklus berikutnya; setelah satu putaran penuh, slide kembali ke Slide 2. |

#### 12.9.10 Aturan lintas-slide untuk konten

1. **Satu snapshot per siklus.** Slide 1–4 mengambil data pada awal siklus rotasi dan tidak memuat ulang
   di tengah siklus, kecuali keadaan error/offline yang harus terlihat. Slide 5 dan 6 memakai antrean
   dan cursor sendiri sesuai §12.9.8–§12.9.9.
2. **Offline (N-06).** Tampilkan data cache + "Terakhir diperbarui <waktu>" di footer. Bila tidak ada
   cache, gunakan empty state slide terkait; jangan menampilkan angka lama tanpa penanda waktu.
3. **Empty state tidak mengubah kerangka.** Pesan kosong mengisi slot konten atau kartu terkait; header,
   footer, margin, ukuran font, dan ukuran kartu tetap. Tidak ada kartu kosong atau placeholder abu-abu
   tanpa teks.
4. **Data pribadi.** Nama dan kelas santri **disetujui** tampil pada Slide 3 dan 5; foto santri pada
   Slide 5 disetujui bila tersedia. Kebijakan izin publikasi/consent dan penampilan foto pada slide lain
   masih TBD (P-09).
5. **Teks.** Anggaran §12.5 berlaku: judul ≤ 40 karakter, subjudul ≤ 80, baris daftar ≤ 60, maksimum
   5 baris per kolom. Batas khusus kartu (Slide 2) dan kartu karya (Slide 6) ada di tabel slide.
   Kelebihan dipotong dengan ellipsis, bukan diperkecil.
6. **Angka.** Tabular figures; satuan dan format konsisten antar-slide; pemisah ribuan mengikuti locale
   yang disetujui (TBD).
7. **Ikon.** Hanya dari famili ikon yang disetujui (P-03). Selama P-03 belum diputuskan, gunakan label
   teks dan bentuk geometris; **tidak ada emoji** dan tidak ada dependency ikon baru.
8. **Tanpa elemen interaktif tersembunyi.** Konten slide tidak memuat tombol, tautan, form, atau menu.
   Aksi yang tersedia hanya navigasi slide dan jeda rotasi (§3.1, §8.1).
9. **Grafik dan media.** Hanya jika datanya tersedia; tidak ada chart dekoratif tanpa data. Media
   memakai slot tetap dan tidak mengubah crop/ukuran kartu antar-slide.
10. **Header tanpa jam.** Jam digital hanya ada di kartu A Slide 2 (D-11); header selalu berisi judul,
    tanggal, dan wordmark ELFAN.


---

### 12.10 Checklist penerimaan slide TV

- [ ] Stage 1920×1080 dengan satu perhitungan skala.
- [ ] Margin aman 96/54 diterapkan pada keenam slide.
- [ ] Header 120, content 708, footer 96, spacer 24 — identik.
- [ ] Tipografi per peran identik; tidak ada autosize.
- [ ] Tidak ada scroll dan tidak ada zoom/scale per elemen.
- [ ] Teks tidak melebihi anggaran; ellipsis konsisten.
- [ ] Indikator slide dan status berada di footer yang sama.
- [ ] Diuji pada 720p, 1080p, 4K, dan layar non-16:9 (letterbox).
- [ ] Seluruh aksi dapat dicapai dengan remote; fokus terlihat.
- [ ] Enam slide memakai nama dan urutan D-09; tidak ada slide tambahan atau penggantian fungsi.
- [ ] Setiap slide mengikuti pola komposisi §12.9.3 dan empty state-nya tidak menggeser kerangka.
- [ ] Header tanpa jam digital; tanggal dan wordmark ELFAN tampil; nama gedung di footer (D-11).
- [ ] Slide 2 memuat enam area A–F, dengan jadwal kegiatan harian santri (A) terpisah dari agenda akademik (F).
- [ ] Slide 3 menampilkan rekap kumulatif bulan berjalan, daftar < 80%, dan daftar kehadiran 100%.
- [ ] Slide 4 memuat seluruh jenis kegiatan akademik, dua kolom maksimum 10 entri, penanda status.
- [ ] Slide 5 memutar seluruh prestasi dalam satu antrean 8–12 detik, berulang, tanpa batas tiga.
- [ ] Slide 6 menampilkan 6 karya per halaman selama 8 detik, halaman terakhir tanpa card kosong.
- [ ] Cursor Slide 6 bertahan setelah pindah slide dan setelah aplikasi restart; karya baru tidak memotong halaman berjalan.

---

## 13. Traceability Requirement

| Requirement | Dampak dokumen ini |
| --- | --- |
| T-01 | **Direvisi**: dari "enam slide 16:9" menjadi kerangka kanvas konsisten + layout adaptif per perangkat; rincian konten per slide di §12.9 dan konten disetujui Product Owner (D-10) |
| T-02–T-06 | Tidak berubah; desain TV tidak mengubah perilaku audio, cache, pairing, atau boot |
| N-06 | Menambah kewajiban keadaan `offline` yang terlihat di UI (§8.4) |
| N-07 | Diperjelas: keterbacaan TV lewat kanvas dan skala tipografi (§12) |
| A-01–A-07 | Tidak berubah; hanya komposisi UI Admin yang diatur (§3.2) |

---

## 14. Keputusan, Asumsi, dan Hal yang Menunggu Persetujuan

### 14.1 Sudah disetujui

- Adaptive responsive menggantikan fixed 16:9 (D-01…D-07).
- Empat kategori perangkat dan pemisahan komponen dari aturan layout.
- Kerangka enam slide TV yang konsisten, tanpa zoom antar-slide.
- Konten, tujuan, sumber data, dan aturan penayangan Slide 1–6 (D-10), termasuk antrean prestasi dan
  paginasi karya dengan cursor persisten.
- Header TV tanpa jam digital; jam besar di kartu A Slide 2; identitas ELFAN dan tanggal tetap (D-11).

### 14.2 Menunggu persetujuan

| ID | Hal | Default bila tidak ada keputusan |
| --- | --- | --- |
| P-01 | Warna brand final (teal/amber kandidat) | **Diputuskan 2026-12-07** → D-12; Slide 1 dibekukan (D-13) |
| P-02 | Famili font (Lexend + Source Sans 3; Noto Naskh Arabic) | Idem |
| P-03 | Famili ikon (Phosphor butuh dependency vs Material Symbols bawaan) | Idem |
| P-04 | Nilai breakpoint 600/840/1200/1600 | Idem |
| P-05 | Skala tipografi dan spacing | Idem |
| P-06 | Dark mode untuk Admin | Admin light-first |
| P-07 | Durasi tampil Slide 1–4 dan perilaku jeda | 15–20 detik, dapat dijeda; Slide 5 (8–12 dtk/prestasi) dan Slide 6 (8 dtk/halaman) sudah disetujui |
| P-08 | Mekanisme deteksi perangkat TV (leanback/platform channel) | Ditunda ke Phase 7 |
| P-09 | Sumber data dan field yang belum ditetapkan, definisi metrik, serta kebijakan privasi/consent (§12.9). Sudah ditetapkan: API SI SEKOLAH untuk kehadiran, agenda akademik, dan spotlight; server ELFAN untuk kutipan dan layanan audio; repository GitHub proyek untuk jadwal salat | Slide menampilkan empty state; nama repository/endpoint dan data tidak dikarang |
| P-10 | Kalender Hijriah pada header TV | Tidak ditampilkan sampai diputuskan |

### 14.3 Asumsi

- Android TV yang dipakai mendukung Flutter dan mode leanback.
- Perangkat TV tidak memiliki layar sentuh sehingga input utama adalah remote.
- Admin diakses dari browser/desktop dengan lebar ≥ 1200 untuk pengalaman penuh.

---

## 15. Governansi Perubahan

- Perubahan token atau breakpoint harus memperbarui dokumen ini dan ADR terkait.
- Implementasi UI tidak boleh dimulai sebelum status dokumen menjadi `REVIEWED` dan P-01…P-10 diputuskan.
- Penyimpangan lokal per layar (mis. ukuran font khusus) dilarang; jika terpaksa, catat sebagai
  pengecualian dengan alasan dan persetujuan.
