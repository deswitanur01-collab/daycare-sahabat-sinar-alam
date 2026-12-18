# 05 - REST API Documentation (Rancangan Awal)

## 1. Konvensi Umum
- **Base Prefix:** `/api/v1`
- **Format:** `application/json` (kecuali endpoint upload file menggunakan `multipart/form-data`)
- **Autentikasi:** `Authorization: Bearer <sanctum_token>`
- **Format Response Sukses:**
```json
{
  "success": true,
  "message": "Pesan deskriptif",
  "data": {},
  "meta": {
    "current_page": 1,
    "last_page": 1,
    "per_page": 15,
    "total": 10
  }
}
```
- **Format Response Error:**
```json
{
  "success": false,
  "message": "Pesan error utama",
  "errors": {
    "field": ["Detail error validasi"]
  }
}
```
- **HTTP Status Codes:** `200 OK`, `201 Created`, `400 Bad Request`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `422 Unprocessable Entity`, `500 Internal Server Error`.

---

## 2. Daftar Endpoint per Modul

### Modul 1: Authentication & User Management
| Method | Endpoint | Fungsi | Role | Validasi & Catatan |
|---|---|---|---|---|
| `POST` | `/api/v1/auth/register` | Registrasi akun Orang Tua | Public | `name`, `email` (unique), `phone`, `password` (confirmed, min:8) |
| `POST` | `/api/v1/auth/login` | Login & dapatkan token Sanctum | Public | `email`, `password` |
| `POST` | `/api/v1/auth/logout` | Revoke token aktif | All Auth | Token aktif dihapus |
| `GET` | `/api/v1/auth/me` | Profil user login | All Auth | Mengembalikan user + role + `parent_profile` |
| `PUT` | `/api/v1/profile` | Update profil pengguna | All Auth | Validasi kepemilikan akun |

### Modul 2: Child Registration & Verification
| Method | Endpoint | Fungsi | Role | Validasi & Catatan |
|---|---|---|---|---|
| `GET` | `/api/v1/registrations` | Daftar pendaftaran | Parent (milik sendiri), Head Caregiver (semua) | Filter `status` |
| `POST` | `/api/v1/registrations` | Ajukan pendaftaran anak + upload KK & Akta | Parent | Multipart: `kk_document`, `birth_certificate` |
| `PUT` | `/api/v1/registrations/{id}` | Perbaiki & kirim ulang pendaftaran yang ditolak | Parent (pemilik) | Hanya jika `status === 'rejected'` |
| `GET` | `/api/v1/registrations/{id}` | Detail pendaftaran | Parent (pemilik), Head Caregiver | Policy kepemilikan |
| `GET` | `/api/v1/registrations/{id}/documents/{type}` | Unduh/lihat dokumen privat (`kk` / `birth_certificate`) | Parent (pemilik), Head Caregiver | Stream file dari private storage |
| `PATCH` | `/api/v1/registrations/{id}/verify` | Setujui / tolak pendaftaran | Head Caregiver | `status` (`approved`/`rejected`), `rejection_reason` wajib jika rejected |

### Modul 3: Child & Parent Management
| Method | Endpoint | Fungsi | Role | Validasi & Catatan |
|---|---|---|---|---|
| `GET` | `/api/v1/children` | Daftar anak | Parent (anak sendiri), Head Caregiver (semua) | Search & filter status |
| `GET` | `/api/v1/children/{id}` | Detail anak | Parent (pemilik), Head Caregiver | Policy kepemilikan |
| `PUT` | `/api/v1/children/{id}` | Update data anak | Parent (terbatas), Head Caregiver (penuh) | Validasi field yang diizinkan per role |
| `GET` | `/api/v1/parents` | Daftar orang tua | Head Caregiver | Paginasi & search |
| `GET` | `/api/v1/parents/{id}` | Detail orang tua + anak-anaknya | Head Caregiver | Only Head Caregiver |

### Modul 4: Package & Tariff Management
| Method | Endpoint | Fungsi | Role | Validasi & Catatan |
|---|---|---|---|---|
| `GET` | `/api/v1/packages` | Daftar paket & tarif | All Auth | Filter `is_active` |
| `POST` | `/api/v1/packages` | Tambah paket baru | Head Caregiver | `name`, `age_group`, `duration_type`, `price` >= 0 |
| `PUT` | `/api/v1/packages/{id}` | Ubah paket | Head Caregiver | Validasi input |
| `DELETE` | `/api/v1/packages/{id}` | Nonaktifkan/hapus paket | Head Caregiver | Cegah hapus jika dipakai tagihan aktif |

### Modul 5: Attendance Management
| Method | Endpoint | Fungsi | Role | Validasi & Catatan |
|---|---|---|---|---|
| `GET` | `/api/v1/attendances` | Daftar kehadiran | Parent (anak sendiri), Head Caregiver (semua) | Filter `child_id`, `date`, `is_late_pickup` |
| `POST` | `/api/v1/attendances/check-in` | Catat jam masuk anak | Head Caregiver | `child_id`, `check_in_at` |
| `POST` | `/api/v1/attendances/{id}/check-out` | Catat jam jemput + cek batas 17:00 | Head Caregiver | `check_out_at` >= `check_in_at`, `picked_up_by` |

### Modul 6: Daily Activities Management
| Method | Endpoint | Fungsi | Role | Validasi & Catatan |
|---|---|---|---|---|
| `GET` | `/api/v1/activities` | Daftar aktivitas harian | Parent (anak sendiri & shared), Head Caregiver | Filter `child_id`, `date` |
| `POST` | `/api/v1/activities` | Tambah aktivitas harian | Head Caregiver | `child_id` (nullable jika `is_shared`), `category`, `title`, `activity_date`, `activity_time` |
| `PUT` | `/api/v1/activities/{id}` | Ubah aktivitas | Head Caregiver | - |
| `DELETE` | `/api/v1/activities/{id}` | Hapus aktivitas | Head Caregiver | - |

### Modul 7: Child Condition Monitoring
| Method | Endpoint | Fungsi | Role | Validasi & Catatan |
|---|---|---|---|---|
| `GET` | `/api/v1/conditions` | Daftar kondisi anak | Parent (anak sendiri), Head Caregiver | `private_notes` hanya tampil untuk pemilik & pengasuh |
| `POST` | `/api/v1/conditions` | Catat kondisi anak (sarapan, BAB, susu, catatan khusus) | Head Caregiver | `child_id`, `recorded_date`, `breakfast`, `bowel_movement`, `milk_intake`, `health_status`, `private_notes` |
| `PUT` | `/api/v1/conditions/{id}` | Ubah catatan kondisi | Head Caregiver | - |

### Modul 8: Media Management
| Method | Endpoint | Fungsi | Role | Validasi & Catatan |
|---|---|---|---|---|
| `GET` | `/api/v1/media` | Daftar foto/video anak | Parent (anak sendiri), Head Caregiver | Filter `child_id`, `date` |
| `POST` | `/api/v1/media` | Upload foto/video | Head Caregiver | Validasi MIME & size (tanpa persetujuan terpisah) |
| `GET` | `/api/v1/media/{id}/stream` | Akses file media privat | Parent (pemilik), Head Caregiver | Terotorisasi Sanctum |
| `DELETE` | `/api/v1/media/{id}` | Hapus media | Head Caregiver | - |

### Modul 9: History & Monitoring
| Method | Endpoint | Fungsi | Role | Validasi & Catatan |
|---|---|---|---|---|
| `GET` | `/api/v1/children/{id}/history` | Rekap riwayat terpadu anak | Parent (pemilik), Head Caregiver | Filter `start_date`, `end_date`, `type` |

### Modul 10: Billing Management
| Method | Endpoint | Fungsi | Role | Validasi & Catatan |
|---|---|---|---|---|
| `GET` | `/api/v1/invoices` | Daftar tagihan | Parent (milik sendiri), Head Caregiver (semua) | Filter `status`, `child_id`, `billing_period` |
| `POST` | `/api/v1/invoices` | Buat tagihan baru | Head Caregiver | `child_id`, `title`, `amount`, `due_date`, `billing_period` |
| `GET` | `/api/v1/invoices/{id}` | Detail tagihan & riwayat pembayaran | Parent (pemilik), Head Caregiver | Policy kepemilikan |
| `PATCH` | `/api/v1/invoices/{id}/cancel` | Batalkan tagihan | Head Caregiver | Hanya jika belum `paid` |

### Modul 11: Midtrans Payment Integration
| Method | Endpoint | Fungsi | Role | Validasi & Catatan |
|---|---|---|---|---|
| `POST` | `/api/v1/invoices/{id}/pay` | Buat transaksi Midtrans (Snap Token) | Parent (pemilik) | Cek tagihan belum lunas |
| `GET` | `/api/v1/payments` | Riwayat pembayaran | Parent (milik sendiri), Head Caregiver (semua) | Filter `status` |
| `POST` | `/api/v1/payments/midtrans/webhook` | Webhook notifikasi Midtrans | Public (Midtrans Server) | Wajib verifikasi SHA-512 `signature_key` |

### Modul 12: Semester Development Report
| Method | Endpoint | Fungsi | Role | Validasi & Catatan |
|---|---|---|---|---|
| `GET` | `/api/v1/reports` | Daftar laporan perkembangan | Parent (hanya `published` milik sendiri), Head Caregiver (semua) | Filter `child_id`, `academic_year`, `semester` |
| `POST` | `/api/v1/reports` | Buat draft laporan semester | Head Caregiver | Unique per anak + semester + tahun ajaran |
| `PUT` | `/api/v1/reports/{id}` | Ubah isi laporan | Head Caregiver | - |
| `PATCH` | `/api/v1/reports/{id}/publish` | Terbitkan laporan ke orang tua | Head Caregiver | Memicu notifikasi ke orang tua |

### Modul 13: Notification Management
| Method | Endpoint | Fungsi | Role | Validasi & Catatan |
|---|---|---|---|---|
| `GET` | `/api/v1/notifications` | Daftar notifikasi user + `unread_count` | All Auth | Paginasi |
| `PATCH` | `/api/v1/notifications/{id}/read` | Tandai satu notifikasi dibaca | All Auth | Policy pemilik |
| `PATCH` | `/api/v1/notifications/read-all` | Tandai semua dibaca | All Auth | - |
| `POST` | `/api/v1/notifications/broadcast` | Kirim pengumuman ke orang tua | Head Caregiver | `title`, `message`, target opsional |

### Modul 14: Dashboard
| Method | Endpoint | Fungsi | Role | Validasi & Catatan |
|---|---|---|---|---|
| `GET` | `/api/v1/dashboard` | Ringkasan dashboard sesuai role | All Auth | Backend otomatis mengembalikan payload sesuai role |
