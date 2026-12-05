# API Specification — ELFAN Core

Status: **IMPLEMENTED** · Versi service: 1.0.0 · Terakhir diperbarui: 2026-12-02

Dokumen ini **hanya** memuat endpoint yang sudah ada di kode dan sudah diuji. Endpoint auth, device,
audio, schedule, announcement, dan integrasi sekolah belum ada dan tidak didokumentasikan di sini.

Base URL lokal: `http://localhost:3000` (port dari `PORT`).

## 1. Konvensi

- Konten: `application/json; charset=utf-8`.
- Setiap respons menyertakan header `X-Request-Id`. Nilai dari klien diterima bila cocok `^[A-Za-z0-9._:-]{8,128}$`.
- Kontrak error:

```json
{
  "error": {
    "code": "NOT_FOUND",
    "message": "Cannot GET /api/nope",
    "requestId": "0b7b864b-0fdb-4a0a-8e42-17643cef6a18"
  }
}
```

`details` hanya ada bila relevan (mis. daftar issue Zod). Stack trace tidak pernah dikirim ke klien.

Kode error yang sudah dipakai: `NOT_FOUND`, `CORS_ORIGIN_DENIED`, `BAD_REQUEST`, `VALIDATION_ERROR`, `INTERNAL_ERROR`.

## 2. GET /

Dokumen discovery service. Tidak ada autentikasi.

**200 OK**

```json
{
  "service": "elfan-core",
  "version": "1.0.0",
  "status": "running",
  "environment": "development",
  "timestamp": "2026-12-02T06:30:55.323Z",
  "endpoints": {
    "health": "/api/health",
    "api": "/api/v1",
    "apiHealth": "/api/v1/health"
  }
}
```

## 3. GET /api/health

Liveness/health untuk monitoring. Tanpa autentikasi. Header `Cache-Control: no-store`.

**200 OK**

```json
{
  "status": "ok",
  "service": "elfan-core",
  "version": "1.0.0",
  "environment": "development",
  "timestamp": "2026-12-02T06:30:55.553Z",
  "uptimeSeconds": 13.536,
  "checks": {
    "process": { "status": "up", "detail": "node v24.16.0" },
    "database": { "status": "not_configured", "detail": "Introduced in Phase 3 (database & authentication)" },
    "schoolApi": { "status": "not_configured", "detail": "Introduced in Phase 6 (school API integration)" }
  }
}
```

Aturan:

- `status`: `ok` bila tidak ada check berstatus `down`, selain itu `degraded`.
- Dependency yang belum diimplementasikan dilaporkan `not_configured` — tidak pernah dilaporkan `up` secara palsu.
- Endpoint ini tidak membocorkan nilai konfigurasi atau secret.

## 4. GET /api/v1

Indeks API versi 1.

**200 OK**

```json
{
  "version": "v1",
  "status": "available",
  "endpoints": ["/api/v1/health"]
}
```

## 5. GET /api/v1/health

Respons identik dengan `GET /api/health`.

## 6. Perilaku CORS

- Origin yang diizinkan ditentukan `CORS_ORIGINS` (dipisah koma, dinormalisasi ke origin URL).
- Origin yang tidak diizinkan → **403** `CORS_ORIGIN_DENIED` tanpa header `Access-Control-Allow-Origin`.
- Permintaan tanpa header `Origin` (klien native: Android TV, Flutter desktop) selalu dilayani.
- Preflight `OPTIONS` yang diizinkan → **204**.
- Bila `CORS_ORIGINS` kosong saat start, server mencatat warning; semua origin browser akan ditolak.

## 7. Perilaku Umum

| Kasus | Status | Kode |
| --- | --- | --- |
| Route tidak dikenal | 404 | `NOT_FOUND` |
| JSON body tidak valid | 400 | `BAD_REQUEST` |
| Origin CORS ditolak | 403 | `CORS_ORIGIN_DENIED` |
| Error Zod (validasi request) | 400 | `VALIDATION_ERROR` |
| Error tak terduga | 500 | `INTERNAL_ERROR` (pesan generik di production) |

Batasan body: JSON dan urlencoded maksimum `1mb`.

## 8. Endpoint yang Direncanakan (belum ada)

`/api/v1/auth/*`, `/api/v1/devices/*`, `/api/v1/pairing/*`, `/api/v1/audio/*`, `/api/v1/schedules/*`,
`/api/v1/announcements/*`, `/api/v1/school/*` — akan didokumentasikan saat diimplementasikan.
