# Walkthrough — Warunk Kopi Azhars (Cara Kerja Sistem End-to-End)

## Gambaran Umum
Tiga aplikasi (POS, Admin Dashboard, Storefront) adalah "jendela" berbeda ke satu database Supabase yang sama. Tidak ada sinkronisasi manual — begitu satu app menulis data, dua app lainnya langsung melihat perubahan lewat Supabase Realtime.

## Skenario 1: Pelanggan Order Langsung di Kasir (`pos_counter`)
1. Pelanggan datang ke counter, pesan ke kasir secara verbal.
2. Kasir buka POS (layar default = "New Order"), pilih menu + varian dari grid.
3. Kasir pilih dine-in-tanpa-QR atau takeaway, input metode bayar, konfirmasi.
4. Order tersimpan ke Supabase dengan `source = pos_counter`, `payment_timing = upfront`, status `confirmed`.
5. Order otomatis muncul di layar KDS (barista) karena subscribe realtime ke `orders` filter `outlet_id`.
6. Barista update status jadi `in_progress` lalu `ready` dari KDS/POS.
7. Struk dicetak via printer Bluetooth.
8. **Kalau internet putus** di langkah 3-4: order tetap tersimpan lokal di Drift, ditandai `pending_sync`, dan otomatis terkirim ke Supabase begitu koneksi kembali.

## Skenario 2: Pelanggan Dine-in via Scan QR (`dine_in_qr`)
1. Pelanggan duduk di meja, scan QR code yang ditempel di meja.
2. QR berisi `qr_code_token` → Storefront resolve token ini ke `table_id` via tabel `tables`.
3. Pelanggan browse menu, pilih varian, submit order — order tersimpan dengan `source = dine_in_qr`, `table_id` terisi otomatis.
4. Order langsung muncul di POS & KDS sebagai "Dine-in — Meja 5" (realtime, tanpa refresh).
5. Kasir/barista konfirmasi & proses seperti biasa.
6. Pelanggan melihat status order berubah real-time di Storefront-nya (pending → confirmed → in_progress → ready).
7. Pembayaran bisa di awal (upfront, via payment gateway di Storefront) atau di akhir saat pelanggan ke kasir (`payment_timing = pending`).

## Skenario 3: Pelanggan Order Pickup/Delivery (`pickup` / `delivery`)
1. Pelanggan buka Storefront dari rumah/kantor (tanpa scan QR, tanpa `table_id`).
2. Pilih menu, pilih pickup (isi estimasi waktu ambil) atau delivery (isi alamat).
3. Bayar via payment gateway (upfront, karena tidak ada kontak fisik dulu dengan kasir).
4. Order muncul di POS dengan label sumber jelas, kasir konfirmasi ketersediaan & waktu.
5. Barista proses via KDS.
6. Pelanggan dapat notifikasi push (FCM) saat status berubah, terutama saat `ready`.

## Bagaimana Owner Melihat Semuanya
Owner buka Admin Dashboard (web) — semua order dari 3 sumber di atas masuk ke laporan yang sama:
- Grafik penjualan menggabungkan `pos_counter` + `dine_in_qr` + `pickup` + `delivery` tanpa perlu rekonsiliasi manual.
- Kolom `source` di tabel `orders` dipakai untuk breakdown "berapa % penjualan dari online vs walk-in".
- Saat stok bahan baku menipis (dihitung dari `recipes` yang terpakai di setiap `order_item`), dashboard menampilkan alert — ini berlaku untuk order dari sumber manapun karena semuanya lewat tabel `order_items` yang sama.

## Kenapa Desain Ini Scalable
- Semua 3 skenario order memakai tabel `orders`/`order_items` yang identik, hanya beda di kolom `source`, `table_id`, dan `payment_timing` — artinya KDS, laporan, dan logic inventory tidak perlu tahu order itu datang dari mana, cukup proses satu jalur.
- Kalau nanti buka cabang baru, tinggal insert row baru di `outlets` + assign staff & tables ke outlet itu — seluruh skema (menu, inventory, order) sudah punya kolom `outlet_id` sejak awal.

## Progres Fase 1 (Backend & Auth)
Semua fondasi keamanan (RLS) dan data awal telah sukses di-seed ke dalam Supabase. Saat ini, sistem auth (baik email maupun phone OTP) telah diarahkan, dan Outlet beserta stafnya telah terdaftar (contoh: owner@warunk.com, dll). Aplikasi siap memasuki Fase 2 (Pembuatan antarmuka POS lokal).
