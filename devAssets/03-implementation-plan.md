# Implementation Plan — Warunk Kopi Azhars

## 1. Tech Stack
| Layer | Pilihan |
|---|---|
| Framework | Flutter |
| State management | Riverpod (+ riverpod_generator) |
| Backend | Supabase (Postgres, Auth, Realtime, Storage, RLS) |
| Local DB (offline POS) | Drift (SQLite) |
| Routing | go_router |
| Payment gateway | Midtrans atau Xendit (QRIS, e-wallet, kartu) |
| Printer struk | esc_pos_bluetooth / esc_pos_utils |
| Push notification | Firebase Cloud Messaging |
| Monorepo tooling | Melos |
| Testing | mocktail + riverpod_test |

## 2. Struktur Monorepo
```
warunk_kopi_azhars/
├── melos.yaml
├── packages/
│   ├── core/              # models (Order, MenuItem, Staff, dll), enums, formatters
│   ├── ui_kit/             # shared theme, komponen (tombol, card menu, badge status)
│   └── data/               # SupabaseService, repositories, Riverpod providers, DTO mapping
├── apps/
│   ├── pos/                 # Android/iOS tablet — offline-first (Drift)
│   ├── admin_dashboard/      # Flutter Web
│   └── storefront/           # Mobile (utama) + Web (opsional)
```

`packages/data` menjadi satu-satunya pintu ke Supabase — semua 3 app memakai repository yang sama supaya query & mapping model konsisten.

## 3. Fase Pengembangan

### Fase 0 — Setup (Minggu 1)
- Setup monorepo Melos, CI dasar (lint + format)
- Setup project Supabase, jalankan `01-database-schema.sql`
- Setup `packages/core` (model) & `packages/data` (Supabase client wrapper)
- Setup shared theme di `ui_kit` (brand coffee shop: warna, tipografi)

### Fase 1 — Backend & Auth (Minggu 2)
- Konfigurasi Supabase Auth (staff login email/password, customer login OTP/phone)
- Implementasi & test seluruh RLS policy dari schema
- Seed data awal: outlet, tables (QR), menu dummy, staff

### Fase 2 — POS MVP (Minggu 3-5)
- UI grid menu + varian + keranjang
- Flow "New Order" (mode default) untuk order counter
- Integrasi Drift untuk offline-first + sync service (queue order saat offline, push saat online)
- Payment flow (cash dulu, gateway menyusul di Fase 5)
- Cetak struk via Bluetooth printer
- Shift management (buka/tutup kasir)

### Fase 3 — Admin Dashboard MVP (Minggu 5-7, paralel dgn Fase 2)
- CRUD menu, kategori, varian
- CRUD inventory & resep, alert stok menipis
- Laporan penjualan dasar (grafik harian, produk terlaris)
- Manajemen staf & role

### Fase 4 — Storefront: Dine-in QR (Minggu 7-8)
- Generate & scan QR meja → resolve `table_id`
- Browse menu, kustomisasi varian, submit order
- Realtime status order (pending → ... → completed)
- Notifikasi ke POS/KDS saat order baru masuk

### Fase 5 — Storefront: Pickup/Delivery + Payment Gateway (Minggu 9-10)
- Flow order pickup/delivery + estimasi waktu
- Integrasi Midtrans/Xendit di POS & Storefront (QRIS, e-wallet, kartu)
- Push notification status order (FCM)

### Fase 6 — KDS, Loyalty, Polish (Minggu 11-12)
- Kitchen Display System sederhana (list order real-time untuk barista)
- Loyalty points (akumulasi & redeem)
- Export laporan PDF/Excel
- Testing end-to-end, bug fixing, performance tuning offline-sync

### Fase 7 — UAT & Launch (Minggu 13)
- User Acceptance Testing dengan staff outlet asli
- Training kasir & owner
- Soft launch + monitoring

## 4. Titik Integrasi Kritis
- **Sync offline POS**: gunakan `connectivity_plus` untuk deteksi status, antrian order tersimpan di Drift lalu di-flush ke Supabase saat online; perlu strategi conflict resolution (last-write-wins cukup untuk kasus ini karena order dibuat sekali).
- **Realtime**: gunakan Supabase Realtime channel per `outlet_id` untuk `orders` & `order_status_history`, di-subscribe oleh POS (KDS), Dashboard (live sales ticker), dan Storefront (status order customer).
- **QR meja**: `qr_code_token` di tabel `tables` di-generate otomatis, Storefront resolve token → `table_id` saat pertama kali load.

## 5. Risiko & Mitigasi
| Risiko | Mitigasi |
|---|---|
| Sync conflict saat POS lama offline | Batasi antrian offline (misal maks 4 jam), tampilkan warning ke kasir |
| Payment gateway gagal saat traffic tinggi | Fallback ke cash/manual entry, log status `failed` untuk retry |
| Printer Bluetooth tidak connect | Fallback ke struk digital (kirim ke WhatsApp/email) |
| RLS policy salah expose data | Test RLS policy dengan berbagai role sebelum go-live (bagian dari Fase 1) |
