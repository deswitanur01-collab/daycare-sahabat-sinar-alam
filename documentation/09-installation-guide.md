# 09 - Installation Guide (Persiapan Lingkungan)

> **Status Repository Saat Ini (Phase 0):** Project Laravel dan Flutter belum diinisialisasi. Panduan ini mencatat hasil inspeksi lingkungan lokal dan langkah persiapan untuk Phase 1–3.

---

## 1. Hasil Inspeksi Lingkungan Lokal
Pemeriksaan pada `c:\xampp\htdocs\Daycare` menghasilkan temuan berikut:
- **PHP:** `8.2.12` (`C:\xampp\php\php.exe`) — **Tersedia**
- **Composer:** `2.8.12` — **Tersedia**
- **MySQL / MariaDB:** `10.4.32-MariaDB` (`C:\xampp\mysql\bin\mysql.exe`) — **Tersedia**
- **Flutter SDK:** **Belum terdeteksi di PATH** (`flutter` command not found). Perlu instalasi atau penambahan PATH sebelum memulai Phase 3.

---

## 2. Struktur Folder Target Repository
```text
c:\xampp\htdocs\Daycare\
├── documentation/          # Dokumentasi proyek (dibuat pada Phase 0)
├── backend/                # Project Laravel REST API (Phase 1+)
├── mobile/                 # Project Flutter Android (Phase 3+)
└── writing-block.md        # Master Development Plan awal
```

---

## 3. Rencana Setup Backend (Phase 1–2)
1. Inisialisasi Laravel di folder `backend/`:
   ```powershell
   composer create-project laravel/laravel backend
   ```
2. Konfigurasi `.env` (Database MySQL, Sanctum, Midtrans Sandbox Keys):
   - `DB_CONNECTION=mysql`
   - `DB_DATABASE=daycare_sahabat_sinar_alam`
   - `MIDTRANS_SERVER_KEY=...`
   - `MIDTRANS_CLIENT_KEY=...`
   - `MIDTRANS_IS_PRODUCTION=false`
3. Jalankan migration & seeder setelah rancangan database disetujui.

---

## 4. Rencana Setup Mobile (Phase 3)
1. Pastikan Flutter SDK & Android SDK terpasang dan `flutter doctor` bersih.
2. Inisialisasi Flutter di folder `mobile/`:
   ```powershell
   flutter create mobile --org com.sahabatsinaralam.daycare
   ```
3. Tambahkan dependensi inti: `flutter_riverpod`, `go_router`, `dio`, `flutter_secure_storage`, dll.
4. Konfigurasi base URL API mengarah ke Laravel lokal/staging melalui environment config.
