# System Architecture — ELFAN Smart Audio

Status: **PROPOSED** · Cakupan yang sudah ada di kode: ELFAN Core foundation (Phase 2).
Komponen bertanda *(planned)* belum diimplementasikan.

## 1. Gambaran Komponen

```mermaid
graph TB
  subgraph Client["Lingkungan Pesantren"]
    TV1["ELFAN TV 1<br/>Flutter Android TV"]
    TV2["ELFAN TV N<br/>Flutter Android TV"]
    ADM["ELFAN Admin<br/>Flutter"]
  end

  subgraph Server["Server Ubuntu 22.04 (kantor)"]
    CORE["ELFAN Core<br/>Node.js + Express 5 + Socket.IO"]
    DB[("Database ELFAN<br/>isolated")]
    FILES["storage/audio"]
    HA["Home Assistant<br/>EXISTING — jangan diubah"]
    SCHOOL["API Sekolah<br/>system of record"]
  end

  ADM -->|"REST /api/v1 + WebSocket"| CORE
  TV1 -->|"REST + WebSocket"| CORE
  TV2 -->|"REST + WebSocket"| CORE
  CORE --- DB
  CORE --- FILES
  HA -->|"integrasi existing"| SCHOOL
  CORE -.->|"Phase 6: connector mengikuti implementasi HA"| SCHOOL
```

## 2. Batas Layanan

| Layanan | Batas tanggung jawab | Tidak boleh |
| --- | --- | --- |
| ELFAN Core | API, auth, perangkat, jadwal, metadata audio, orkestrasi perintah | Memutar audio, mengubah konfigurasi Home Assistant |
| ELFAN TV | Menampilkan slide, memutar audio di speaker TV, scheduler lokal, cache | Menjadi sumber kebenaran data santri |
| ELFAN Admin | Operasi administrator | Menyimpan token perangkat secara permanen |
| Home Assistant | Existing, sumber referensi integrasi | Dihentikan/dimodifikasi oleh ELFAN |
| API Sekolah | System of record data santri | Digantikan ELFAN |

## 3. Arsitektur Internal ELFAN Core (Phase 2, aktual)

```mermaid
graph LR
  ENTRY["server.ts<br/>entry + env error handling"] --> BOOT["bootstrap.ts<br/>http + socket.io + shutdown"]
  BOOT --> APP["app.ts<br/>Express factory"]
  APP --> MW["middleware<br/>requestContext, requestLogger,<br/>helmet, cors, json"]
  MW --> ROOT["routes/root.ts<br/>GET /"]
  MW --> API["routes/index.ts<br/>/api"]
  API --> HEALTH["modules/health<br/>GET /api/health"]
  API --> V1["routes/v1.ts<br/>/api/v1"]
  V1 --> HEALTH
  APP --> ERR["error-handler<br/>404 + centralized error"]
  BOOT --> WS["websocket/index.ts<br/>Socket.IO transport"]
  ROOT --> CFG["config/env.ts<br/>Zod validation"]
  HEALTH --> CFG
  WS --> CFG
```

Struktur direktori:

```
backend/src/
├── app.ts                     # Express factory (tanpa side effect jaringan)
├── bootstrap.ts               # listen, Socket.IO, graceful shutdown
├── server.ts                  # entry point
├── config/
│   ├── env.ts                 # validasi environment + tipe AppEnv
│   ├── logger.ts              # logger leveled, JSON di production
│   └── service.ts             # nama/versi service, prefix API
├── middleware/
│   ├── request-context.ts     # X-Request-Id, child logger, HTTP log
│   └── error-handler.ts       # 404 + error handler terpusat
├── modules/
│   ├── health/                # health service + routes
│   ├── auth/                  # (kosong, Phase 3)
│   ├── devices/               # (kosong, Phase 3/4)
│   ├── pairing/               # (kosong, Phase 4)
│   ├── audio/                 # (kosong, Phase 5)
│   ├── schedules/             # (kosong, Phase 5)
│   ├── announcements/         # (kosong, Phase 5)
│   └── school-integration/    # (kosong, Phase 6)
├── routes/
│   ├── root.ts                # GET /
│   ├── index.ts               # /api aggregator
│   └── v1.ts                  # /api/v1
├── shared/
│   └── errors.ts              # AppError, ValidationError, NotFoundError
└── websocket/
    └── index.ts               # Socket.IO server
```

## 4. Prinsip Realtime

- Socket.IO berbagi HTTP server dengan Express (satu port, satu proses).
- Phase 2 hanya mengimplementasikan transport + lifecycle. **Tidak ada event privileged** sebelum auth perangkat (Phase 3/4), sehingga socket tanpa autentikasi tidak dapat memicu aksi.
- Rencana namespace kanal perangkat/admin akan dicatat di ADR saat dirancang, bukan diasumsikan sekarang.

## 5. Keputusan Terbuka

- Strategi database (Phase 3, butuh ADR).
- Mekanisme penyimpanan file audio (`storage/audio` lokal vs object storage).
- Pola distribusi perintah audio: broadcast vs targeted room per device.
- Topologi deployment Docker di server kantor (Phase 10).
