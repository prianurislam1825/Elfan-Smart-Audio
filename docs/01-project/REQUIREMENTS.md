# Requirements — ELFAN Smart Audio

Status: **PROPOSED** · Terakhir diperbarui: 2026-12-02

Dokumen ini membedakan **keputusan yang disepakati**, **asumsi**, dan **hal yang butuh validasi**.
Item bertanda ✅ sudah diimplementasikan dan diuji; selebihnya belum.

## 1. Kebutuhan Fungsional

### 1.1 ELFAN Core

| ID | Kebutuhan | Status |
| --- | --- | --- |
| C-01 | REST API dengan versioning `/api/v1` | ✅ Phase 2 |
| C-02 | Endpoint kesehatan `/api/health` | ✅ Phase 2 |
| C-03 | Validasi environment saat startup, gagal cepat dengan pesan jelas | ✅ Phase 2 |
| C-04 | Error contract seragam + request id untuk penelusuran | ✅ Phase 2 |
| C-05 | Logging terstruktur (JSON di production) | ✅ Phase 2 |
| C-06 | Socket.IO untuk realtime perangkat | ✅ Transport & lifecycle; event domain menyusul |
| C-07 | Autentikasi admin & RBAC | ⬜ Phase 3 |
| C-08 | Registry perangkat, token perangkat, audit log | ⬜ Phase 3 |
| C-09 | Pairing code sekali pakai + kedaluwarsa | ⬜ Phase 4 |
| C-10 | Manajemen audio, playlist, antrean, prioritas | ⬜ Phase 5 |
| C-11 | Scheduler adzan/iqamah/murottal/kajian/pengumuman | ⬜ Phase 5 |
| C-12 | Integrasi API sekolah (migrasi connector dari Home Assistant) | ⬜ Phase 6 — **BLOCKED** |

### 1.2 ELFAN TV

| ID | Kebutuhan | Status |
| --- | --- | --- |
| T-01 | Enam slide Android TV dengan kerangka kanvas konsisten (`SlideStage`), aman overscan, fokus informasi santri; layout adaptif per kategori perangkat, bukan fixed 16:9 | ⬜ Phase 7 |
| T-02 | Pemutaran audio native Android (speaker TV), termasuk saat layar idle | ⬜ Phase 7 |
| T-03 | Scheduler lokal + cache audio untuk kondisi offline | ⬜ Phase 7 |
| T-04 | Pairing dengan ELFAN Core, reconnect otomatis | ⬜ Phase 4/7 |
| T-05 | Menerima perintah test suara dari admin | ⬜ Phase 7 |
| T-06 | Perilaku boot (autostart setelah TV menyala/restart) | ⬜ Phase 7 |

### 1.3 ELFAN Admin

| ID | Kebutuhan | Status |
| --- | --- | --- |
| A-01 | Login dan manajemen sesi | ⬜ Phase 8 |
| A-02 | Overview monitoring perangkat | ⬜ Phase 8 |
| A-03 | Manajemen perangkat (status, token, revoke) | ⬜ Phase 8 |
| A-04 | Manajemen audio & jadwal | ⬜ Phase 8 |
| A-05 | Test suara ke TV tertentu | ⬜ Phase 8 |
| A-06 | Manajemen pengumuman | ⬜ Phase 8 |
| A-07 | Manajemen pengguna & hak akses | ⬜ Phase 8 |

## 2. Kebutuhan Non-Fungsional

| ID | Kebutuhan | Catatan |
| --- | --- | --- |
| N-01 | Aman: tanpa secret di repo, token perangkat dapat dicabut, audit log | Sebagian ✅ (tidak ada secret di kode, `.env` diabaikan Git) |
| N-02 | Dapat dioperasikan bersama Home Assistant tanpa saling mengganggu | Port ELFAN harus berbeda dari Home Assistant (lihat asumsi A-03) |
| N-03 | Database terisolasi dari layanan kantor | Desain Phase 3 |
| N-04 | Log dapat ditelusuri per request (`X-Request-Id`) | ✅ Phase 2 |
| N-05 | Build production reproducible tanpa devDependencies saat runtime | ✅ `tsc` → `dist`, `npm start` |
| N-06 | TV tetap berfungsi saat jaringan putus | Phase 7 |
| N-07 | UI TV terbaca dari jarak jauh; animasi ringan (GPU-friendly) | Phase 7 |

## 3. Asumsi (belum dikonfirmasi)

| ID | Asumsi | Dampak bila salah |
| --- | --- | --- |
| A-01 | Android TV mengizinkan aplikasi Flutter berjalan sebagai launcher/foreground service untuk audio | Perlu pendekatan lain (mis. `MediaSession`, akses khusus) |
| A-02 | API sekolah dapat diakses dari ELFAN Core melalui jaringan kantor | Connector harus melalui Home Assistant |
| A-03 | ELFAN Core memakai port 3000 (default) dan tidak bentrok dengan Home Assistant | Perubahan konfigurasi port |
| A-04 | Satu server Ubuntu 22.04 menjalankan Core + Home Assistant secara terpisah (Docker untuk ELFAN) | Perlu server terpisah |
| A-05 | Jam adzan mengikuti jadwal yang ditetapkan pesantren, bukan perhitungan astronomis ELFAN | Perlu modul perhitungan |

## 4. Open Questions

1. Skema autentikasi API sekolah (API key, token, session, IP allowlist)?
2. Apakah ELFAN Core boleh menyimpan cache data santri, dan berapa lama?
3. Berapa jumlah TV yang ditargetkan pada tahun pertama (menentukan strategi broadcast)?
4. Apakah test audio harus memotong audio yang sedang berjalan (prioritas test vs adzan)?
5. Format dan lisensi file murottal/kajian yang akan didistribusikan.
6. Siapa yang berwenang menyetujui deployment ke server kantor?

## 5. Batasan (Constraints)

- Tidak menggunakan PWA/browser sebagai aplikasi utama TV.
- Tidak mengubah Home Assistant tanpa persetujuan.
- Tidak ada migration database sebelum desain direview.
- Tidak ada endpoint API sekolah yang dikarang.
