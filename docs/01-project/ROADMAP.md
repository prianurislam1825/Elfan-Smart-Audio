# Roadmap — ELFAN Smart Audio

Status: **PROPOSED** · Terakhir diperbarui: 2026-12-02

Setiap fase dikerjakan dengan alur: Inspect → Plan → Implement → Test → Review → Update documentation → Report.
Fase tidak dikerjakan sekaligus.

| Fase | Fokus | Status | Hasil |
| --- | --- | --- | --- |
| 1 | Audit & Project Foundation | ✅ Selesai | `FOUNDATION_AUDIT.md`, `AGENTS.md`, indeks dokumentasi |
| 2 | ELFAN Core Foundation | ✅ Selesai & teruji lokal | Express app, env validation, logger, error handler, `GET /`, `GET /api/health`, Socket.IO, API versioning |
| 3 | Authentication & Database | ⬜ Berikutnya | Desain schema, login admin, RBAC, registry perangkat, token, audit log, keputusan pemilihan database (ADR baru) |
| 4 | Device Pairing | ⬜ | Pairing code sekali pakai, expired, registrasi perangkat, token, revoke, reconnect |
| 5 | Audio System | ⬜ | Audio library, metadata, playlist, queue, prioritas, scheduler, playback command/status, test audio |
| 6 | School Integration | ⛔ BLOCKED | Menunggu akses implementasi API sekolah di Home Assistant |
| 7 | Flutter TV | ⬜ | Enam slide, audio engine native, scheduler lokal, cache, pairing, WebSocket, offline fallback, boot |
| 8 | Flutter Admin | ⬜ | Auth, overview, perangkat, audio, jadwal, test audio, pengumuman, pengguna |
| 9 | Integration Testing | ⬜ | Multi-TV, playback, jadwal, manual test, offline, reconnect, restart, kompatibilitas TV |
| 10 | Deployment | ⬜ Menunggu persetujuan | Docker di Ubuntu 22.04 tanpa mengganggu Home Assistant |

## Ketergantungan

```mermaid
graph LR
  P1[Phase 1 Audit] --> P2[Phase 2 Core Foundation]
  P2 --> P3[Phase 3 Auth + DB]
  P3 --> P4[Phase 4 Pairing]
  P3 --> P5[Phase 5 Audio]
  P4 --> P7[Phase 7 TV]
  P5 --> P7
  P6[Phase 6 School API] --> P7
  P7 --> P9[Phase 9 Integration Test]
  P5 --> P8[Phase 8 Admin]
  P4 --> P8
  P8 --> P9
  P9 --> P10[Phase 10 Deployment]
```

Catatan: Phase 6 terblokir sampai implementasi API sekolah pada Home Assistant dapat diinspeksi.
Phase 3–5 dan 7 sebagian dapat dikerjakan tanpa Phase 6 karena data santri bisa di-mock pada level
kontrak yang belum final, **tetapi** jangan mengarang endpoint atau struktur response.

## Langkah Berikutnya (Phase 3)

1. Bandingkan kandidat database (SQLite/PostgreSQL/MySQL) dengan kebutuhan nyata: volume data santri, multi-TV, audit log, backup, isolasi layanan kantor.
2. Tulis `docs/03-backend/DATABASE_DESIGN.md` dan ADR pemilihan database.
3. Review desain sebelum migration dijalankan.
4. Implementasi auth admin, RBAC, registry perangkat, token, audit log.
