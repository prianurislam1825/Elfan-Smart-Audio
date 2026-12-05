# ADR-0002 — Strategi Versioning API

Status: **IMPLEMENTED** · Tanggal: 2026-12-02

## Konteks

ELFAN TV dan ELFAN Admin adalah aplikasi native yang di-deploy terpisah dan tidak selalu diperbarui
bersamaan dengan server. Perubahan kontrak API yang merusak harus bisa dihindari tanpa memaksa semua
perangkat update serentak. Endpoint kesehatan juga dipakai monitoring yang tidak perlu versi.

## Keputusan

1. **URI versioning** untuk API bisnis: `/api/v1/<module>`.
2. **Endpoint operasional tanpa versi**: `/api/health` (stabil, untuk monitoring/liveness).
3. Endpoint kesehatan juga tersedia sebagai `/api/v1/health` agar klien versi tertentu dapat memakai satu prefix saja.
4. `/api/v1` mengembalikan dokumen indeks (`version`, `status`, `endpoints`).
5. Versi baru (`/api/v2`) hanya dibuat bila ada perubahan yang merusak; penambahan field non-breaking tidak menaikkan versi.

## Implementasi

- `backend/src/routes/index.ts` — agregator `/api`.
- `backend/src/routes/v1.ts` — router v1, tempat semua modul bisnis didaftarkan.
- `backend/src/config/service.ts` — konstanta `API_PREFIX`, `API_VERSION`.

## Konsekuensi

- Klien tidak menerima versi via header atau query — cukup prefix path, mudah di-debug di log/proxy.
- Setiap modul baru wajib didaftarkan di `v1Router`, bukan langsung di `app`.
- Perubahan response yang merusak memerlukan versi baru dan periode transisi; kebijakan deprecation belum ditetapkan (lihat open question di bawah).

## Terbuka

- Kebijakan deprecation dan masa dukung versi lama (perlu keputusan pemilik produk).
- Format error/response belum distandarkan lintas versi selain kontrak `{ error: {...} }` yang sudah berjalan.
