# ELFAN Smart Audio — Dokumentasi

Status dokumen: **IMPLEMENTED** (indeks) · Terakhir diperbarui: 2026-12-07

Sistem informasi dan otomasi audio untuk lingkungan pesantren. Terdiri dari ELFAN Core (backend),
ELFAN TV (Flutter Android TV), dan ELFAN Admin (Flutter), yang berjalan berdampingan dengan Home Assistant.

## Legenda Status

| Status | Arti |
| --- | --- |
| `DRAFT` | Catatan awal, belum ditinjau. |
| `PROPOSED` | Usulan desain, menunggu persetujuan/review. |
| `REVIEWED` | Sudah ditinjau, belum diimplementasikan. |
| `IMPLEMENTED` | Sudah ada di kode dan sudah diuji sesuai catatan pengujian. |

## Dokumen

### 01 — Project

| Dokumen | Status | Isi |
| --- | --- | --- |
| [PROJECT_OVERVIEW.md](01-project/PROJECT_OVERVIEW.md) | DRAFT | Konteks, tujuan, komponen sistem |
| [REQUIREMENTS.md](01-project/REQUIREMENTS.md) | PROPOSED | Kebutuhan fungsional/non-fungsional, asumsi, open questions |
| [ROADMAP.md](01-project/ROADMAP.md) | PROPOSED | Rencana fase 1–10 dan status aktual |
| [DESIGN_SPECIFICATION.md](01-project/DESIGN_SPECIFICATION.md) | PROPOSED | Design principles, adaptive layout 4 perangkat, breakpoint, token kandidat, kerangka 6 slide TV |
| [FOUNDATION_AUDIT.md](01-project/FOUNDATION_AUDIT.md) | IMPLEMENTED | Hasil audit workspace Phase 1 |

### 02 — Architecture

| Dokumen | Status | Isi |
| --- | --- | --- |
| [SYSTEM_ARCHITECTURE.md](02-architecture/SYSTEM_ARCHITECTURE.md) | PROPOSED | Arsitektur komponen dan batas layanan |
| [TECH_STACK.md](02-architecture/TECH_STACK.md) | IMPLEMENTED | Stack aktual yang terpasang dan versinya |
| [ADR-0001](02-architecture/decisions/ADR-0001-backend-runtime-and-framework.md) | REVIEWED | Node.js + Express 5 + TypeScript + Socket.IO |
| [ADR-0002](02-architecture/decisions/ADR-0002-api-versioning.md) | IMPLEMENTED | Strategi versioning API |
| [ADR-0003](adr/ADR-0003-adaptive-responsive-layout.md) | PROPOSED | Adaptive responsive layout + kerangka slide TV |

> Catatan: ADR-0003 ditempatkan di `docs/adr/` sesuai permintaan; ADR lain memakai
> `docs/02-architecture/decisions/`. Konsolidasi lokasi belum diputuskan.

### 03 — Backend

| Dokumen | Status | Isi |
| --- | --- | --- |
| [API_SPECIFICATION.md](03-backend/API_SPECIFICATION.md) | IMPLEMENTED | Endpoint yang benar-benar sudah ada |
| [WEBSOCKET_EVENTS.md](03-backend/WEBSOCKET_EVENTS.md) | IMPLEMENTED | Event Socket.IO yang sudah ada |

### 10 — Testing

| Dokumen | Status | Isi |
| --- | --- | --- |
| [PHASE-2-VERIFICATION.md](10-testing/PHASE-2-VERIFICATION.md) | IMPLEMENTED | Hasil uji nyata Phase 2 (typecheck, build, endpoint, CORS, Socket.IO) |

### 12 — Development

| Dokumen | Status | Isi |
| --- | --- | --- |
| [DEVELOPMENT_GUIDE.md](12-development/DEVELOPMENT_GUIDE.md) | IMPLEMENTED | Setup, perintah, konvensi, troubleshooting |
| [ELFAN-TV-SLIDE-1.md](12-development/ELFAN-TV-SLIDE-1.md) | IMPLEMENTED | Implementasi Slide 1 ELFAN TV (Flutter), struktur widget, hasil uji, asumsi terbuka |
| [ELFAN-TV-SLIDE-2.md](12-development/ELFAN-TV-SLIDE-2.md) | DRAFT | Slide 2 revisi 5: design system terpadu navy/cyan/emerald, dashboard K-4, responsive 720p–4K, motion, state loading/empty/error, data contoh preview |

### Lain-lain

| Dokumen | Status |
| --- | --- |
| [CHANGELOG.md](CHANGELOG.md) | IMPLEMENTED |

## Dokumen yang Direncanakan (belum dibuat)

Dokumen berikut baru dibuat ketika fase terkait benar-benar dikerjakan, agar tidak berisi karangan:

- `02-architecture/DATA_FLOW.md` — setelah alur data sekolah tervalidasi (Phase 6).
- `03-backend/DATABASE_DESIGN.md` — Phase 3 (sebelum migration).
- `04-tv-app/*` (ANDROID_TV_LIFECYCLE.md, OFFLINE_MODE.md, DEVICE_PAIRING.md) — Phase 4 & 7.
- `05-admin-app/*` — Phase 8.
- `06-audio-system/*` (AUDIO_ENGINE.md, AUDIO_SCHEDULER.md) — Phase 5.
- `07-integrations/SCHOOL_API_INTEGRATION.md` — Phase 6, setelah inspeksi implementasi Home Assistant.
- `08-infrastructure/DEPLOYMENT.md` — Phase 10, setelah persetujuan deployment.
- `09-security/SECURITY.md` — Phase 3.
- `10-testing/TESTING_STRATEGY.md` — Phase 9 (strategi menyeluruh; hasil uji per fase dicatat terpisah).
- `11-operations/*` — setelah deployment.
