# 01 - Project Overview

## 1. Identitas Proyek
- **Nama Sistem:** Sistem Informasi Layanan Penitipan Anak (Daycare) Sahabat Sinar Alam
- **Tagline:** *"Tumbuh bersama, di bawah sinar yang hangat."*
- **Jenis Aplikasi:** Full Mobile Application (Android) — **tanpa website atau dashboard web**
- **Arsitektur:** Flutter Mobile App + Laravel RESTful API + MySQL Database
- **Payment Gateway:** Midtrans (Sandbox untuk development, Production untuk rilis)
- **Status Proyek:** Phase 0 — Project Analysis & Preparation

## 2. Tujuan Sistem
Mendigitalisasi seluruh proses operasional daycare Sahabat Sinar Alam dalam satu aplikasi mobile terpadu, mencakup:
1. Pendaftaran anak secara digital beserta unggah dokumen persyaratan dan persetujuan media.
2. Verifikasi pendaftaran dan pengelolaan data anak serta orang tua oleh Kepala Pengasuh.
3. Pencatatan kehadiran harian (jam masuk dan jam jemput, termasuk keterlambatan lewat pukul 17.00).
4. Pencatatan dan pemantauan aktivitas harian, kondisi anak (termasuk catatan khusus pribadi), serta dokumentasi foto/video.
5. Pengelolaan paket layanan, tarif, tagihan, dan pembayaran digital melalui Midtrans.
6. Penyusunan dan penerbitan laporan perkembangan anak setiap semester.
7. Penyampaian notifikasi operasional dan transaksi kepada pengguna.

## 3. Permasalahan yang Diselesaikan
Berdasarkan `writing-block.md` dan spesifikasi proyek, sistem ini dirancang untuk mengatasi:
- Proses pendaftaran dan verifikasi anak yang masih manual dan rawan tercecer dokumen (KK, Akta Kelahiran).
- Keterbatasan transparansi informasi harian (jam masuk/jemput, aktivitas, kondisi anak, foto/video) bagi orang tua.
- Pencatatan keterlambatan penjemputan (batas pukul 17.00) yang membutuhkan rekam jejak terstruktur.
- Pengelolaan tagihan dan konfirmasi pembayaran yang belum terotomatisasi.
- Penyusunan dan distribusi laporan perkembangan semester yang membutuhkan arsip terpusat.

## 4. Aktor Sistem
Satu aplikasi Flutter Android digunakan oleh dua role utama dengan hak akses berbeda:

1. **Orang Tua**
   - Melakukan registrasi akun, login/logout, dan pengelolaan profil.
   - Mendaftarkan anak, mengunggah dokumen persyaratan (KK & Akta Kelahiran), dan memberikan persetujuan penggunaan foto/video.
   - Memantau status pendaftaran, data anak sendiri, kehadiran, aktivitas harian, kondisi anak, riwayat, paket & tarif, tagihan, pembayaran, riwayat pembayaran, laporan perkembangan semester, dan notifikasi.

2. **Kepala Pengasuh (Admin)**
   - Login ke dashboard administrasi mobile.
   - Mengelola data anak, data orang tua/wali, dan data master (paket & tarif).
   - Memverifikasi pendaftaran anak.
   - Mencatat jam masuk dan jam jemput (termasuk keterlambatan).
   - Mengelola aktivitas harian, kondisi anak, dan mengunggah foto/video.
   - Mengelola tagihan, memantau pembayaran, menyusun laporan perkembangan semester, serta mengelola notifikasi.

## 5. Status Dokumen Referensi (Lengkap & Tervalidasi)
Seluruh dokumen referensi tugas akhir telah dibaca dan diselaraskan pada Phase 0:
1. Template Ujian Kelayakan PPT (beserta alur bisnis & lampiran form KPSP Sahabat Sinar Alam, Jl. Kawi III No. 20 Mojoroto, Kota Kediri)
2. `ActivityDiagram.drawio` (8 diagram aktivitas)
3. `ClassDiagram.drawio` (12 kelas entitas & relasi)
4. `SequenceDiagram.drawio` (8 diagram sekuens)
5. `UseCase.drawio` (Use Case Orang Tua, Kepala Pengasuh, dan Payment Gateway)
6. [writing-block.md](file:///c:/xampp/htdocs/Daycare/writing-block.md)

> **Catatan Keputusan Pengguna:**
> - Keterlambatan penjemputan > 17.00 dicatat sebagai log dan notifikasi (tanpa denda otomatis).
> - Upload dan tampilan foto/video kegiatan tidak memerlukan persetujuan (`consent_media`) terpisah.
> - Notifikasi menggunakan in-app notification berbasis database.
