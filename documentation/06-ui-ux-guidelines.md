# 06 - UI/UX Guidelines (Design System: Modern Soft)

## 1. Identitas Visual
- **Brand:** Daycare Sahabat Sinar Alam
- **Tagline:** *"Tumbuh bersama, di bawah sinar yang hangat."*
- **Tema:** **Modern Soft** — modern, minimalis, ramah anak, hangat, dan mudah dibaca.
- **Platform:** Android (Flutter Material 3 dengan kustomisasi penuh).

---

## 2. Color Palette
| Token | Hex | Penggunaan |
|---|---|---|
| `emerald` | `#0E8A5F` | Warna utama (Primary), tombol aksi utama, aksen aktif, header melengkung |
| `forestGreen` | `#0A5C40` | Gradient header, hover/pressed state, teks penekanan hijau |
| `mint` | `#E3F4EC` | Background kartu soft, badge status aman/hadir, highlight ringan |
| `sage` | `#7CC4A0` | Aksen sekunder, ilustrasi daun, ikon pendukung |
| `lightMint` | `#BFE3D2` | Divider lembut, border kartu highlight |
| `warmOrange` | `#F2994A` | Aksen matahari, notifikasi perhatian, status terlambat/menunggu |
| `creamOrange` | `#FDE9D6` | Background badge peringatan/tagihan belum lunas |
| `background` | `#F4F7F5` | Latar belakang utama layar |
| `border` | `#D9E2DD` | Garis tepi input form dan kartu |
| `mainText` | `#1F2937` | Teks utama dan judul |
| `secondaryText` | `#6B7280` | Subjudul, label, metadata waktu |

---

## 3. Prinsip Desain & Komponen Inti
1. **Curved Green Header:** Header atas berwarna gradient `emerald` → `forestGreen` dengan lengkungan lembut di bagian bawah serta aksen ilustrasi daun (`sage`) dan matahari (`warmOrange`) yang tipis agar tidak mengganggu keterbacaan.
2. **Bento Layout:** Informasi pada dashboard disusun dalam grid kartu modular (*bento cards*) dengan sudut membulat (`BorderRadius.circular(16)`–`20`), bayangan sangat halus, dan border `1px` `#D9E2DD`.
3. **Floating Pill Bottom Navigation:** Navigasi bawah berbentuk kapsul mengambang (*floating pill*) dengan sudut melengkung penuh (`BorderRadius.circular(32)`), item aktif berwarna `emerald` dengan latar `mint`.
4. **Data-First Cleanliness:** Halaman daftar data (kehadiran, tagihan, riwayat) menghindari dekorasi berlebihan; fokus pada hierarki tipografi, status badge yang jelas, dan jarak antar elemen yang lega.

---

## 4. Pedoman Halaman Utama

### A. Login & Registrasi
- Header melengkung dengan logo/ilustrasi Sahabat Sinar Alam dan tagline.
- Form bersih dengan label di atas input, rounded corner `12px`, toggle lihat password, tombol CTA penuh berwarna `emerald`.
- Registrasi khusus Orang Tua; link beralih antara Login & Daftar.

### B. Dashboard Orang Tua
- Sapaan personal + ringkasan status anak hari ini (Hadir / Belum Masuk / Sudah Dijemput).
- Bento grid: Aktivitas Terbaru, Kondisi Anak Hari Ini, Tagihan Belum Lunas (badge `creamOrange`/`warmOrange`), Shortcut Laporan Semester.
- Floating pill bottom nav: *Beranda*, *Aktivitas*, *Tagihan*, *Profil*.

### C. Dashboard Kepala Pengasuh
- Header administrasi + ringkasan angka operasional hari ini: Anak Hadir, Belum Dijemput (highlight jika > 17:00), Verifikasi Pending, Tagihan Belum Lunas.
- Bento quick actions: *Catat Masuk/Jemput*, *Input Aktivitas*, *Kondisi & Media*, *Verifikasi Pendaftaran*.
- Floating pill bottom nav: *Dashboard*, *Kehadiran*, *Anak & Data*, *Lainnya/Profil*.

### D. Formulir, Daftar Data, Detail Anak, Kehadiran, Aktivitas, Tagihan, Pembayaran & Laporan
- **Formulir:** Pengelompokan section jelas, indikator wajib (`*`), feedback validasi inline di bawah field, loading indicator pada tombol submit.
- **Detail Anak:** Tab/section terstruktur (Biodata, Kehadiran, Aktivitas, Kondisi Pribadi, Galeri, Laporan).
- **Kehadiran:** Indikator warna jelas untuk status Tepat Waktu (`mint`/`emerald`) dan Terlambat > 17:00 (`creamOrange`/`warmOrange`).
- **Tagihan & Pembayaran:** Nominal dicetak tebal (`mainText`), status badge konsisten, tombol bayar langsung membuka Midtrans Snap WebView/Sheet dengan status feedback jelas.
- **Laporan Perkembangan:** Tampilan per aspek perkembangan dalam kartu rapi dengan ringkasan evaluasi pengasuh.
