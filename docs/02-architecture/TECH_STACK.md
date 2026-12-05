# Tech Stack — ELFAN Smart Audio

Status: **IMPLEMENTED** (diverifikasi dari `backend/package.json`, `package-lock.json`, dan output `npm ls` pada 2026-12-02)

## 1. Backend — ELFAN Core (`backend/`)

| Komponen | Versi terpasang | Peran |
| --- | --- | --- |
| Node.js | 24.16.0 (runtime lokal) | Runtime; `engines: >=22` |
| npm | 10.2.5 | Package manager |
| TypeScript | 7.0.2 | Compiler (`tsc`) |
| tsx | 4.23.15 | Dev runner + watch |
| Express | 5.3.0 | HTTP framework |
| Socket.IO | 4.8.4 | Realtime transport |
| Zod | 4.6.7 | Validasi environment & request |
| helmet | 8.3.0 | Security headers |
| cors | 2.8.6 | CORS allowlist |
| dotenv | 18.0.10 | Pemuatan `.env` |
| @types/node | 26.6.11 | Tipe Node |
| @types/express | 5.0.6 | Tipe Express 5 |
| @types/cors | 2.8.19 | Tipe CORS |

Catatan: **tidak ada** dependency baru yang ditambahkan pada Phase 2. Logging, request id, error handling, dan konfigurasi dibuat dengan modul bawaan Node/Express.

Belum terpasang (direncanakan): Prisma/ORM & driver database, library JWT/argon2, validator request per-modul, framework test (vitest/jest), Docker.

## 2. ELFAN TV (`apps/tv/`)

| Komponen | Versi | Status |
| --- | --- | --- |
| Flutter | 3.35.4 (sesuai environment pengembangan) | Belum ada proyek — Phase 7 |
| Dart | 3.9.2 | Belum ada proyek |
| Android SDK | 36 | Tersedia di mesin pengembangan |
| JDK | 17 | Tersedia |

## 3. ELFAN Admin (`apps/admin/`)

Flutter (belum ada proyek — Phase 8).

## 4. Infrastruktur

| Komponen | Keterangan |
| --- | --- |
| Server | Ubuntu 22.04 milik kantor, Docker tersedia |
| Home Assistant | Existing, terpisah dari ELFAN, tidak diubah |
| Database | **Belum diputuskan** — Phase 3 (ADR wajib) |
| Penyimpanan audio | `storage/audio/` (lokal, belum dipakai kode) |

## 5. Tooling Pengembangan

- VS Code di Windows 11, terminal Bash (Git Bash).
- Git 2.49.0, repositori lokal tanpa commit saat audit.
- Skill OpenCode terpasang di `.opencode/skills/` (termasuk `ui-ux-pro-max`, `design-system`, `ui-styling`).
