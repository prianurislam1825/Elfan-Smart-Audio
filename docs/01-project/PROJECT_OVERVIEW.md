# Project Overview — ELFAN Smart Audio

Status: **DRAFT** · Terakhir diperbarui: 2026-12-02

## 1. Latar Belakang

ELFAN adalah sistem informasi dan otomasi audio untuk lingkungan pesantren. Sistem menampilkan
informasi santri pada layar Android TV, memutar audio keagamaan secara terjadwal, dan menyediakan
kendali administrator atas banyak perangkat TV sekaligus.

Sistem berjalan **berdampingan** dengan Home Assistant yang sudah ada di server kantor. Home Assistant
tetap berjalan sebagai layanan terpisah dan tidak boleh dihentikan atau dimodifikasi. Integrasi API
sekolah yang sudah ada pada Home Assistant menjadi referensi implementasi, bukan objek yang dibangun ulang.

## 2. Komponen

| Komponen | Teknologi | Peran | Status |
| --- | --- | --- | --- |
| ELFAN Core | Node.js 22+, Express 5, TypeScript, Socket.IO | REST API, auth, device & pairing, jadwal, audio library, integrasi API sekolah, realtime | Foundation selesai (Phase 2) |
| ELFAN TV | Flutter native Android TV | Enam slide informasi, pemutaran audio di speaker TV, cache, scheduler lokal, pairing, offline fallback | Belum dimulai |
| ELFAN Admin | Flutter | Dashboard, manajemen perangkat/audio/jadwal/pengumuman, test suara, pengguna & hak akses | Belum dimulai |
| Home Assistant | Existing (server kantor) | Sumber referensi integrasi API sekolah | Existing, tidak diubah |

## 3. Kemampuan Utama yang Dituju

1. Menampilkan enam slide informasi santri dengan ukuran konsisten dan terbaca dari jarak jauh.
2. Adzan dan iqamah otomatis sesuai jadwal.
3. Murottal dan kajian terjadwal.
4. Pengumuman otomatis dan manual.
5. Test audio langsung dari administrator ke Android TV tertentu.
6. Pengelolaan banyak perangkat Android TV (registry, token, status koneksi).
7. Data sekolah (santri, absensi, prestasi, jadwal, kelas, portofolio) dari API sekolah existing.

## 4. Prinsip Arsitektur

- **Audio diputar di Android TV**, bukan di server. Server hanya mengelola metadata, jadwal, dan perintah.
- **School application adalah system of record.** ELFAN Core tidak menyimpan duplikat sebagai sumber kebenaran.
- **Offline-first di TV**: jadwal dan audio di-cache agar tetap berjalan saat jaringan terputus.
- **Modular**: setiap domain (auth, devices, audio, schedules, announcements, school-integration) adalah modul terpisah.
- **Keamanan berlapis**: token perangkat, RBAC admin, audit log, isolasi database dari layanan kantor.

## 5. Hal yang Belum Diketahui (butuh validasi)

- Skema dan autentikasi API sekolah yang dipakai Home Assistant.
- Kapasitas dan model Android TV yang akan dipasang.
- Kebutuhan jam adzan (sumber jadwal sholat) dan preferensi mazhab/metode perhitungan.
- Kebijakan retensi audio, rekaman, dan log.
- Mekanisme backup dan topologi jaringan server kantor.
