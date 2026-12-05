# Development Guide — ELFAN Smart Audio

Status: **IMPLEMENTED** · Terakhir diperbarui: 2026-12-02 · Cakupan: ELFAN Core (backend)

## 1. Prasyarat

| Tool | Versi | Catatan |
| --- | --- | --- |
| Node.js | >= 22 (lokal: 24.16.0) | `engines` di `backend/package.json` |
| npm | 10.x (lokal 10.2.5) | |
| Git | 2.49.0 | |
| Flutter | 3.35.4 / Dart 3.9.2 | Untuk Phase 7–8, belum dipakai |
| Android SDK + ADB + JDK 17 | — | Untuk build/uji TV |

## 2. Setup Backend

```bash
cd backend
npm install            # dependencies sudah terpasang di workspace ini
cp .env.example .env   # bila belum ada; sesuaikan nilai (jangan commit .env)
npm run typecheck
npm run dev
```

Server default: `http://localhost:3000`.

### Variabel Environment

| Variabel | Wajib | Default | Keterangan |
| --- | --- | --- | --- |
| `NODE_ENV` | tidak | `development` | `development` \| `test` \| `production` |
| `PORT` | tidak | `3000` | 1–65535 |
| `HOST` | tidak | `0.0.0.0` | |
| `CORS_ORIGINS` | tidak | kosong | Daftar origin dipisah koma; kosong = semua origin browser ditolak |
| `LOG_LEVEL` | tidak | `debug` (dev), `info` (production) | `debug` \| `info` \| `warn` \| `error` |

Konfigurasi divalidasi di `src/config/env.ts`. Nilai tidak valid → proses berhenti dengan pesan
per-variabel dan exit code `1`. Variabel environment dari shell menang atas `.env`.

## 3. Perintah

| Perintah | Fungsi |
| --- | --- |
| `npm run dev` | `tsx watch src/server.ts` (restart otomatis) |
| `npm run typecheck` | `tsc --noEmit` |
| `npm run build` | `tsc` → `dist/` |
| `npm run start` | `node dist/server.js` |
| `npm run clean` | Hapus `dist/` |

## 4. Verifikasi Cepat

```bash
curl -s http://localhost:3000/
curl -s http://localhost:3000/api/health
curl -s http://localhost:3000/api/v1
curl -s -o /dev/null -w "%{http_code}\n" http://localhost:3000/api/unknown   # 404
curl -s -H "Origin: http://evil.example" http://localhost:3000/api/health    # 403 CORS_ORIGIN_DENIED
```

## 5. Konvensi Kode

1. ESM: import relatif wajib berekstensi `.js` (`import { env } from './config/env.js'`).
2. Tipe diimpor dengan `import type`.
3. Jangan membaca `process.env` di luar `src/config/env.ts`.
4. Log lewat `req.log` (request-scoped) atau `logger`; jangan `console.log` di modul aplikasi.
5. Error yang diharapkan dilempar sebagai `AppError` (atau turunannya) agar kontrak JSON konsisten.
6. Route baru didaftarkan di `src/routes/v1.ts`; modul di `src/modules/<nama>/`.
7. `createApp()` tidak boleh membuka port — I/O jaringan hanya di `bootstrap.ts`.
8. Setiap modul baru disertai dokumentasi di `docs/` dan ADR bila mengubah arsitektur.

## 6. Pemecahan Masalah

| Gejala | Penyebab umum | Solusi |
| --- | --- | --- |
| `invalid environment configuration` + exit 1 | `PORT` bukan angka, `NODE_ENV`/`LOG_LEVEL` tidak valid, `CORS_ORIGINS` bukan URL | Perbaiki `.env` |
| `EADDRINUSE` | Port sudah dipakai (mis. instance dev lain) | Hentikan proses lama atau ubah `PORT` |
| Browser diblokir CORS padahal curl berhasil | `CORS_ORIGINS` belum memuat origin admin/dev | Tambahkan origin, restart |
| Log JSON saat dev | `NODE_ENV=production` | Set `NODE_ENV=development` |
| `ERR_MODULE_NOT_FOUND` pada import relatif | Lupa ekstensi `.js` | Tambahkan `.js` |

## 7. Batasan Environment Windows

- Handler `SIGTERM`/`SIGINT` tidak dapat diverifikasi secara bermakna di Windows (tidak ada signal POSIX
  asli; `kill` dari Git Bash mengakhiri proses secara paksa). Graceful shutdown harus diuji di Ubuntu
  sebelum deployment (Phase 10).
- Path memakai forward slash di Bash (`/d/Projects/elfan-smart-audio`).

## 8. Yang Tidak Boleh Dilakukan

Lihat `AGENTS.md` di root repositori: tanpa SSH ke server produksi, tanpa mengubah Home Assistant,
tanpa migration sebelum desain database direview, tanpa deployment otomatis, tanpa mengarang hasil uji.
