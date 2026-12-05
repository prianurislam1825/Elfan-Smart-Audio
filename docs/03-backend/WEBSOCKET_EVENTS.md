# WebSocket Events — ELFAN Core

Status: **IMPLEMENTED** (transport & lifecycle Phase 2) · Terakhir diperbarui: 2026-12-02

Socket.IO 4 menempel pada HTTP server yang sama dengan Express. Path default `/socket.io`.
Client default tidak disajikan (`serveClient: false`).

## 1. Konfigurasi

| Parameter | Nilai |
| --- | --- |
| `serveClient` | `false` |
| `pingInterval` | 25000 ms |
| `pingTimeout` | 20000 ms |
| `cors.origin` | daftar `CORS_ORIGINS` |
| `cors.credentials` | `true` |

Klien native tanpa header `Origin` dapat terhubung. Autentikasi socket **belum ada**; lihat bagian 5.

## 2. Event Server → Client

### `server:hello`

Dikirim sekali tepat setelah koneksi terbentuk.

```json
{
  "service": "elfan-core",
  "version": "1.0.0",
  "socketId": "9uEB1F5wPSJ23S-DAAAA",
  "serverTime": "2026-12-02T06:31:10.000Z"
}
```

### `server:pong`

Dikirim sebagai balasan `client:ping` bila klien **tidak** menyertakan callback acknowledgement.

```json
{ "serverTime": "2026-12-02T06:31:12.000Z", "echo": { "any": "payload" } }
```

## 3. Event Client → Server

### `client:ping`

Payload bebas. Bila klien mengirim acknowledgement callback, server memanggil callback dengan
`{ serverTime, echo }` dan tidak mengirim `server:pong`. Berguna untuk mengukur latensi jaringan TV.

## 4. Lifecycle

| Kejadian | Log |
| --- | --- |
| Koneksi | `Socket.IO client connected` + `socketId`, `transport`, `origin` |
| Disconnect | `Socket.IO client disconnected` + `socketId`, `reason` |

`server:hello` dan `client:ping` tidak mengubah state domain apa pun.

## 5. Yang Belum Ada (jangan diasumsikan)

- Autentikasi token perangkat/admin pada handshake.
- Room/namespace per perangkat atau per admin.
- Event audio: `audio:play`, `audio:stop`, `audio:test`, `audio:status`.
- Event jadwal, pengumuman, pairing, atau sinkronisasi data sekolah.

Event tersebut akan ditetapkan lewat ADR dan didokumentasikan di sini saat Phase 3–5.

## 6. Catatan Pengujian

Handshake Engine.IO sudah diverifikasi pada 2026-12-02:

```
GET /socket.io/?EIO=4&transport=polling
→ 0{"sid":"...","upgrades":["websocket"],"pingInterval":25000,"pingTimeout":20000,"maxPayload":1000000}
```

Alur event penuh (hello/ping/pong) belum diuji dengan klien Socket.IO; belum ada klien uji di repositori.
