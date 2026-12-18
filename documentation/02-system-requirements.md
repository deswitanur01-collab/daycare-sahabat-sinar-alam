# 02 - System Requirements

## 1. Kebutuhan Fungsional (14 Modul)

### Modul 1: Authentication & User Management
- **Tujuan:** Mengelola registrasi orang tua, autentikasi (login/logout), manajemen sesi token, dan profil pengguna.
- **Aktor:** Orang Tua, Kepala Pengasuh.
- **Input:** Nama, email, nomor HP, password, role, data profil, foto profil (opsional).
- **Proses:** Validasi kredensial, hashing password, penerbitan token Laravel Sanctum, pencabutan token saat logout, pembaruan profil.
- **Output:** Token akses Sanctum, profil user beserta role (`parent` / `head_caregiver`).
- **Hak Akses:** Registrasi hanya untuk Orang Tua; Kepala Pengasuh dibuat melalui seeder/admin; profil hanya dapat diubah oleh pemilik akun.
- **Validasi:** Email unik dan valid, password minimal 8 karakter, nomor HP valid.
- **Dependensi:** Menjadi prasyarat seluruh modul terautentikasi.

### Modul 2: Child Registration & Verification
- **Tujuan:** Memfasilitasi pendaftaran anak oleh orang tua beserta unggah dokumen persyaratan dan verifikasi oleh Kepala Pengasuh.
- **Aktor:** Orang Tua (pengaju), Kepala Pengasuh (verifikator).
- **Input:** Biodata anak dan wali, pemilihan paket, file foto/PDF Kartu Keluarga (KK), file foto/PDF Akta Kelahiran, catatan verifikasi (status: `pending`, `approved`, `rejected`).
- **Proses:** Simpan data pendaftaran & dokumen ke private storage, ubah status verifikasi oleh Kepala Pengasuh (jika ditolak, orang tua dapat memperbaiki dan mengirim ulang), kirim notifikasi hasil verifikasi.
- **Output:** Status pendaftaran anak (`menunggu`, `disetujui`, `ditolak`) dan data anak aktif jika disetujui.
- **Hak Akses:** Orang tua hanya dapat melihat/mengajukan/memperbaiki pendaftaran miliknya; hanya Kepala Pengasuh yang dapat memverifikasi.
- **Validasi:** Format & ukuran file KK/Akta (PDF/JPG/PNG), alasan/catatan perbaikan wajib jika ditolak.
- **Dependensi:** Modul 1, Modul 3, Modul 4, Modul 13.

### Modul 3: Child and Parent Management
- **Tujuan:** Mengelola data anak dan data orang tua/wali secara terpusat.
- **Aktor:** Orang Tua (lihat/ubah terbatas data anak sendiri), Kepala Pengasuh (CRUD penuh).
- **Input:** Data anak (nama, tanggal lahir, jenis kelamin, alergi/catatan medis, status aktif) dan data wali/orang tua.
- **Proses:** Menampilkan daftar/detail anak, memperbarui data anak dan wali, mengunduh dokumen privat melalui endpoint terotorisasi.
- **Output:** Profil lengkap anak dan orang tua.
- **Hak Akses:** Orang tua hanya mengakses data anak miliknya; Kepala Pengasuh mengakses seluruh data.
- **Dependensi:** Modul 1, Modul 2.

### Modul 4: Package and Tariff Management
- **Tujuan:** Mengelola paket layanan penitipan anak (harian, mingguan, bulanan) beserta kelompok usia dan tarifnya.
- **Aktor:** Kepala Pengasuh (CRUD), Orang Tua (Read-only).
- **Input:** Nama paket, kelompok usia (`age_group`), deskripsi, durasi/periode, nominal tarif, status aktif.
- **Proses:** Tambah, ubah, nonaktifkan, dan tampilkan daftar paket.
- **Output:** Daftar paket dan tarif aktif.
- **Hak Akses:** Hanya Kepala Pengasuh yang dapat membuat/mengubah/menghapus paket.
- **Dependensi:** Modul 2, Modul 10.

### Modul 5: Attendance Management
- **Tujuan:** Mencatat jam masuk dan jam jemput anak harian beserta status keterlambatan.
- **Aktor:** Kepala Pengasuh (pencatat), Orang Tua (pemantau).
- **Input:** ID anak, tanggal, jam masuk (`check_in_at`), jam jemput (`check_out_at`), catatan penjemput/keterlambatan.
- **Proses:** Mencatat check-in dan check-out; sistem mengevaluasi batas penjemputan pukul **17:00** dan menandai keterlambatan secara otomatis.
- **Output:** Log kehadiran harian, status tepat waktu / terlambat, durasi keterlambatan.
- **Hak Akses:** Hanya Kepala Pengasuh yang dapat mencatat/mengubah kehadiran; Orang Tua hanya melihat kehadiran anaknya.
- **Validasi:** Jam jemput tidak boleh lebih awal dari jam masuk; satu anak maksimal satu sesi aktif per hari (atau sesuai aturan bisnis lanjutan).
- **Dependensi:** Modul 3, Modul 13.

### Modul 6: Daily Activities Management
- **Tujuan:** Mencatat dan menampilkan aktivitas harian anak di daycare (makan, tidur, bermain, belajar, dll.).
- **Aktor:** Kepala Pengasuh (input/kelola), Orang Tua (lihat).
- **Input:** ID anak (atau grup/bersama), tanggal, waktu, jenis aktivitas, deskripsi aktivitas, tingkat visibilitas (`shared`/`individual`).
- **Proses:** Penyimpanan catatan aktivitas harian dan penyaringan berdasarkan anak dan hak akses orang tua.
- **Output:** Timeline aktivitas harian anak.
- **Hak Akses:** Kepala Pengasuh mengelola; Orang Tua hanya melihat aktivitas anaknya atau aktivitas bersama sesuai hak akses.
- **Dependensi:** Modul 3, Modul 8, Modul 13.

### Modul 7: Child Condition Monitoring
- **Tujuan:** Mencatat kondisi spesifik per anak (sarapan, buang air besar/BAB, minum susu, kondisi umum, dan catatan khusus). Suasana hati dan suhu tubuh tidak dicatat (menyesuaikan Batasan Masalah proposal).
- **Aktor:** Kepala Pengasuh (input/kelola), Orang Tua (lihat).
- **Input:** ID anak, tanggal, status sarapan (`breakfast`), buang air besar (`bowel_movement`), minum susu (`milk_intake`), kondisi umum, catatan khusus (bersifat pribadi).
- **Proses:** Simpan catatan kondisi anak agar hanya diakses oleh Kepala Pengasuh dan Orang Tua anak bersangkutan.
- **Output:** Riwayat kondisi harian anak.
- **Hak Akses:** Catatan kondisi anak bersifat pribadi — dilarang keras diakses orang tua lain.
- **Dependensi:** Modul 3, Modul 13.

### Modul 8: Media Management
- **Tujuan:** Mengelola unggahan foto dan video kegiatan anak agar tampil terstruktur di aplikasi orang tua.
- **Aktor:** Kepala Pengasuh (upload/hapus), Orang Tua (lihat/unduh sesuai hak akses).
- **Input:** File foto/video, ID anak atau ID aktivitas, caption, tanggal.
- **Proses:** Simpan file secara aman (private storage + authorized stream endpoint), tampilkan ke orang tua terkait (foto/video kegiatan langsung tampil tanpa memerlukan persetujuan terpisah).
- **Output:** Galeri foto/video anak.
- **Hak Akses:** Hanya dapat diakses Kepala Pengasuh dan Orang Tua yang berhak.
- **Validasi:** Validasi MIME type dan ukuran file.
- **Dependensi:** Modul 3, Modul 6.

### Modul 9: History and Monitoring
- **Tujuan:** Menyediakan rekapitulasi riwayat kehadiran, aktivitas, kondisi, dan media anak berdasarkan rentang tanggal.
- **Aktor:** Orang Tua, Kepala Pengasuh.
- **Input:** Filter anak, rentang tanggal, kategori (kehadiran/aktivitas/kondisi/media).
- **Proses:** Agregasi dan paginasi data historis anak.
- **Output:** Daftar riwayat terstruktur per anak.
- **Hak Akses:** Orang Tua hanya untuk anaknya sendiri; Kepala Pengasuh untuk seluruh anak.
- **Dependensi:** Modul 5, Modul 6, Modul 7, Modul 8.

### Modul 10: Billing Management
- **Tujuan:** Mengelola pembuatan dan pemantauan tagihan layanan daycare (pendaftaran, bulanan, atau biaya tambahan).
- **Aktor:** Kepala Pengasuh (buat/kelola), Orang Tua (lihat tagihan sendiri).
- **Input:** ID anak, ID paket, periode tagihan, nominal, jatuh tempo, deskripsi, status (`unpaid`, `pending`, `paid`, `expired`, `cancelled`).
- **Proses:** Pembuatan tagihan oleh Kepala Pengasuh (atau otomatis per periode), pembaruan status saat dibayar.
- **Output:** Daftar dan detail tagihan.
- **Hak Akses:** Kepala Pengasuh dapat membuat/mengelola tagihan; Orang Tua hanya melihat tagihan anaknya.
- **Dependensi:** Modul 3, Modul 4, Modul 11, Modul 13.

### Modul 11: Midtrans Payment Integration
- **Tujuan:** Memfasilitasi pembayaran tagihan melalui Midtrans Sandbox/Production secara aman dari sisi backend.
- **Aktor:** Orang Tua (inisiasi bayar), Kepala Pengasuh (monitoring), Sistem Midtrans (webhook).
- **Input:** ID tagihan, request pembuatan transaksi, payload webhook Midtrans (`order_id`, `status_code`, `gross_amount`, `signature_key`, `transaction_status`).
- **Proses:** Backend membuat transaksi Midtrans (Snap Token / Redirect URL), menyimpan record `payments`, menerima webhook, memverifikasi `signature_key`, memperbarui status `payments` dan `invoices` dalam database transaction.
- **Output:** Snap token/URL pembayaran, status pembayaran real-time, riwayat pembayaran.
- **Hak Akses:** Orang Tua hanya membayar tagihan miliknya; endpoint webhook hanya menerima request valid terverifikasi signature Midtrans.
- **Dependensi:** Modul 10, Modul 13.

### Modul 12: Semester Development Report
- **Tujuan:** Menyusun, menerbitkan, dan menampilkan laporan perkembangan anak setiap semester (mengacu form KPSP Sahabat Sinar Alam).
- **Aktor:** Kepala Pengasuh (penyusun & penerbit), Orang Tua (pembaca).
- **Input:** ID anak, semester, tahun ajaran, penilaian aspek tumbuh kembang (`motorik_halus`, `motorik_kasar`, `bahasa_bicara`, `sosialisasi_kemandirian`), `kesimpulan`, `saran`, status (`draft`, `published`).
- **Proses:** Kepala Pengasuh menyusun draft laporan lalu menerbitkannya (`published`); sistem mengirim notifikasi ke orang tua.
- **Output:** Laporan perkembangan semester anak.
- **Hak Akses:** Orang Tua hanya melihat laporan berstatus `published` milik anaknya.
- **Dependensi:** Modul 3, Modul 13.

### Modul 13: Notification Management
- **Tujuan:** Mengelola in-app notification (database) terkait status pendaftaran, kehadiran/keterlambatan (> 17:00), kondisi anak, tagihan/jatuh tempo, pembayaran, dan laporan perkembangan.
- **Aktor:** Sistem/Kepala Pengasuh (pengirim), Orang Tua & Kepala Pengasuh (penerima).
- **Input:** Target user, judul, pesan, tipe notifikasi, referensi ID.
- **Proses:** Simpan notifikasi ke database, tandai telah dibaca (`read_at`).
- **Output:** Daftar notifikasi dan jumlah belum dibaca (`unread_count`).
- **Hak Akses:** User hanya dapat membaca/menandai miliknya sendiri.
- **Dependensi:** Seluruh modul operasional.

### Modul 14: Dashboard
- **Tujuan:** Menyajikan ringkasan informasi sesuai role pengguna segera setelah login.
- **Aktor:** Orang Tua, Kepala Pengasuh.
- **Input:** User terautentikasi dan tanggal berjalan.
- **Proses:** Agregasi data ringkas di backend:
  - *Dashboard Orang Tua:* Status anak hari ini (hadir/belum/pulang), aktivitas terbaru, ringkasan tagihan belum lunas, pengumuman/notifikasi terbaru.
  - *Dashboard Kepala Pengasuh:* Total anak aktif, jumlah hadir hari ini, anak belum dijemput, pendaftaran menunggu verifikasi, tagihan belum dibayar.
- **Output:** Payload JSON dashboard spesifik per role.
- **Hak Akses:** Dipisahkan secara ketat di backend berdasarkan role.
- **Dependensi:** Seluruh modul terkait.

---

## 2. Kebutuhan Nonfungsional
1. **Keamanan & Privasi:**
   - Seluruh endpoint API (kecuali login, registrasi, dan webhook Midtrans) wajib dilindungi Laravel Sanctum.
   - Dokumen KK, Akta Kelahiran, foto/video anak, dan catatan kondisi khusus **tidak boleh** dapat diakses secara publik melalui URL terbuka.
   - Server Key Midtrans hanya disimpan di `.env` backend Laravel, tidak boleh ada di aplikasi Flutter.
   - Access token di Flutter wajib disimpan di `flutter_secure_storage`.
2. **Keandalan & Integritas Data:**
   - Proses kritis (registrasi anak, konfirmasi webhook pembayaran, pencatatan tagihan) wajib menggunakan `DB::transaction()`.
   - Verifikasi signature SHA-512 wajib pada setiap callback webhook Midtrans.
3. **Kinerja:**
   - Daftar data besar (aktivitas, riwayat, tagihan, notifikasi) wajib menggunakan paginasi API.
   - Upload gambar/video menerapkan batas ukuran dan kompresi yang wajar.
4. **Usabilitas & Konsistensi UI:**
   - Satu aplikasi Android melayani dua role dengan tema konsisten (*Modern Soft* — Sahabat Sinar Alam).
   - Formulir jelas, validasi informatif, serta handling loading dan error state yang baik.
5. **Maintainability:**
   - Backend mengikuti pola Controller → FormRequest → Service → Model/Resource/Policy.
   - Frontend mengikuti Feature-Based Architecture dengan Riverpod, GoRouter, dan Dio.
