# 07 - Business Process (Diselaraskan dengan ActivityDiagram.drawio & PPT)

---

## 1. Alur Pendaftaran & Verifikasi Anak
1. Orang Tua melakukan registrasi akun dan login ke aplikasi Flutter.
2. Orang Tua memilih menu **Pendaftaran Anak**, mengisi biodata anak dan wali, memilih paket layanan, serta mengunggah foto/PDF **Kartu Keluarga (KK)** dan **Akta Kelahiran**.
3. Backend menyimpan data ke `child_registrations` dengan status `pending` dan menyimpan dokumen di **private storage**.
4. Kepala Pengasuh melihat daftar pendaftaran masuk, memeriksa kelengkapan data & dokumen.
5. Kepala Pengasuh memutuskan:
   - **Disetujui (`approved`):** Dalam `DB::transaction`, status pendaftaran diperbarui dan record baru otomatis dibuat di tabel `children` dengan status `active`.
   - **Ditolak (`rejected`):** Kepala Pengasuh wajib mengisi catatan perbaikan; Orang Tua dapat memperbaiki data pendaftaran dan mengirim ulang.
6. Sistem mengirim notifikasi hasil verifikasi kepada Orang Tua.

---

## 2. Alur Kehadiran & Evaluasi Keterlambatan (Batas 17:00)
1. Saat anak tiba di daycare, Kepala Pengasuh mencatat **Jam Masuk (`check_in_at`)** melalui aplikasi.
2. Saat anak dijemput, Kepala Pengasuh mencatat **Jam Jemput (`check_out_at`)** dan nama penjemput.
3. Backend Laravel mengevaluasi `check_out_at` terhadap batas waktu operasional **17:00**:
   - Jika `<= 17:00`: `is_late_pickup = false`, `late_minutes = 0`.
   - Jika `> 17:00`: `is_late_pickup = true`, `late_minutes` dihitung otomatis, dan sistem mencatat log serta mengirim in-app notification keterlambatan (tanpa denda otomatis).
4. Orang Tua dapat memantau status kehadiran harian dan riwayat keterlambatan anaknya secara real-time.

---

## 3. Alur Aktivitas Harian, Kondisi Anak, & Media
1. Sepanjang hari, Kepala Pengasuh mencatat:
   - **Aktivitas Harian** (individual atau bersama/`is_shared`).
   - **Kondisi Anak** (sarapan, buang air besar/BAB, minum susu, mood, suhu, dan `private_notes` yang bersifat pribadi).
   - **Foto/Video** kegiatan anak.
2. Foto/video kegiatan langsung ditampilkan secara terstruktur di akun orang tua yang berhak (tanpa memerlukan persetujuan terpisah).
3. Orang Tua hanya dapat melihat aktivitas, kondisi (termasuk catatan khusus pribadi), dan media milik anaknya sendiri serta aktivitas bersama yang diizinkan.

---

## 4. Alur Tagihan & Pembayaran Midtrans
1. Kepala Pengasuh membuat tagihan (`invoices`) untuk anak berdasarkan paket atau biaya tertentu dengan status awal `unpaid`.
2. Sistem mengirim notifikasi tagihan baru kepada Orang Tua.
3. Orang Tua membuka detail tagihan di Flutter dan menekan tombol **Bayar**.
4. Flutter memanggil `POST /api/v1/invoices/{id}/pay` ke Laravel.
5. Laravel (`MidtransService`) membuat transaksi ke Midtrans API (Sandbox), menyimpan record ke `payments` dengan `order_id` unik dan `snap_token`, lalu mengembalikannya ke Flutter.
6. Orang Tua menyelesaikan pembayaran melalui halaman/Snap Midtrans.
7. Midtrans mengirimkan **Webhook Notification** ke `POST /api/v1/payments/midtrans/webhook`.
8. Laravel memverifikasi `signature_key` (SHA-512 dari `order_id + status_code + gross_amount + server_key`):
   - Jika valid dan status `settlement`/`capture`: dalam `DB::transaction`, `payments.transaction_status` diupdate, `paid_at` diisi, `invoices.status` berubah menjadi `paid`, dan notifikasi pembayaran berhasil dikirim ke Orang Tua & Kepala Pengasuh.
   - Jika `expire`/`cancel`/`deny`: status disesuaikan tanpa menandai tagihan lunas.

---

## 5. Alur Laporan Perkembangan Semester
1. Di akhir semester, Kepala Pengasuh menyusun laporan perkembangan (`development_reports`) dengan status awal `draft`.
2. Setelah evaluasi selesai, Kepala Pengasuh menekan **Terbitkan (`published`)**.
3. Sistem mengisi `published_at` dan mengirim notifikasi kepada Orang Tua bahwa laporan semester telah tersedia.
4. Orang Tua hanya dapat melihat laporan yang berstatus `published`.
