# Aplikasi E-Commerce (Flutter + Node.js API + SQLite)

Proyek ini terdiri dari 2 bagian:

```
ecommerce_app/
├── backend/       -> REST API (Node.js + Express + SQLite)
└── flutter_app/   -> Aplikasi mobile (Flutter)
```

Alur aplikasi: **Login/Register → Daftar Produk → Detail Produk → Keranjang → Checkout (alamat) → Pembayaran → Sukses → Riwayat Pesanan → Profil**.

---

## 1. Menjalankan Backend (API + Database)

Database menggunakan **SQLite** (file lokal `ecommerce.db`, otomatis dibuat & diisi data contoh saat pertama kali dijalankan — 10 produk, 4 kategori, 1 akun demo).

```bash
cd backend
npm install
cp .env.example .env
npm start
```

Server akan berjalan di `http://localhost:3000`. Cek dengan membuka `http://localhost:3000` di browser — akan muncul pesan sukses.

> **Troubleshooting instalasi**: paket `better-sqlite3` butuh kompilasi native saat `npm install`. Jika muncul error terkait `node-gyp`/`python`, pastikan sudah terinstall: Python 3, dan build tools (`build-essential` di Linux, Xcode Command Line Tools di Mac, atau "Desktop development with C++" di Windows/Visual Studio). Di kebanyakan komputer proses ini otomatis lancar karena npm mengunduh binary yang sudah dikompilasi (prebuilt).

**Akun demo:** `demo@example.com` / `password123`

### Daftar Endpoint API

| Method | Endpoint | Keterangan | Auth |
|---|---|---|---|
| POST | `/api/auth/register` | Daftar akun baru | - |
| POST | `/api/auth/login` | Login | - |
| GET  | `/api/auth/profile` | Lihat profil | ✅ |
| PUT  | `/api/auth/profile` | Update profil | ✅ |
| GET  | `/api/products` | Daftar produk (`?search=&category_id=`) | - |
| GET  | `/api/products/:id` | Detail produk | - |
| GET  | `/api/products/categories/all` | Daftar kategori | - |
| GET  | `/api/cart` | Isi keranjang | ✅ |
| POST | `/api/cart` | Tambah ke keranjang | ✅ |
| PUT  | `/api/cart/:cartItemId` | Ubah jumlah item | ✅ |
| DELETE | `/api/cart/:cartItemId` | Hapus 1 item | ✅ |
| DELETE | `/api/cart` | Kosongkan keranjang | ✅ |
| POST | `/api/orders/checkout` | Checkout & bayar (simulasi) | ✅ |
| GET  | `/api/orders` | Riwayat pesanan | ✅ |
| GET  | `/api/orders/:id` | Detail pesanan | ✅ |

Auth pakai JWT: kirim header `Authorization: Bearer <token>` (token didapat dari hasil login/register).

---

## 2. Menjalankan Aplikasi Flutter

```bash
cd flutter_app
flutter pub get
flutter run
```

### ⚠️ WAJIB: Sesuaikan alamat API

Buka `lib/config/api_config.dart` dan sesuaikan `baseUrl` dengan environment kamu:

- **Android Emulator** → `http://10.0.2.2:3000/api` (default, sudah di-set)
- **iOS Simulator / Chrome / Desktop** → `http://localhost:3000/api`
- **HP fisik** (pastikan 1 jaringan WiFi dengan komputer) → `http://<IP-komputer-kamu>:3000/api`, contoh `http://192.168.1.5:3000/api`

Cara cek IP komputer: `ipconfig` (Windows) atau `ifconfig`/`ip a` (Mac/Linux).

---

## Fitur yang Sudah Tersedia

- **Autentikasi**: Register, Login, Logout, session tersimpan otomatis (SharedPreferences + JWT)
- **Splash screen** yang otomatis mengarahkan ke Home jika sudah login
- **Daftar Produk**: grid produk, pencarian, filter kategori, pull-to-refresh
- **Detail Produk**: gambar, deskripsi, rating, stok, pilih jumlah
- **Keranjang Belanja**: tambah/kurang jumlah, hapus item, kalkulasi total otomatis, badge jumlah item
- **Checkout**: input/edit alamat pengiriman, ringkasan pesanan + ongkos kirim
- **Pembayaran**: pilih metode (Transfer Bank / E-Wallet / COD), simulasi proses bayar
- **Halaman Sukses** setelah pembayaran
- **Riwayat Pesanan**: daftar semua pesanan yang sudah dibuat beserta status & total
- **Profil**: lihat data akun & tombol logout
- **Bottom navigation** 4 tab: Belanja, Keranjang, Pesanan, Profil

## Tech Stack

- **Backend**: Node.js, Express, better-sqlite3 (database), bcryptjs (hash password), jsonwebtoken (autentikasi)
- **Frontend**: Flutter, Provider (state management), http (koneksi API), shared_preferences (simpan sesi login), cached_network_image, intl (format Rupiah)

## Pengembangan Lanjutan (Saran)

- Upload gambar produk oleh admin (perlu endpoint & UI admin terpisah)
- Integrasi payment gateway sungguhan (Midtrans/Xendit) untuk transaksi nyata
- Notifikasi push (Firebase Cloud Messaging) untuk update status pesanan
- Wishlist / produk favorit
- Ulasan & rating produk oleh pembeli
- Multi-alamat pengiriman tersimpan
- Panel admin (kelola produk, pesanan, stok) — bisa dibuat versi web terpisah
