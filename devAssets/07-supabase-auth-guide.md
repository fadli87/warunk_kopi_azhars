# Panduan Konfigurasi Supabase Auth

Karena pengaturan autentikasi tidak bisa dilakukan sepenuhnya via script SQL lokal, Anda perlu mengatur beberapa hal secara manual di Dashboard Supabase. Ikuti langkah-langkah di bawah ini:

## 1. Konfigurasi Email & Password (Untuk Staff)
Secara default, Email Auth biasanya sudah aktif, tetapi kita perlu mematikan konfirmasi email agar saat testing kita bisa langsung login tanpa perlu verifikasi email sungguhan.

1. Buka [Supabase Dashboard](https://supabase.com/dashboard).
2. Pilih project **Warunk Kopi Azhars**.
3. Buka menu **Authentication** -> **Providers** (di panel kiri).
4. Klik pada provider **Email**.
5. Pastikan tombol toggle **Enable Email provider** dalam keadaan menyala (hijau).
6. Matikan toggle **Confirm email** (warna abu-abu) agar user baru tidak perlu mengklik tautan verifikasi email.
7. Klik **Save**.

## 2. Konfigurasi Phone / OTP (Untuk Customer)
Untuk customer, kita menggunakan metode login nomor HP dan OTP.

1. Masih di halaman **Authentication** -> **Providers**.
2. Klik pada provider **Phone**.
3. Nyalakan toggle **Enable Phone provider**.
4. Di bagian "SMS Provider", Anda akan membutuhkan layanan pihak ketiga (misalnya **Twilio**, **MessageBird**, atau **Vonage**). 
   - *Catatan: Jika saat ini Anda belum memiliki akun Twilio, Anda bisa membiarkannya mati sementara waktu (saat testing awal) dan menggunakan Email saja, atau Anda bisa mengatur [Twilio Test Credentials](https://supabase.com/docs/guides/auth/phone-login/twilio).*
5. Jika Anda menggunakan Twilio:
   - Pilih **Twilio** dari dropdown.
   - Masukkan **Twilio Account SID**, **Auth Token**, dan **Message Service SID**.
6. Klik **Save**.

> **Tips Testing:** Jika Anda belum ingin repot mengatur Twilio sekarang, untuk tahap development/Fase 1 ini, tidak apa-apa jika konfigurasi Phone belum sempurna. Anda bisa menggunakan akun *Staff* (Email) untuk menguji sebagian besar alur aplikasi. 

## Langkah Selanjutnya
Setelah melakukan dua konfigurasi di atas, silakan lanjutkan dengan mengeksekusi script **`06-seed-data.sql`** di menu **SQL Editor** Supabase. Script tersebut akan memasukkan data outlet, meja, menu, dan akun dummy staff yang bisa Anda gunakan untuk mencoba login.
