# 10 - Progress Tracking

## Status Keseluruhan Proyek
**Fase Aktif:** Phase 12 — Notification & Dashboard Integration (Selesai)

| Phase | Nama Fase | Status | Catatan |
|---|---|---|---|
| **Phase 0** | Project Analysis & Preparation | **Completed & Validated** | Seluruh dokumen PPT & 4 file `.drawio` sudah dianalisis dan diselaraskan |
| **Phase 1** | Database Design & Migration | **Completed** | Laravel 12 + Sanctum terpasang di `backend/`; 16 migration & 2 seeder berhasil dijalankan di MySQL |
| **Phase 2** | Laravel Backend Foundation | **Completed** | 13 Eloquent Models, `ApiResponse` trait, `EnsureRole` & `EnsureActiveUser` middleware, JSON exception handler, `/api/v1/health`, dan 5 PHPUnit test lulus |
| Phase 3 | Flutter Project Foundation & Design System | **Completed** | Flutter Android di `mobile/` (Riverpod 3.5, GoRouter 18.1, Dio 5.11, SecureStorage 11.2, tema Modern Soft, shared widgets, 3 widget tests passed) |
| Phase 4 | Authentication & Role Management | **Completed (Backend + Flutter)** | API `/api/v1/auth/*`, `/api/v1/profile` + Login, Register, Profile, & Role-Based Shell (`ParentShellScreen` & `CaregiverShellScreen`) selesai |
| Phase 5 | Child Registration & Verification | **Completed (Backend + Flutter)** | API `/api/v1/registrations/*` + `RegistrationListScreen`, `RegistrationFormScreen` (`file_picker`), & `RegistrationDetailScreen` (verifikasi & kirim ulang) selesai |
| Phase 6 | Child & Parent Management | **Completed (Backend + Flutter)** | API `/api/v1/children/*`, `/api/v1/parents/*` + `ChildListScreen`, `ChildDetailScreen`, `ParentListScreen` selesai |
| Phase 7 | Attendance Management | **Completed (Backend + Flutter)** | API `/api/v1/attendances/*` + `AttendanceScreen` (catat masuk, catat jemput, status terlambat > 17:00) selesai |
| Phase 8 | Daily Activities & Media Management | **Completed (Backend + Flutter)** | API + `DailyMonitoringHubScreen` (Aktivitas, Kondisi sarapan/BAB/susu, Galeri Media) selesai |
| Phase 9 | History & Monitoring | **Completed (Backend + Flutter)** | API `/api/v1/children/{id}/history` + `ChildHistoryScreen` (filter Harian/Mingguan/Bulanan) selesai |
| Phase 10 | Package, Billing & Midtrans Payment | **Completed (Backend + Flutter)** | Endpoint `/api/v1/packages/*`, `/api/v1/invoices/*` (termasuk `remind` & `send-reminders` + Artisan `billing:send-due-reminders`), `/api/v1/payments/*`, `MidtransService`, webhook SHA-512 + Flutter `PackageManagementScreen`, `BillingListScreen`, `InvoiceDetailScreen` (Midtrans Sandbox `url_launcher`), & tests lulus |
| Phase 11 | Child Development Report | **Completed (Backend + Flutter)** | Endpoint `/api/v1/reports/*` (KPSP) + Flutter `ReportListScreen`, `ReportDetailScreen`, & `ReportFormScreen` (4 aspek KPSP, kesimpulan, saran, draft & publish) + widget tests lulus |
| Phase 12 | Notification & Dashboard Integration | **Completed (Backend + Flutter)** | Endpoint `/api/v1/notifications/*` & `/api/v1/dashboard` + Flutter `NotificationScreen` (mark read, read-all, broadcast pengumuman) & live dashboard terintegrasi di `ParentShellScreen` & `CaregiverShellScreen` + widget tests lulus |
| Phase 13 | Testing, Security & Deployment | Pending | - |

---

## Deliverable Phase 0
- [x] Inspeksi kondisi repository (`writing-block.md` ditemukan; belum ada Laravel/Flutter/dokumen referensi `.drawio`/`.ppt`).
- [x] Inspeksi environment lokal (PHP 8.2.12, Composer 2.8.12, MariaDB 10.4.32 tersedia; Flutter CLI belum ada di PATH).
- [x] Pembuatan 11 file dokumentasi di `documentation/`.
- [ ] Review & persetujuan pengguna sebelum masuk ke Phase 1.
