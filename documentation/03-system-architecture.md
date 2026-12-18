# 03 - System Architecture

## 1. Arsitektur Umum Sistem
Sistem Informasi Daycare Sahabat Sinar Alam menggunakan arsitektur **Client-Server berbasis RESTful API** dengan satu aplikasi mobile Android untuk kedua role pengguna.

```text
+-----------------------------------+
|      Flutter Android App          |
|  (Single Codebase - 2 Roles)      |
|  - Riverpod (State Management)    |
|  - GoRouter (Role-based Routing)  |
|  - Dio (HTTP Client + Token)      |
|  - Flutter Secure Storage         |
+-----------------+-----------------+
                  | HTTPS / REST API (/api/v1)
                  v
+-----------------------------------+
|        Laravel REST API           |
|  - Laravel Sanctum (Auth)         |
|  - RBAC Middleware & Policies     |
|  - FormRequest Validation         |
|  - Service Layer (Business Logic) |
|  - Eloquent ORM & API Resources   |
+--------+----------------+---------+
         |                |
         v                v
+----------------+  +------------------+
| MySQL Database |  | Midtrans Gateway |
| (Centralized)  |  | (Snap & Webhook) |
+----------------+  +------------------+
```

> **Catatan Arsitektur:** Tidak ada website, dashboard web, atau frontend Laravel Blade. Seluruh interaksi pengguna terjadi melalui aplikasi Android Flutter.

---

## 2. Pembagian Tanggung Jawab

### A. Flutter Android Application
- Menampilkan antarmuka pengguna (UI/UX) sesuai role (`parent` vs `head_caregiver`).
- Mengelola navigasi dan route guard menggunakan **GoRouter**.
- Mengelola state autentikasi, state role, form, loading, dan error menggunakan **Riverpod**.
- Melakukan validasi input awal di sisi klien sebelum dikirim ke API.
- Berkomunikasi dengan backend menggunakan **Dio** (dilengkapi interceptor Bearer token dan error handling).
- Menyimpan token autentikasi secara terenkripsi menggunakan **Flutter Secure Storage** (bukan `SharedPreferences`).
- **Dilarang** menyimpan business logic krusial, perhitungan tagihan final, atau Midtrans Server Key di aplikasi Flutter.

### B. Laravel Backend REST API
- Mengelola autentikasi token melalui **Laravel Sanctum**.
- Menegakkan **Role-Based Access Control (RBAC)** dan kepemilikan data (Policy) di setiap endpoint.
- Menjalankan seluruh validasi input melalui **Form Request Validation**.
- Mengisolasi logika bisnis (verifikasi pendaftaran, evaluasi keterlambatan pukul 17.00, pembuatan tagihan, transaksi Midtrans, verifikasi webhook) di **Service Layer**.
- Mengelola database transaction (`DB::transaction`) untuk menjaga konsistensi data.
- Mengelola penyimpanan file privat (KK, Akta Kelahiran, foto/video anak) serta penyajian file terotorisasi.

### C. MySQL Database
- Penyimpanan terpusat seluruh data transaksional dan master.
- Menjaga integritas referensial dengan foreign key, constraint, dan indexing.

### D. Midtrans Payment Gateway
- Terintegrasi **hanya** melalui Laravel Backend (mode Sandbox pada tahap development).
- Backend meminta Snap Token / Payment URL ke Midtrans dan mengirimkannya ke Flutter.
- Midtrans mengirimkan notifikasi status pembayaran ke endpoint webhook Laravel.
- Laravel memverifikasi `signature_key` sebelum mengubah status pembayaran dan tagihan.

---

## 3. Struktur Backend Laravel (Rekomendasi)
```text
backend/ (Laravel)
├── app/
│   ├── Http/
│   │   ├── Controllers/Api/V1/
│   │   ├── Middleware/        # RoleMiddleware, EnsureActiveUser, dll.
│   │   ├── Requests/          # FormRequest per modul
│   │   └── Resources/         # API Resource response formatter
│   ├── Models/
│   ├── Policies/              # ChildPolicy, InvoicePolicy, MediaPolicy, dll.
│   ├── Services/              # AuthService, AttendanceService, BillingService, MidtransService, dll.
│   └── Traits/                # ApiResponse trait
├── database/
│   ├── migrations/
│   └── seeders/
├── routes/
│   └── api.php                # Prefix /api/v1
└── tests/
    ├── Feature/
    └── Unit/
```

---

## 4. Struktur Aplikasi Flutter (Feature-Based Architecture)
```text
mobile/ (Flutter)
└── lib/
    ├── main.dart
    ├── app.dart
    ├── core/
    │   ├── config/            # Environment config (API base URL)
    │   ├── constants/         # App strings, API endpoints, roles
    │   ├── errors/            # Failure & exception mapping
    │   ├── network/           # Dio client, AuthInterceptor, ErrorInterceptor
    │   ├── storage/           # SecureStorageService
    │   ├── theme/             # AppColors, AppTypography, AppTheme (Modern Soft)
    │   └── utils/             # Date formatter, validators, helpers
    ├── routing/
    │   ├── app_router.dart    # GoRouter configuration
    │   └── route_guards.dart  # Auth & role redirect logic
    ├── shared/
    │   └── widgets/           # CurvedGreenHeader, BentoCard, FloatingPillNav, StatusBadge
    └── features/
        ├── auth/
        │   ├── data/          # Models & Repositories
        │   ├── providers/     # AuthNotifier, AuthState
        │   └── presentation/  # LoginScreen, RegisterScreen, ProfileScreen
        ├── dashboard/
        ├── registration/
        ├── children/
        ├── packages/
        ├── attendance/
        ├── activities/
        ├── conditions/
        ├── media/
        ├── history/
        ├── billing/
        ├── payment/
        ├── reports/
        └── notifications/
```

---

## 5. Strategi State, Navigasi, & Keamanan Klien
1. **Authentication State:** Dikelola oleh `authProvider` (Riverpod `AsyncNotifier` / `StateNotifier`). Saat app dibuka, token dibaca dari `FlutterSecureStorage` dan divalidasi ke `/api/v1/auth/me`.
2. **Role-Based Navigation:** GoRouter membaca `authState` (unauthenticated, `parent`, `head_caregiver`). Pengguna diarahkan ke shell/dashboard sesuai role dan dicegah mengakses route role lain.
3. **API Integration:** Dio interceptor menyisipkan header `Authorization: Bearer <token>` dan `Accept: application/json`, serta menangani `401 Unauthorized` dengan membersihkan token dan mengarahkan ke halaman Login.
4. **Loading & Error State:** Setiap async provider mengekspos state `loading`, `data`, dan `error` agar UI dapat menampilkan skeleton/spinner dan pesan error yang ramah pengguna.
