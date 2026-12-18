# 11 - Technical Decisions, Security & Risk Analysis

## 1. Keputusan Teknis (Technical Decisions)

| ID | Keputusan | Alasan |
|---|---|---|
| TD-01 | **Single Flutter Codebase untuk 2 Role** | Mempermudah pemeliharaan, konsistensi Design System Modern Soft, dan distribusi satu APK Android. |
| TD-02 | **Pemisahan Folder `backend/` dan `mobile/`** | Repository bersih, jelas batas antara Laravel REST API dan Flutter Android App. |
| TD-03 | **Laravel Sanctum + Role Middleware + Laravel Policies** | Token-based auth ringan untuk mobile sekaligus menegakkan RBAC & kepemilikan data di backend. |
| TD-04 | **Private Storage untuk Dokumen & Media Anak** | KK, Akta Kelahiran, dan foto/video anak tidak boleh di `public/storage`; diakses via endpoint stream terotorisasi. |
| TD-05 | **Backend-Driven Midtrans Integration** | Server Key Midtrans tidak pernah dikirim ke Flutter; konfirmasi lunas hanya sah melalui verifikasi webhook SHA-512. |
| TD-06 | **Tabel `parent_profiles` Terpisah dari `users`** | Menjaga tabel `users` tetap bersih untuk kedua role sambil menyimpan NIK, alamat, dan kontak darurat khusus orang tua. |
| TD-07 | **API Prefix `/api/v1` dengan Envelope Konsisten** | Memudahkan versioning dan parsing seragam pada interceptor Dio di Flutter. |

---

## 2. Analisis Keamanan & Mitigasi Risiko

| No | Area Risiko | Dampak | Mitigasi |
|---|---|---|---|
| 1 | **Keamanan Autentikasi** | Pengambilalihan akun | Hashing password (bcrypt/argon2), rate limiting pada endpoint login, token Sanctum dengan masa berlaku/revokasi saat logout. |
| 2 | **Pembatasan Akses Antarorang Tua (IDOR)** | Orang tua melihat data/tagihan anak lain | Wajib validasi `child.parent_id === auth.id` melalui Laravel Policy pada setiap endpoint detail/list anak, kondisi, media, tagihan, dan laporan. |
| 3 | **Keamanan Dokumen Anak (KK & Akta)** | Kebocoran data kependudukan | Simpan di `storage/app/private`, larang symlink publik, sajikan hanya via controller dengan otorisasi role/pemilik, batasi tipe & ukuran file. |
| 4 | **Keamanan Foto & Video Anak** | Penyalahgunaan media oleh pihak luar | Simpan di private storage dan stream hanya via endpoint terproteksi Sanctum (sesuai keputusan pengguna, tidak memerlukan flag persetujuan terpisah). |
| 5 | **Validasi Data Kehadiran** | Manipulasi jam masuk/jemput | Hanya role `head_caregiver` yang dapat mencatat kehadiran; validasi `check_out_at >= check_in_at`; evaluasi keterlambatan (>17:00) dihitung server-side. |
| 6 | **Integritas Pembayaran** | Tagihan ditandai lunas tanpa bayar | Nominal tagihan diambil dari database server (bukan input Flutter); pembaruan status tagihan ke `paid` dilakukan di dalam `DB::transaction()` setelah webhook valid. |
| 7 | **Verifikasi Webhook Midtrans** | Spoofing callback pembayaran palsu | Wajib hitung ulang `SHA512(order_id + status_code + gross_amount + server_key)` dan cocokkan dengan `signature_key` dari payload; tolak jika tidak cocok; log `raw_payload`. |
| 8 | **Keamanan Penyimpanan Token** | Pencurian token di perangkat | Gunakan `flutter_secure_storage` (EncryptedSharedPreferences/Keystore Android), bukan `SharedPreferences`. |
| 9 | **API Authorization** | Eskalasi hak akses ke fitur admin | Terapkan middleware role pada group route `head_caregiver` + Policy pada level resource. |
| 10 | **Backup Database** | Kehilangan data operasional & riwayat | Jadwalkan backup otomatis harian MySQL (`mysqldump`) terenkripsi dan simpan di lokasi terpisah sebelum rilis produksi. |

---

## 3. Keputusan & Konfirmasi Pengguna (Tercatat pada Phase 0)
1. **Dokumen Referensi:** Seluruh dokumen PPT (beserta form KPSP & alur bisnis) serta 4 file `.drawio` (`ActivityDiagram.drawio`, `ClassDiagram.drawio`, `SequenceDiagram.drawio`, `UseCase.drawio`) telah dianalisis dan diselaraskan ke dokumentasi Phase 0.
2. **Rancangan Database:** Disetujui pengguna (`ya`) dan telah diselaraskan dengan `ClassDiagram.drawio` (penambahan `age_group` pada `packages`, field sarapan/BAB/susu pada `child_conditions`, dan aspek KPSP pada `development_reports`).
3. **Keterlambatan > 17:00:** Dicatat sebagai log dan in-app notification saja (tanpa denda otomatis).
4. **Foto/Video Kegiatan:** Tidak menggunakan persetujuan (`consent_media`) terpisah; langsung tampil terstruktur di akun orang tua yang berhak.
5. **Notifikasi:** Menggunakan in-app notification berbasis database (tanpa FCM).
6. **Flutter SDK:** Belum terpasang di perangkat; perlu disiapkan sebelum memasuki Phase 3.
