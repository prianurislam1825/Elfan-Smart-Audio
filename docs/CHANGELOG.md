# Changelog — ELFAN Smart Audio

Format mengikuti [Keep a Changelog](https://keepachangelog.com/). Versi mengikuti `backend/package.json`.

## [Unreleased]

### Added

- Phase 1: audit workspace (`docs/01-project/FOUNDATION_AUDIT.md`), indeks dokumentasi, ADR-0001/ADR-0002, dan `AGENTS.md` sebagai aturan permanen AI coding agent.
- Phase 2: Express 5 application factory (`backend/src/app.ts`) dengan helmet, CORS allowlist, body limit 1mb, request id, dan HTTP request logging.
- Phase 2: validasi environment berbasis Zod (`backend/src/config/env.ts`) yang menghentikan proses dengan pesan per-variabel bila konfigurasi tidak valid.
- Phase 2: logger leveled (`backend/src/config/logger.ts`) — pretty di development, JSON di production.
- Phase 2: centralized error handler + 404 handler dengan kontrak `{ error: { code, message, requestId, details? } }` (`backend/src/middleware/error-handler.ts`).
- Phase 2: `GET /`, `GET /api/health`, `GET /api/v1`, `GET /api/v1/health` (`backend/src/routes/*`, `backend/src/modules/health/*`).
- Phase 2: Socket.IO transport + lifecycle logging dan event `server:hello`, `client:ping`, `server:pong` (`backend/src/websocket/index.ts`).
- Phase 2: bootstrap dengan graceful shutdown dan handler `uncaughtException`/`unhandledRejection` (`backend/src/bootstrap.ts`), entry point `backend/src/server.ts`.
- ELFAN TV: aplikasi Flutter `apps/tv/` dengan Slide 1 (kanvas 1920×1080, layout adaptif, navigasi remote) dan test widget-nya.
- ELFAN TV: tanggal Hijriah aktual di Slide 1 lewat konversi Umm al-Qura (`hijri` 3.0.1), format `23 Jumadil Akhir 1448 H`, dengan offset institusi dan fallback di luar rentang tabel (`docs/01-project/DESIGN_SPECIFICATION.md` §12.9.4.2).

### Fixed

- Respons 403 CORS kehilangan `requestId` karena middleware CORS berjalan sebelum request-context; urutan middleware diperbaiki.

### Changed

- Tidak ada perubahan pada `package.json`, dependencies, atau `tsconfig.json` backend. Tidak ada dependency backend baru.
- ELFAN TV Slide 1 (revisi 2026-12-03): judul “Welcome / Salam”, salam Latin, dan kalimat sambutan Indonesia dihapus; basmalah, satu salam Arab lengkap, dua logo resmi, identitas ELFAN SMART AUDIO, jam digital, dan tanggal Hijriah tetap tampil.
- ELFAN TV Slide 1 (finalisasi 2026-12-03): detik jam dirapikan menjadi bagian komponen jam (baseline, `0.38 ×` ukuran jam, slot tetap dua digit) dan ruang vertikal kartu identitas dibagi merata lewat dua spacer agar jarak identitas→jam tidak berlebihan. Canvas 1920×1080, dua kolom, warna, tipografi, logo, salam, dan footer tidak berubah.

### Not done (by design)

- Deployment, commit Git otomatis, migration database, serta implementasi auth, pairing, audio, scheduler, dan integrasi API sekolah.
