# 08 - Testing Documentation

## 1. Strategi Pengujian
Setiap modul yang dikembangkan mulai Phase 1 hingga Phase 13 wajib memiliki pengujian terstruktur sebelum dinyatakan selesai.

### A. Backend Testing (Laravel PHPUnit / Pest)
1. **Unit Tests:**
   - Perhitungan keterlambatan penjemputan (> 17:00) pada `AttendanceService`.
   - Verifikasi signature SHA-512 webhook Midtrans pada `MidtransService`.
   - Validasi helper format response API.
2. **Feature / Integration Tests:**
   - **Authentication & RBAC:** Registrasi orang tua, login, logout, penolakan akses endpoint `head_caregiver` oleh role `parent` (`403 Forbidden`).
   - **Isolation / Ownership (IDOR Prevention):** Orang tua A tidak dapat melihat/mengubah data anak, dokumen KK/Akta, kondisi pribadi, media, tagihan, maupun laporan milik orang tua B (`403 Forbidden`).
   - **Child Registration:** Upload dokumen ke private storage, verifikasi `approved` membuat record `children`, verifikasi `rejected` mewajibkan alasan.
   - **Billing & Webhook:** Pembuatan transaksi, simulasi webhook valid (`settlement`) melunaskan tagihan, simulasi signature palsu ditolak (`401`/`403`).
   - **Development Report:** Orang tua tidak dapat melihat laporan berstatus `draft`.

### B. Mobile Testing (Flutter)
1. **Unit & Provider Tests:** AuthNotifier state transition, Riverpod state error/loading, validator form.
2. **Widget Tests:** Komponen inti Design System (`CurvedGreenHeader`, `BentoCard`, `FloatingPillNav`), halaman Login/Register, perbedaan menu dashboard antar role.
3. **End-to-End / Manual QA (Android Emulator / Device):**
   - Uji alur lengkap Orang Tua dan Kepala Pengasuh pada satu APK.
   - Uji pembayaran Midtrans Sandbox hingga callback webhook memperbarui status tagihan.

---

## 2. Log Hasil Pengujian
- **Phase 0:** Belum ada kode aplikasi/API yang dieksekusi (sesuai batasan Phase 0).
- **Phase 1:** `php artisan migrate:fresh --seed` berhasil mengeksekusi 16 migration dan 2 seeder (`UserSeeder`, `PackageSeeder`) pada MySQL `daycare_sahabat_sinar_alam`.
- **Phase 2:** `php artisan test` — **5 passed (12 assertions)** dalam `1.13s` (`ApiFoundationTest`: health check, 404 JSON envelope, `EnsureRole` RBAC, dan `EnsureActiveUser`).
- **Backend Auth & Role Management (Phase 4 Backend):** `php artisan test` — **10 passed (39 assertions)** dalam `1.10s` (`AuthApiTest`: register orang tua & anti-role-spoofing, duplikasi email, login, akun nonaktif, `/auth/me`, update profil/password, dan logout).
- **Backend Package & Child Registration (Phase 5 & 10a Backend):** `php artisan test` — **12 passed (68 assertions)** dalam `1.46s` (`PackageApiTest` & `ChildRegistrationApiTest`: CRUD paket + proteksi role, upload dokumen privat KK/Akta, IDOR check antarorang tua, tolak & kirim ulang pendaftaran, verifikasi setujui otomatis membuat data `children` + notifikasi in-app).
- **Backend Child, Parent & Attendance (Phase 6 & 7 Backend):** `php artisan test` — **14 passed (101 assertions)** dalam `1.73s` (`ChildParentApiTest` & `AttendanceApiTest`: isolasi data anak antarorang tua, proteksi field paket/status, manajemen orang tua oleh Kepala Pengasuh, check-in/check-out harian, evaluasi keterlambatan > 17:00 + notifikasi in-app).
- **Backend Activities, Conditions, Media & History (Phase 8 & 9 Backend):** `php artisan test` — **15 passed (132 assertions)** dalam `1.57s` (`ActivityConditionMediaHistoryApiTest`: aktivitas individu vs bersama, kondisi anak sarapan/BAB/susu/catatan pribadi, upload & stream media privat, dan rekap riwayat harian/mingguan/bulanan dengan isolasi antarorang tua).
- **Backend Billing & Midtrans Payment (Phase 10b Backend):** `php artisan test` — **16 passed (149 assertions)** dalam `2.21s` (`BillingAndMidtransApiTest`: pembuatan tagihan, IDOR check antarorang tua, pembuatan transaksi Snap Midtrans via `Http::fake()`, penolakan signature palsu `403`, dan pelunasan otomatis via webhook SHA-512 valid).
- **Backend KPSP Report, Notifications & Dashboard (Phase 11 & 12 Backend):** `php artisan test` — **17 passed (183 assertions)** dalam `2.04s` (`ReportNotificationDashboardApiTest`: draft & publish laporan KPSP, isolasi draft dari orang tua, broadcast & baca notifikasi, serta payload dashboard spesifik per role).
- **Phase 3 (Flutter Foundation & Design System):** `flutter test` — **3 passed** dalam `1s` (`widget_test.dart`: render Modern Soft welcome screen, redirect GoRouter berdasarkan role `parent` & `head_caregiver`, dan interaksi `FloatingPillNav`); `flutter analyze` bebas error/warning (hanya 10 info `deprecated_member_use` untuk `flutter/material.dart` di Flutter 3.50).
- **Phase 4 (Flutter Authentication & Role Management):** `flutter test` — **3 passed** dalam `2s` (`widget_test.dart`: validasi form Login & navigasi ke Register, redirect GoRouter berdasarkan role + tab Profil, dan `FloatingPillNav`).
- **Phase 5 (Flutter Child Registration & Verification):** `flutter test` — **5 passed** dalam `8s` (`widget_test.dart`: daftar pendaftaran & badge status serta validasi form pendaftaran anak).
- **Phase 6 & 7 (Flutter Child, Parent & Attendance):** `flutter test` — **7 passed** dalam `8s` (`widget_test.dart`: `ChildListScreen` dan `AttendanceScreen` dengan badge `Tepat Waktu` & `Terlambat 25m`).
- **Phase 8 & 9 (Flutter Activities, Conditions, Media & History):** `flutter test` — **9 passed** dalam `3s` (`widget_test.dart`: `DailyMonitoringHubScreen` tab Aktivitas/Kondisi dan `ChildHistoryScreen`).
