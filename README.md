\# Daycare Sahabat Sinar Alam



Aplikasi manajemen daycare yang dikembangkan untuk membantu pengelolaan kegiatan operasional daycare, data anak, orang tua, pengasuh, tagihan, dan pembayaran.



\## Teknologi yang Digunakan



\- \*\*Backend:\*\* Laravel

\- \*\*Mobile:\*\* Flutter

\- \*\*Database:\*\* MySQL

\- \*\*Web Server:\*\* Apache dan MySQL melalui XAMPP

\- \*\*Payment Gateway:\*\* Midtrans



\## Struktur Proyek



```text

Daycare/

├── backend/          # Source code Laravel

├── mobile/           # Source code Flutter

├── documentation/    # Dokumentasi dan diagram sistem

├── .gitignore

└── README.md

```



\## Persyaratan Instalasi



Pastikan perangkat telah memiliki:



\- XAMPP

\- PHP dan Composer

\- Flutter SDK

\- Android Studio atau perangkat Android

\- Git



\## Instalasi Backend



1\. Jalankan Apache dan MySQL melalui XAMPP.

2\. Buat database MySQL dengan nama `daycare\_sahabat\_sinar\_alam` melalui phpMyAdmin.

3\. Masuk ke folder backend:



&#x20;  ```bash

&#x20;  cd backend

&#x20;  ```



4\. Instal dependensi Laravel:



&#x20;  ```bash

&#x20;  composer install

&#x20;  ```



5\. Salin file konfigurasi:



&#x20;  ```bash

&#x20;  copy .env.example .env

&#x20;  ```



6\. Sesuaikan konfigurasi database pada file `.env`:



&#x20;  ```env

&#x20;  DB\_CONNECTION=mysql

&#x20;  DB\_HOST=127.0.0.1

&#x20;  DB\_PORT=3306

&#x20;  DB\_DATABASE=daycare\_sahabat\_sinar\_alam

&#x20;  DB\_USERNAME=root

&#x20;  DB\_PASSWORD=

&#x20;  ```



7\. Buat application key:



&#x20;  ```bash

&#x20;  php artisan key:generate

&#x20;  ```



8\. Jalankan migrasi database:



&#x20;  ```bash

&#x20;  php artisan migrate

&#x20;  ```



9\. Jalankan server Laravel:



&#x20;  ```bash

&#x20;  php artisan serve

&#x20;  ```



Backend secara default dapat diakses melalui `http://127.0.0.1:8000`.



\## Instalasi Aplikasi Mobile



1\. Masuk ke folder mobile:



&#x20;  ```bash

&#x20;  cd mobile

&#x20;  ```



2\. Instal dependensi Flutter:



&#x20;  ```bash

&#x20;  flutter pub get

&#x20;  ```



3\. Jalankan aplikasi:



&#x20;  ```bash

&#x20;  flutter run

&#x20;  ```



\### Konfigurasi Alamat API



Secara default, aplikasi menggunakan alamat:



```text

http://127.0.0.1:8000/api/v1

```



Untuk mengganti alamat API, gunakan parameter:



```bash

flutter run --dart-define=API\_BASE\_URL=http://alamat-server:8000/api/v1

```



Untuk HP Android fisik dengan ADB Reverse, jalankan:



```bash

adb reverse tcp:8000 tcp:8000

```



\## Konfigurasi Midtrans



Untuk mengaktifkan pembayaran, atur kredensial Midtrans pada file `.env` backend:



```env

MIDTRANS\_SERVER\_KEY=

MIDTRANS\_CLIENT\_KEY=

MIDTRANS\_IS\_PRODUCTION=false

```



Gunakan kredensial sandbox untuk pengujian. Jangan mengunggah file `.env` atau membagikan kredensial asli ke repositori publik.



\## Dokumentasi



Dokumentasi proyek dan diagram sistem tersedia di folder `documentation/`.



\## Catatan



Proyek ini dikembangkan sebagai aplikasi manajemen daycare Sahabat Sinar Alam. Konfigurasi server, database, dan layanan pembayaran perlu disesuaikan dengan lingkungan masing-masing sebelum aplikasi dijalankan.

