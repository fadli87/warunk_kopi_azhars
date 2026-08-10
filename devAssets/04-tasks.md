# Task List — Warunk Kopi Azhars

## Fase 0 — Setup
- [ ] Init repo `warunk_kopi_azhars` + Melos config (`melos.yaml`, workspace packages)
- [ ] Buat project Supabase baru (nama: Warunk Kopi Azhars)
- [ ] Jalankan `01-database-schema.sql` di Supabase SQL editor
- [ ] Setup `packages/core`: model Dart untuk Order, MenuItem, VariantOption, Staff, dll
- [ ] Setup `packages/data`: `SupabaseService` wrapper + provider Riverpod dasar
- [ ] Setup `packages/ui_kit`: theme (warna, font, spacing), komponen dasar (Button, Card, Badge)
- [ ] Setup CI: `melos run analyze`, `melos run test`

## Fase 1 — Backend & Auth
- [ ] Konfigurasi Supabase Auth: email/password untuk staff
- [ ] Konfigurasi Supabase Auth: OTP/phone untuk customer
- [ ] Implementasi seluruh RLS policy dari schema, uji manual per role
- [ ] Seed: 1 outlet "Warunk Kopi Azhars", beberapa `tables` dengan QR token, menu dummy (min 10 item + varian)
- [ ] Seed: staff dummy per role (owner, manager, cashier, barista)

## Fase 2 — POS
- [ ] UI grid menu (kategori + search)
- [ ] UI pemilihan varian (bottom sheet/dialog)
- [ ] UI keranjang & ringkasan order
- [ ] Flow submit order (mode `pos_counter`)
- [ ] Setup Drift schema lokal (mirror `orders`, `order_items`)
- [ ] Sync service: queue saat offline, flush saat online (`connectivity_plus`)
- [ ] UI daftar order masuk (dine_in_qr, pickup, delivery) + tombol konfirmasi
- [ ] Payment flow: cash
- [ ] Cetak struk via `esc_pos_bluetooth`
- [ ] Shift management: buka kasir (input opening cash), tutup kasir (rekonsiliasi)
- [ ] Void item + approval PIN

## Fase 3 — Admin Dashboard
- [ ] CRUD kategori menu
- [ ] CRUD menu item + varian (variant_groups, variant_options)
- [ ] Upload foto menu ke Supabase Storage
- [ ] CRUD inventory item + resep (link ke menu item)
- [ ] Alert stok menipis (badge/notif di dashboard)
- [ ] Laporan penjualan: grafik harian/mingguan/bulanan
- [ ] Laporan produk terlaris & jam ramai
- [ ] CRUD staff & assign role
- [ ] Export laporan ke PDF/Excel

## Fase 4 — Storefront: Dine-in QR
- [ ] Generate QR code per meja (dari `qr_code_token`)
- [ ] UI scan QR / deep link resolve `table_id`
- [ ] UI browse menu (Storefront) + kustomisasi varian
- [ ] Submit order dengan `source = dine_in_qr`
- [ ] UI status order real-time (subscribe ke `order_status_history`)

## Fase 5 — Storefront: Pickup/Delivery + Payment
- [ ] UI flow pickup: pilih waktu ambil
- [ ] UI flow delivery: input alamat
- [ ] Integrasi Midtrans/Xendit: checkout dari Storefront
- [ ] Integrasi Midtrans/Xendit: checkout dari POS (QRIS/kartu/e-wallet)
- [ ] Setup Firebase Cloud Messaging untuk notifikasi status order

## Fase 6 — KDS, Loyalty, Polish
- [ ] UI Kitchen Display System (list order real-time, sortir by waktu)
- [ ] Logic loyalty points (akumulasi per transaksi)
- [ ] UI redeem loyalty points di Storefront
- [ ] Testing end-to-end 3 alur order (counter, dine-in, pickup/delivery)
- [ ] Performance test offline-sync POS (simulasi mati internet 1-4 jam)

## Fase 7 — UAT & Launch
- [ ] UAT dengan kasir & owner asli
- [ ] Materi training kasir (cheat sheet POS)
- [ ] Materi training owner (cara baca laporan dashboard)
- [ ] Soft launch + monitoring error (Sentry/Crashlytics)
