# Phase 2 Verification — ELFAN Core Foundation

Status: **IMPLEMENTED** · Tanggal: 2026-12-02 · Environment: Windows 11, Node.js 24.16.0, npm 10.2.5, port 3000 / 3100 / 3101

Semua hasil di bawah adalah output nyata dari perintah yang dijalankan pada workspace ini.
Tidak ada hasil yang disimulasikan.

## 1. Typecheck

```bash
cd backend && npm run typecheck
```

```
> elfan-core@1.0.0 typecheck
> tsc --noEmit
```

Exit code `0`, tanpa error.

## 2. Production Build

```bash
cd backend && npm run build
```

```
> elfan-core@1.0.0 build
> tsc
```

Exit code `0`. `dist/` berisi `.js`, `.d.ts`, dan `.js.map` untuk seluruh modul.

## 3. Development Server (`npm run dev`)

```
2026-12-02T06:30:42.618Z INFO  ELFAN Core started {"url":"http://localhost:3000","health":"/api/health","websocket":"/socket.io","environment":"development","pid":6544}
```

## 4. Endpoint

| Uji | Hasil |
| --- | --- |
| `GET /` | 200, body memuat `service`, `version` `1.0.0`, `environment`, `endpoints` |
| `GET /api/health` | 200, `status: ok`, `checks.process: up`, `database`/`schoolApi`: `not_configured`, `Cache-Control: no-store`, header `X-Request-Id` |
| `GET /api/v1` | 200, `{"version":"v1","status":"available","endpoints":["/api/v1/health"]}` |
| `GET /api/v1/health` | 200 |
| `GET /api/nope` | 404, `{"error":{"code":"NOT_FOUND","message":"Cannot GET /api/nope","requestId":"..."}}` |
| `POST` JSON rusak | 400, `{"error":{"code":"BAD_REQUEST",...,"requestId":"..."}}` |
| Header keamanan helmet | Ada (CSP, COOP, CORP `cross-origin`, HSTS, `X-Content-Type-Options`, dst.) |
| `x-powered-by` | Tidak ada |

## 5. CORS

| Uji | Hasil |
| --- | --- |
| `Origin: http://localhost:5173` (terdaftar di `.env`) | `Access-Control-Allow-Origin: http://localhost:5173` |
| `Origin: http://evil.example` | 403 `CORS_ORIGIN_DENIED` + `requestId`, tanpa header `Access-Control-Allow-Origin` |
| Preflight `OPTIONS` origin terdaftar | 204 |
| Tanpa header `Origin` (klien native) | Dilayani normal |

Catatan: pada uji pertama, respons 403 CORS tidak memuat `requestId` karena middleware CORS berjalan
sebelum request-context. Urutan middleware diperbaiki (`requestContext` → `requestLogger` → helmet → cors)
dan uji diulang; sekarang `requestId` selalu ada.

## 6. Socket.IO

```bash
curl "http://localhost:3000/socket.io/?EIO=4&transport=polling"
```

```
0{"sid":"9uEB1F5wPSJ23S-DAAAA","upgrades":["websocket"],"pingInterval":25000,"pingTimeout":20000,"maxPayload":1000000}
```

Handshake Engine.IO berhasil dan mengiklankan upgrade WebSocket. **Belum diuji**: alur event penuh
(`server:hello`, `client:ping`, `server:pong`) dengan klien Socket.IO — belum ada klien uji di repositori.

## 7. Production Mode

```bash
NODE_ENV=production PORT=3101 node dist/server.js
```

```
{"timestamp":"2026-12-02T06:32:53.286Z","level":"info","message":"ELFAN Core started","url":"http://localhost:3101",...}
{"timestamp":"2026-12-02T06:32:57.160Z","level":"info","message":"HTTP request completed","requestId":"5c78eb3f-...","method":"GET","path":"/api/health","status":200,"durationMs":3.28}
```

Log JSON aktif di production; `GET /api/health` → 200.

## 8. Validasi Environment

```bash
PORT=abc node dist/server.js
# exit code: 1
# ELFAN Core failed to start: invalid environment configuration.
#   - PORT: Invalid input: expected number, received NaN
# Fix backend/.env (see backend/.env.example) and try again.
```

## 9. Belum Diverifikasi

1. Graceful shutdown `SIGTERM`/`SIGINT` — tidak dapat diuji di Windows (lihat `DEVELOPMENT_GUIDE.md` §7).
2. Alur event Socket.IO penuh.
3. Autentikasi, database, pairing, audio, scheduler, integrasi sekolah — belum diimplementasikan.
4. Uji beban/multi-klien.
5. Deployment Docker di Ubuntu 22.04.
