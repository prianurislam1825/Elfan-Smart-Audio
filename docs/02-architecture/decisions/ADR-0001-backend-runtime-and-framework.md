# ADR-0001 — Runtime dan Framework ELFAN Core

Status: **REVIEWED** · Tanggal: 2026-12-02 · Keputusan disepakati sebelum Phase 1, diverifikasi pada audit.

## Konteks

ELFAN Core harus melayani REST API untuk ELFAN TV dan ELFAN Admin, mengelola perangkat, jadwal audio,
pengumuman, serta komunikasi realtime (perintah test suara, status playback, reconnect). Server target
adalah Ubuntu 22.04 yang juga menjalankan Home Assistant dalam layanan terpisah.

## Keputusan

- Runtime: **Node.js 22+** (lokal: 24.16.0), ESM.
- Framework: **Express 5**.
- Bahasa: **TypeScript** (strict) dengan `module`/`moduleResolution: nodenext`.
- Realtime: **Socket.IO 4** berbagi HTTP server yang sama.
- Validasi konfigurasi/input: **Zod 4**.

## Alasan

1. Satu bahasa (TypeScript) untuk seluruh API dan berbagi tipe dengan tooling web bila diperlukan.
2. Socket.IO memberi reconnect, heartbeat, rooms, dan fallback transport — kebutuhan langsung untuk banyak TV yang sering putus jaringan.
3. Express 5 mendukung handler async (error promise diteruskan ke error handler) sehingga tidak butuh `asyncHandler` manual.
4. Zod memvalidasi environment saat startup dan request body dengan satu library.
5. Node.js LTS mudah dijalankan sebagai service/Docker di Ubuntu tanpa menambah runtime lain.

## Konsekuensi

- Semua import relatif wajib berekstensi `.js` (aturan ESM Node).
- Tidak ada ORM/database pada Phase 2 — health endpoint melaporkan `not_configured`, bukan status palsu.
- Express 5 relatif baru; dependensi pihak ketiga harus diverifikasi kompatibilitasnya sebelum ditambahkan.
- Logging dibuat sendiri (leveled, JSON di production) agar tidak menambah dependency sebelum kebutuhan rotasi/transport muncul.

## Alternatif yang Dipertimbangkan

| Alternatif | Alasan tidak dipilih |
| --- | --- |
| Fastify | Ekosistem Socket.IO/Express middleware lebih dikenal tim; belum ada kebutuhan throughput yang menuntut migrasi |
| NestJS | Overhead struktur/dekorator untuk skala tim saat ini |
| Django/PHP | Tidak sejalan dengan stack TypeScript yang sudah disiapkan di workspace |
| Runtime Go | Tidak konsisten dengan tooling Flutter/web dan backend TypeScript yang sudah ada |
