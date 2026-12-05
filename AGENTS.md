# AGENTS.md — Aturan Permanen AI Coding Agent (ELFAN Smart Audio)

Dokumen ini mengikat setiap AI coding agent (dan kontributor manusia) yang bekerja di repositori ini.
Aturan di bawah tidak boleh dilanggar tanpa persetujuan eksplisit pemilik proyek.

Terakhir diperbarui: 2026-12-02 (revisi arah desain adaptive).

---

## 1. Konteks Proyek

- Nama: **ELFAN Smart Audio** — sistem informasi dan otomasi audio lingkungan pesantren.
- Workspace: `D:\Projects\elfan-smart-audio`.
- Komponen: `backend/` (ELFAN Core), `apps/tv/` (ELFAN TV, Flutter Android TV), `apps/admin/` (ELFAN Admin, Flutter), `docs/`, `database/`, `storage/`.
- `apps/tv` dan `apps/admin` **masih kosong** (belum ada proyek Flutter). Jangan menganggapnya sudah ada.
- Home Assistant di server kantor adalah sistem **existing**. Integrasi API sekolah sudah ada di Home Assistant dan menjadi referensi; implementasi aktual **belum** diinspeksi.

## 2. Batas Kewenangan

DILARANG:

1. Bekerja di luar workspace proyek ELFAN.
2. SSH ke server produksi atau melakukan deployment.
3. Menghentikan, menghapus, atau mengubah Home Assistant dan layanan kantor lainnya.
4. Menghapus file yang sudah ada, `git reset`, atau `git clean`.
5. Membaca atau menampilkan isi `.env` yang berisi secret.
6. Menjalankan database migration sebelum desain database direview.
7. Mengarang endpoint API sekolah, struktur response, atau hasil pengujian.
8. Commit/push otomatis tanpa permintaan pengguna.

WAJIB:

1. Inspeksi kondisi aktual sebelum mengubah file.
2. Perubahan kecil, terfokus, dan dapat ditelusuri.
3. Menjalankan `npm run typecheck` dan `npm run build` di `backend/` setelah perubahan TypeScript.
4. Memperbarui dokumentasi terkait di `docs/` pada perubahan yang sama.
5. Menandai asumsi dan hal yang belum tervalidasi secara eksplisit.

## 3. Stack dan Konvensi Backend

- Node.js >= 22 (environment pengembangan saat ini: Node 24.16.0), npm 10.2.5.
- Express 5, Socket.IO 4, Zod 4, TypeScript 7, ESM (`"type": "module"`), `tsx` untuk dev.
- Wajib: `module: nodenext` → semua import relatif memakai ekstensi `.js` (mis. `./app.js`).
- `strict`, `exactOptionalPropertyTypes`, `noUncheckedIndexedAccess`, `noUnusedLocals`, `noUnusedParameters` aktif. Jangan melemahkan opsi ini untuk "memperbaiki" error.
- Import tipe harus `import type` (`verbatimModuleSyntax`).
- Konfigurasi hanya melalui `src/config/env.ts` (divalidasi Zod, gagal start jika tidak valid). Jangan membaca `process.env` langsung di modul lain.
- Logging hanya melalui `src/config/logger.ts` (JSON di production, pretty di development). Jangan memakai `console.log` di kode aplikasi selain entry point.
- Semua error yang diharapkan memakai `AppError` (`src/shared/errors.ts`) agar kontrak error konsisten:
  `{ "error": { "code", "message", "requestId", "details?" } }`.
- Modul baru: `src/modules/<nama>/` dengan `*.routes.ts`, `*.service.ts`, dan dokumentasi di `docs/`.
- Endpoint bisnis baru selalu di bawah `/api/v1/...`; endpoint operasional (health) tetap tanpa versi.

## 4. Konvensi Dokumentasi

- Setiap dokumen di `docs/` memakai status: `DRAFT`, `PROPOSED`, `REVIEWED`, `IMPLEMENTED`.
- Bedakan jelas: keputusan yang disepakati, asumsi, dan hal yang butuh validasi.
- Keputusan arsitektur dicatat sebagai ADR di `docs/02-architecture/decisions/`.
- Diagram memakai Mermaid.
- Indeks dokumen: `docs/README.md`.

## 5. UI/UX

- Skill resmi `ui-ux-pro-max` sudah terpasang di `.opencode/skills/ui-ux-pro-max`.
- Sebelum implementasi UI: design research → arah desain → tipografi → color palette → spacing → component system → interaction pattern → `MASTER.md`.
- Tidak memakai emoji sebagai ikon UI. Tidak memakai layout dashboard web yang dipaksakan ke TV.
- **Adaptive responsive**: layout menyesuaikan ukuran ruang dan karakteristik perangkat (Android TV, desktop, tablet, mobile). Jangan mengunci aplikasi pada rasio 16:9.
- ELFAN TV: enam slide dengan kerangka kanvas konsisten (`SlideStage`), terbaca dari jarak jauh, navigasi remote, animasi GPU-friendly; tidak ada perubahan ukuran/zoom antar-slide.
- Acuan desain: `docs/01-project/DESIGN_SPECIFICATION.md`. Keputusan arsitektur: `docs/adr/ADR-0003-adaptive-responsive-layout.md`.

## 6. Alur Kerja per Fase

`Inspect → Plan → Implement → Test → Review → Update documentation → Report`.

Jangan mengeksekusi beberapa fase sekaligus. Jika informasi benar-benar tidak tersedia, tandai `BLOCKED`
dan lanjutkan pekerjaan lain yang tidak bergantung padanya.

## 7. Status Fase Saat Ini

| Fase | Status |
| --- | --- |
| Phase 1 — Audit & Foundation | Selesai (lihat `docs/01-project/FOUNDATION_AUDIT.md`) |
| Phase 2 — ELFAN Core Foundation | Selesai & teruji lokal |
| Phase 3 — Authentication & Database | Belum dimulai |
| Phase 4–10 | Belum dimulai |

## 8. Perintah Penting

```bash
cd backend
npm run dev        # tsx watch, default http://localhost:3000
npm run typecheck  # tsc --noEmit
npm run build      # tsc -> dist/
npm run start      # node dist/server.js
```
