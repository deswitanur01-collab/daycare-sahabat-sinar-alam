# 04 - Database Design (Diselaraskan dengan ClassDiagram.drawio & PPT)

> **Catatan:** Rancangan database di bawah ini telah diselaraskan dengan `ClassDiagram.drawio` (12 kelas entitas), lampiran form KPSP pada PPT, serta keputusan pengguna (tanpa `consent_media`, keterlambatan > 17:00 hanya log/notifikasi, notifikasi in-app database). Siap untuk pembuatan migration di Phase 1.

---

## 1. Ringkasan Entitas & Relasi Utama
- `users` (1) ──── (1) `parent_profiles` (opsional/khusus role `parent`)
- `users` (1) ──── (N) `children` (melalui `parent_id` -> `users.id`)
- `packages` (1) ──── (N) `child_registrations` & `children` & `invoices`
- `users` (1) ──── (N) `child_registrations` (pengaju & verifikator)
- `children` (1) ──── (N) `attendances`
- `children` (1) ──── (N) `daily_activities` (opsional `child_id` nullable untuk aktivitas bersama, atau tabel pivot `activity_child`)
- `children` (1) ──── (N) `child_conditions`
- `children` (1) ──── (N) `media_files` (dapat terhubung ke `daily_activities`)
- `children` (1) ──── (N) `invoices`
- `invoices` (1) ──── (N) `payments`
- `children` (1) ──── (N) `development_reports`
- `users` (1) ──── (N) `notifications`

---

## 2. Daftar Tabel & Spesifikasi Kolom

### 1. `users`
Menyimpan akun pengguna (Orang Tua dan Kepala Pengasuh).
| Kolom | Tipe Data | Constraint / Index | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | PK, AI | ID pengguna |
| `name` | `VARCHAR(150)` | NOT NULL | Nama lengkap |
| `email` | `VARCHAR(150)` | UNIQUE, NOT NULL | Email login |
| `phone` | `VARCHAR(25)` | NOT NULL, INDEX | Nomor HP / WhatsApp |
| `password` | `VARCHAR(255)` | NOT NULL | Hash password |
| `role` | `ENUM('parent','head_caregiver')` | NOT NULL, INDEX | Role akses |
| `avatar_path` | `VARCHAR(255)` | NULL | Path foto profil |
| `is_active` | `BOOLEAN` | DEFAULT `true` | Status aktif akun |
| `email_verified_at` | `TIMESTAMP` | NULL | Waktu verifikasi email |
| `created_at`, `updated_at` | `TIMESTAMP` | NULL | Timestamps |

### 2. `parent_profiles` (Tabel Pendukung Orang Tua/Wali)
Menyimpan detail informasi orang tua/wali tambahan agar tabel `users` tetap ringkas.
| Kolom | Tipe Data | Constraint / Index | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | PK, AI | ID profil |
| `user_id` | `BIGINT UNSIGNED` | FK -> `users.id` (UNIQUE, CASCADE) | Pemilik profil |
| `nik` | `VARCHAR(30)` | NULL | Nomor Induk Kependudukan |
| `address` | `TEXT` | NULL | Alamat tempat tinggal |
| `occupation` | `VARCHAR(100)` | NULL | Pekerjaan |
| `emergency_contact_name` | `VARCHAR(150)` | NULL | Nama kontak darurat |
| `emergency_contact_phone` | `VARCHAR(25)` | NULL | Nomor kontak darurat |
| `created_at`, `updated_at` | `TIMESTAMP` | NULL | Timestamps |

### 3. `packages`
Menyimpan paket layanan penitipan anak dan tarif sesuai kelompok usia (`ClassDiagram.drawio`: `Paket`).
| Kolom | Tipe Data | Constraint / Index | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | PK, AI | ID paket |
| `name` | `VARCHAR(120)` | NOT NULL | Nama paket (misal: Full Day, Half Day) |
| `age_group` | `VARCHAR(80)` | NOT NULL | Kelompok usia (misal: 1-2 tahun, 3-5 tahun) |
| `description` | `TEXT` | NULL | Deskripsi fasilitas/layanan |
| `duration_type` | `ENUM('daily','weekly','monthly')` | NOT NULL | Periode paket |
| `price` | `DECIMAL(12,2)` | NOT NULL | Tarif paket |
| `is_active` | `BOOLEAN` | DEFAULT `true`, INDEX | Status paket |
| `created_at`, `updated_at` | `TIMESTAMP` | NULL | Timestamps |

### 4. `child_registrations`
Menyimpan pengajuan pendaftaran anak beserta dokumen persyaratan dan status verifikasi.
| Kolom | Tipe Data | Constraint / Index | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | PK, AI | ID pendaftaran |
| `parent_id` | `BIGINT UNSIGNED` | FK -> `users.id` (CASCADE), INDEX | Orang tua pengaju |
| `package_id` | `BIGINT UNSIGNED` | FK -> `packages.id` (RESTRICT) | Paket yang dipilih |
| `child_name` | `VARCHAR(150)` | NOT NULL | Nama lengkap anak |
| `nickname` | `VARCHAR(80)` | NULL | Nama panggilan |
| `gender` | `ENUM('L','P')` | NOT NULL | Jenis kelamin |
| `birth_place` | `VARCHAR(100)` | NULL | Tempat lahir |
| `birth_date` | `DATE` | NOT NULL | Tanggal lahir |
| `allergies` | `TEXT` | NULL | Riwayat alergi |
| `special_notes` | `TEXT` | NULL | Catatan medis/khusus |
| `kk_document_path` | `VARCHAR(255)` | NOT NULL | Path private storage KK |
| `birth_certificate_path` | `VARCHAR(255)` | NOT NULL | Path private storage Akta |
| `status` | `ENUM('pending','approved','rejected')` | DEFAULT `'pending'`, INDEX | Status verifikasi |
| `rejection_reason` | `TEXT` | NULL | Alasan jika ditolak |
| `verified_by` | `BIGINT UNSIGNED` | FK -> `users.id` (SET NULL), NULL | Kepala pengasuh verifikator |
| `verified_at` | `TIMESTAMP` | NULL | Waktu verifikasi |
| `created_at`, `updated_at` | `TIMESTAMP` | NULL | Timestamps |

### 5. `children`
Menyimpan data anak yang telah terverifikasi dan aktif terdaftar.
| Kolom | Tipe Data | Constraint / Index | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | PK, AI | ID anak |
| `parent_id` | `BIGINT UNSIGNED` | FK -> `users.id` (CASCADE), INDEX | Orang tua pemilik |
| `registration_id` | `BIGINT UNSIGNED` | FK -> `child_registrations.id` (SET NULL), NULL | Asal pendaftaran |
| `package_id` | `BIGINT UNSIGNED` | FK -> `packages.id` (RESTRICT) | Paket aktif |
| `full_name` | `VARCHAR(150)` | NOT NULL | Nama lengkap |
| `nickname` | `VARCHAR(80)` | NULL | Nama panggilan |
| `gender` | `ENUM('L','P')` | NOT NULL | Jenis kelamin |
| `birth_place` | `VARCHAR(100)` | NULL | Tempat lahir |
| `birth_date` | `DATE` | NOT NULL | Tanggal lahir |
| `allergies` | `TEXT` | NULL | Alergi |
| `special_notes` | `TEXT` | NULL | Catatan khusus |
| `photo_path` | `VARCHAR(255)` | NULL | Foto profil anak (private) |
| `status` | `ENUM('active','inactive','graduated')` | DEFAULT `'active'`, INDEX | Status kepesertaan |
| `created_at`, `updated_at` | `TIMESTAMP` | NULL | Timestamps |

### 6. `attendances`
Mencatat jam masuk dan jam jemput harian anak (batas jemput 17:00).
| Kolom | Tipe Data | Constraint / Index | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | PK, AI | ID kehadiran |
| `child_id` | `BIGINT UNSIGNED` | FK -> `children.id` (CASCADE) | Anak |
| `attendance_date` | `DATE` | NOT NULL | Tanggal kehadiran |
| `check_in_at` | `DATETIME` | NOT NULL | Jam masuk |
| `check_out_at` | `DATETIME` | NULL | Jam jemput |
| `is_late_pickup` | `BOOLEAN` | DEFAULT `false` | True jika > 17:00 |
| `late_minutes` | `INT UNSIGNED` | DEFAULT `0` | Menit keterlambatan |
| `picked_up_by` | `VARCHAR(150)` | NULL | Nama penjemput |
| `notes` | `TEXT` | NULL | Catatan pengasuh |
| `recorded_by` | `BIGINT UNSIGNED` | FK -> `users.id` (RESTRICT) | Pengasuh pencatat |
| `created_at`, `updated_at` | `TIMESTAMP` | NULL | Timestamps |
| *Index* | `UNIQUE(child_id, attendance_date)` | | Mencegah duplikasi presensi harian |

### 7. `daily_activities`
Mencatat aktivitas harian anak (individu maupun bersama).
| Kolom | Tipe Data | Constraint / Index | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | PK, AI | ID aktivitas |
| `child_id` | `BIGINT UNSIGNED` | FK -> `children.id` (CASCADE), NULL, INDEX | NULL jika aktivitas bersama seluruh anak |
| `activity_date` | `DATE` | NOT NULL, INDEX | Tanggal aktivitas |
| `activity_time` | `TIME` | NOT NULL | Jam aktivitas |
| `category` | `VARCHAR(60)` | NOT NULL | Kategori (makan, tidur, bermain, belajar, dll.) |
| `title` | `VARCHAR(150)` | NOT NULL | Judul aktivitas |
| `description` | `TEXT` | NULL | Detail aktivitas |
| `is_shared` | `BOOLEAN` | DEFAULT `false` | Aktivitas bersama |
| `created_by` | `BIGINT UNSIGNED` | FK -> `users.id` (RESTRICT) | Pencatat |
| `created_at`, `updated_at` | `TIMESTAMP` | NULL | Timestamps |

### 8. `child_conditions`
Mencatat kondisi spesifik per anak: sarapan, buang air besar (BAB), minum susu, serta catatan khusus pribadi. Kolom `mood` dan `temperature` dihapus (migration `2026_12_06_090000`) agar sesuai Batasan Masalah proposal.
| Kolom | Tipe Data | Constraint / Index | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | PK, AI | ID kondisi |
| `child_id` | `BIGINT UNSIGNED` | FK -> `children.id` (CASCADE), INDEX | Anak |
| `recorded_date` | `DATE` | NOT NULL, INDEX | Tanggal pencatatan |
| `breakfast` | `VARCHAR(120)` | NULL | Catatan sarapan anak |
| `bowel_movement` | `VARCHAR(120)` | NULL | Catatan buang air besar (BAB) |
| `milk_intake` | `VARCHAR(120)` | NULL | Catatan minum susu |
| `health_status` | `VARCHAR(100)` | NOT NULL | Kondisi umum |
| `private_notes` | `TEXT` | NULL | Catatan kondisi khusus (pribadi) |
| `recorded_by` | `BIGINT UNSIGNED` | FK -> `users.id` (RESTRICT) | Pengasuh pencatat |
| `created_at`, `updated_at` | `TIMESTAMP` | NULL | Timestamps |

### 9. `media_files`
Menyimpan metadata foto dan video kegiatan anak (file fisik di private storage).
| Kolom | Tipe Data | Constraint / Index | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | PK, AI | ID media |
| `child_id` | `BIGINT UNSIGNED` | FK -> `children.id` (CASCADE), NULL, INDEX | Anak terkait |
| `activity_id` | `BIGINT UNSIGNED` | FK -> `daily_activities.id` (SET NULL), NULL | Aktivitas terkait |
| `media_type` | `ENUM('image','video')` | NOT NULL | Tipe media |
| `file_path` | `VARCHAR(255)` | NOT NULL | Path di private storage |
| `mime_type` | `VARCHAR(100)` | NOT NULL | MIME type |
| `file_size` | `BIGINT UNSIGNED` | NOT NULL | Ukuran file (bytes) |
| `caption` | `TEXT` | NULL | Keterangan |
| `captured_date` | `DATE` | NOT NULL, INDEX | Tanggal dokumentasi |
| `uploaded_by` | `BIGINT UNSIGNED` | FK -> `users.id` (RESTRICT) | Pengunggah |
| `created_at`, `updated_at` | `TIMESTAMP` | NULL | Timestamps |

### 10. `invoices`
Menyimpan tagihan layanan daycare.
| Kolom | Tipe Data | Constraint / Index | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | PK, AI | ID tagihan |
| `invoice_number` | `VARCHAR(50)` | UNIQUE, NOT NULL | Nomor tagihan unik |
| `child_id` | `BIGINT UNSIGNED` | FK -> `children.id` (CASCADE), INDEX | Anak |
| `parent_id` | `BIGINT UNSIGNED` | FK -> `users.id` (CASCADE), INDEX | Orang tua tertagih |
| `package_id` | `BIGINT UNSIGNED` | FK -> `packages.id` (RESTRICT), NULL | Paket acuan |
| `billing_period` | `VARCHAR(30)` | NOT NULL | Periode (misal `2026-12`) |
| `title` | `VARCHAR(150)` | NOT NULL | Judul tagihan |
| `amount` | `DECIMAL(12,2)` | NOT NULL | Nominal tagihan |
| `due_date` | `DATE` | NOT NULL, INDEX | Jatuh tempo |
| `status` | `ENUM('unpaid','pending','paid','expired','cancelled')` | DEFAULT `'unpaid'`, INDEX | Status tagihan |
| `notes` | `TEXT` | NULL | Catatan tambahan |
| `created_by` | `BIGINT UNSIGNED` | FK -> `users.id` (RESTRICT) | Pembuat tagihan |
| `created_at`, `updated_at` | `TIMESTAMP` | NULL | Timestamps |

### 11. `payments`
Menyimpan riwayat transaksi pembayaran Midtrans.
| Kolom | Tipe Data | Constraint / Index | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | PK, AI | ID pembayaran |
| `invoice_id` | `BIGINT UNSIGNED` | FK -> `invoices.id` (CASCADE), INDEX | Tagihan terkait |
| `order_id` | `VARCHAR(100)` | UNIQUE, NOT NULL | Order ID unik untuk Midtrans |
| `snap_token` | `VARCHAR(255)` | NULL | Snap token Midtrans |
| `payment_url` | `VARCHAR(255)` | NULL | Redirect URL Midtrans |
| `payment_type` | `VARCHAR(50)` | NULL | Metode bayar (qris, bank_transfer, dll.) |
| `gross_amount` | `DECIMAL(12,2)` | NOT NULL | Nominal transaksi |
| `transaction_status` | `VARCHAR(50)` | DEFAULT `'pending'`, INDEX | Status Midtrans (`pending`, `settlement`, `capture`, `expire`, `cancel`, `deny`) |
| `transaction_id` | `VARCHAR(100)` | NULL | Transaction ID dari Midtrans |
| `paid_at` | `TIMESTAMP` | NULL | Waktu pelunasan |
| `raw_payload` | `JSON` | NULL | Payload webhook terakhir untuk audit |
| `created_at`, `updated_at` | `TIMESTAMP` | NULL | Timestamps |

### 12. `development_reports`
Menyimpan laporan perkembangan anak per semester sesuai form KPSP Sahabat Sinar Alam (`ClassDiagram.drawio`: `LaporanPerkembangan`).
| Kolom | Tipe Data | Constraint / Index | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | PK, AI | ID laporan |
| `child_id` | `BIGINT UNSIGNED` | FK -> `children.id` (CASCADE), INDEX | Anak |
| `semester` | `ENUM('ganjil','genap')` | NOT NULL | Semester |
| `academic_year` | `VARCHAR(20)` | NOT NULL | Tahun ajaran (misal `2026/2027`) |
| `age_in_months` | `INT UNSIGNED` | NULL | Umur anak dalam bulan saat penilaian |
| `fine_motor_notes` | `TEXT` | NULL | Motorik halus |
| `gross_motor_notes` | `TEXT` | NULL | Motorik kasar |
| `language_speech_notes` | `TEXT` | NULL | Bahasa dan bicara |
| `social_independence_notes` | `TEXT` | NULL | Sosialisasi dan kemandirian |
| `conclusion` | `TEXT` | NULL | Kesimpulan |
| `recommendation` | `TEXT` | NULL | Saran |
| `status` | `ENUM('draft','published')` | DEFAULT `'draft'`, INDEX | Status terbit |
| `published_at` | `TIMESTAMP` | NULL | Waktu diterbitkan |
| `created_by` | `BIGINT UNSIGNED` | FK -> `users.id` (RESTRICT) | Penyusun laporan |
| `created_at`, `updated_at` | `TIMESTAMP` | NULL | Timestamps |
| *Index* | `UNIQUE(child_id, semester, academic_year)` | | Satu laporan per anak per semester |

### 13. `notifications`
Menyimpan notifikasi aplikasi untuk Orang Tua dan Kepala Pengasuh.
| Kolom | Tipe Data | Constraint / Index | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | PK, AI | ID notifikasi |
| `user_id` | `BIGINT UNSIGNED` | FK -> `users.id` (CASCADE), INDEX | Penerima |
| `type` | `VARCHAR(60)` | NOT NULL, INDEX | Kategori notifikasi |
| `title` | `VARCHAR(150)` | NOT NULL | Judul |
| `message` | `TEXT` | NOT NULL | Isi pesan |
| `reference_type` | `VARCHAR(80)` | NULL | Tipe entitas terkait |
| `reference_id` | `BIGINT UNSIGNED` | NULL | ID entitas terkait |
| `read_at` | `TIMESTAMP` | NULL, INDEX | Waktu dibaca |
| `created_at`, `updated_at` | `TIMESTAMP` | NULL | Timestamps |

### 14. Tabel Bawaan Laravel
- `personal_access_tokens` (Laravel Sanctum)
- `migrations`, `failed_jobs`, `jobs` (opsional jika menggunakan queue untuk notifikasi)

---

## 3. Aturan Integritas Data
1. Seluruh proses penghapusan data master penting (`packages`, `children`) menggunakan status aktif/nonaktif atau `RESTRICT` pada foreign key tagihan/laporan agar arsip historis tidak hilang.
2. Kombinasi `(child_id, attendance_date)` unik per hari.
3. Kombinasi `(child_id, semester, academic_year)` unik per semester.
4. `order_id` dan `invoice_number` wajib unik secara global.

---

## 4. Perubahan Sesuai Batasan Masalah Proposal (2026-12-06)
- **invoices.type** (egistration = biaya pendaftaran, ctivity = biaya kegiatan), migration `2026_12_06_090100`.
- **packages.min_age_months / max_age_months** untuk menentukan tarif menurut usia, migration `2026_12_06_090200`. Tarif biaya kegiatan diambil otomatis dari paket yang sesuai jenis (harian/mingguan/bulanan) dan usia anak; biaya pendaftaran diisi manual.
- **Tarif resmi:**

| Paket | Di bawah 1 tahun | 1 tahun ke atas |
|---|---|---|
| Harian | Rp 80.000 | Rp 70.000 |
| Mingguan | Rp 300.000 | Rp 250.000 |
| Bulanan | Rp 800.000 | Rp 700.000 |

- **Jatuh tempo:** paket harian dibayar pada hari anak masuk, paket mingguan dan bulanan pada hari pertama anak masuk. Jika `due_date` tidak diisi, jatuh tempo = hari tagihan diterbitkan (Kepala Pengasuh menerbitkan tagihan pada hari tersebut).
