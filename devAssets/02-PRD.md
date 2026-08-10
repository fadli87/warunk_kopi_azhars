# PRD — Warunk Kopi Azhars (POS, Admin Dashboard, Store Front)

## 1. Latar Belakang & Tujuan
Membangun sistem terintegrasi untuk 1 outlet **Warunk Kopi Azhars** yang menghubungkan tiga sisi operasional: kasir (POS), pemilik/manajer (Admin Dashboard), dan pelanggan (Store Front). Tujuan utama: satu sumber data (Supabase) yang real-time tersinkron di ketiga aplikasi, sehingga tidak ada input ganda dan owner punya visibilitas penuh atas penjualan & stok.

## 2. Target Pengguna
| Peran | Aplikasi | Kebutuhan Utama |
|---|---|---|
| Kasir/Barista | POS | Input order secepat mungkin, terima order dari Storefront, kelola shift |
| Owner/Manager | Admin Dashboard | Laporan penjualan, kelola menu & stok, kelola staf |
| Pelanggan | Store Front | Order mandiri (dine-in QR / pickup / delivery), lihat status order |

## 3. Alur Order (3 Jalur)
1. **POS Counter** — pelanggan pesan langsung ke kasir; kasir input manual di POS; bayar di depan (`upfront`).
2. **Dine-in QR** — pelanggan scan QR di meja → buka Storefront (web/app) → order dikirim ke POS & KDS dengan `table_id`; bisa bayar di awal atau di akhir (`pending`).
3. **Pickup/Delivery** — pelanggan order dari Storefront tanpa datang ke outlet; muncul di POS dengan estimasi waktu; untuk delivery, ada info kurir/alamat.

Ketiganya masuk ke tabel `orders` yang sama, dibedakan lewat kolom `source`, dan semuanya tampil di Kitchen Display / antrian barista dalam satu daftar.

## 4. Fitur per Modul

### 4.1 POS
- Grid menu dengan kategori & varian (size, gula, susu, topping)
- Mode "New Order" sebagai layar default (target <15 detik/transaksi)
- Terima & konfirmasi order masuk dari Storefront (dine-in/pickup/delivery)
- Split bill, void item (dengan approval PIN manager)
- Pembayaran: cash, QRIS, kartu, e-wallet (via payment gateway)
- Cetak struk (thermal printer Bluetooth)
- **Offline-first**: order tetap bisa diproses saat internet putus, sync otomatis saat online kembali
- Shift management: buka/tutup kasir, rekonsiliasi cash
- Kitchen Display System (KDS) sederhana untuk barista

### 4.2 Admin/Owner Dashboard
- Laporan penjualan (harian/mingguan/bulanan), produk terlaris, jam ramai
- Manajemen menu & harga (real-time sync ke POS & Storefront)
- Manajemen inventory: stok bahan baku, resep per menu, alert stok menipis
- Manajemen staf & role (owner/manager/cashier/barista)
- Manajemen promosi/diskon
- Export laporan (PDF/Excel)

### 4.3 Store Front
- Browse menu dengan foto & kustomisasi varian
- Scan QR meja → auto-terisi `table_id` → order dine-in
- Order pickup/delivery dengan estimasi waktu
- Lihat status order real-time (pending → confirmed → in_progress → ready → completed)
- Loyalty points & histori order
- Pembayaran online (payment gateway) atau bayar di kasir (untuk dine-in)

## 5. Kebutuhan Non-Fungsional
- **Realtime sync** antar 3 app maksimal ~1-2 detik delay (via Supabase Realtime)
- **Offline resilience** di POS — prioritas tinggi, tidak boleh downtime saat internet mati
- **Role-based security** di level database (RLS), bukan hanya di UI
- Skema database siap untuk ekspansi multi-outlet tanpa migrasi besar (`outlet_id` di semua tabel utama)
- Waktu load menu di Storefront < 2 detik

## 6. Di Luar Cakupan (Fase Awal)
- Multi-outlet aktif (skema sudah siap, tapi UI multi-outlet belum dibangun)
- Integrasi akuntansi/ERP eksternal
- Aplikasi kurir internal (delivery pakai kurir eksternal/self-fleet manual dulu)
- Program membership tier berjenjang (loyalty masih flat point)

## 7. Metrik Keberhasilan
- Waktu transaksi POS rata-rata < 15 detik
- Zero data loss saat POS offline → online sync
- Order dari Storefront muncul di POS dalam < 2 detik
- Owner bisa lihat laporan penjualan hari ini tanpa perlu tanya kasir manual
