# LAPORAN PRAKTIKUM PEMROGRAMAN MOBILE
## Pertemuan 14: Integrasi Aplikasi TabungKu Mobile dengan REST API Berautentikasi Token

| Keterangan | Informasi |
|---|---|
| Nama | Angga Aditya Nugraha |
| NIM | 20240801165 |
| Mata Kuliah | TI505 – Pemrograman Mobile |
| Nama Proyek | TabungKu Getx |

---

## 1. Pendahuluan

### 1.1 Latar Belakang

Aplikasi TabungKu Mobile pada pertemuan 1 sampai 7 menyimpan data secara lokal. Akibatnya, data tidak dapat diakses dari layanan backend dan belum terpisah per pengguna. Proyek ini menghubungkan aplikasi Flutter dengan REST API TabungKu Cloud (FastAPI) yang dilindungi token JWT.

### 1.2 Tujuan

1. Membangun antarmuka TabungKu Mobile menggunakan widget dasar Flutter.
2. Mengelola state dan navigasi antarhalaman menggunakan GetX.
3. Mengambil, menampilkan, dan menambah data melalui REST API.
4. Menangani autentikasi token dan galat jaringan dengan pesan yang sesuai.

### 1.3 Ruang Lingkup

Aplikasi memuat fitur yang diminta pada soal, yaitu login, daftar transaksi, detail transaksi, tambah transaksi, dan penanganan galat.

---

## 2. Rancangan Layout

### 2.1 Komponen Antarmuka

Seluruh halaman dibangun menggunakan widget dasar Flutter, yaitu `Column`, `Row`, `Container`, `ListView`, `Form`, `Card`, dan `Wrap`. Warna utama diambil dari palet TabungKu, yaitu Zamrud (`#10B981`) dan turunan hijau tuanya (`#0F6E56`).

| Halaman | Widget Utama | Keterangan |
|---|---|---|
| Login | `Form`, `TextFormField`, `FilledButton` | Dua kolom input (email dan kata sandi), tombol Masuk dengan indikator muat, dan kotak galat di atas form |
| Transaksi | `ListView`, `Row`, `Container` | Dua kartu ringkasan (pemasukan dan pengeluaran) dan daftar transaksi berbentuk kartu |
| Tambah Transaksi | `Form`, `Wrap` (`ChoiceChip`), `InkWell` | Pilihan jenis dan kategori berbentuk chip, kolom nominal yang hanya menerima angka, dan pemilih tanggal |
| Detail Transaksi | `Column`, `Row`, `Container` | Kartu utama berisi judul dan nominal, serta kartu rincian berisi tanggal, kategori, status, dan jenis |

### 2.2 Tampilan Aplikasi

| Gambar 1. Halaman Login | Gambar 2. Daftar Transaksi |
|:---:|:---:|
| ![Halaman Login](docs/01-login.jpeg) | ![Daftar Transaksi](docs/03-transaksi.jpeg) |

| Gambar 3. Form Tambah Transaksi |
|:---:|
| ![Form Tambah Transaksi](docs/04-tambah.jpeg) |

Kolom input dibatasi lebarnya dengan `ConstrainedBox` (420–480 piksel), dan halaman dapat digulir dengan `SingleChildScrollView` apabila layar pendek. Pengujian tampilan dilakukan pada satu perangkat Android.

---

## 3. State dan Navigasi

### 3.1 Pengelolaan State

State dikelola oleh dua controller GetX:

- **AuthController** menyimpan `accessToken` dan `pesanSesi`, serta status `sedangMasuk`. Controller ini didaftarkan di `main()` sehingga dapat diakses dari seluruh halaman.
- **KegiatanController** menyimpan daftar transaksi, status muat, dan pesan galat. Halaman memantau perubahan state menggunakan widget `Obx`, sehingga tampilan diperbarui secara otomatis.

### 3.2 Alur Navigasi

| Dari | Ke | Metode | Keterangan |
|---|---|---|---|
| Login | Transaksi | `Get.offAllNamed('/daftar')` | Menghapus riwayat halaman Login |
| Transaksi | Detail | `Get.toNamed('/detail', arguments: kegiatan)` | Data ringkas dikirim sebagai argumen, lalu detail lengkap diambil dari API |
| Transaksi | Tambah | `Get.toNamed('/tambah')` | Halaman Tambah mengembalikan nilai `true` apabila penyimpanan berhasil |
| Tambah | Transaksi | `Get.back(result: true)` | Daftar transaksi dimuat ulang |
| Transaksi / Detail | Login | `Get.offAllNamed('/login')` | Dijalankan saat pengguna keluar atau sesi berakhir |

### 3.3 Diagram Alur State dan Navigasi

```
                    ┌─────────────────────────────┐
                    │ AuthController (permanen)   │
                    │ accessToken, pesanSesi      │
                    └──────────────┬──────────────┘
                                   │ dibaca oleh seluruh halaman
   ┌──────────┐  masuk berhasil ┌───▼──────────┐  simpan berhasil  ┌──────────────┐
   │  Login   │───────────────►│  Transaksi   │◄──────────────────│    Tambah    │
   └──────────┘                │ (Kegiatan-   │──── tombol Tambah►│              │
        ▲                      │  Controller) │                   └──────────────┘
        │                      └──────┬───────┘
        │  keluar / sesi berakhir      │ pilih item
        └──────────────────────────────┤
                                       ▼
                                ┌──────────────┐
                                │    Detail    │
                                └──────────────┘
```

Data transaksi disimpan di `KegiatanController` selama aplikasi berjalan. Data tersebut dimuat ulang dari API setiap kali halaman Transaksi dibuka, ditarik ke bawah, atau setelah transaksi baru berhasil disimpan.

---

## 4. Daftar Endpoint

Base URL diatur melalui parameter `--dart-define=API_URL`. Seluruh endpoint kecuali login mengirimkan header `Authorization: Bearer <access_token>`.

| No | Metode | Endpoint | Fungsi | Respons Sukses |
|---|---|---|---|---|
| 1 | POST | `/auth/login` | Autentikasi pengguna (dikirim sebagai form) | 200 OK, berisi `access_token` dan `refresh_token` |
| 2 | GET | `/kegiatan` | Mengambil daftar transaksi | 200 OK, daftar transaksi |
| 3 | GET | `/kegiatan/{id}` | Mengambil detail satu transaksi | 200 OK, satu transaksi |
| 4 | POST | `/kegiatan` | Menambah transaksi baru | 201 Created, transaksi yang dibuat |

---

## 5. Autentikasi dan Penanganan Galat

### 5.1 Alur Autentikasi

1. Pengguna memasukkan email dan kata sandi pada halaman Login.
2. Aplikasi mengirim permintaan `POST /auth/login`.
3. Server mengembalikan `access_token` dan `refresh_token`. Keduanya disimpan di penyimpanan terenkripsi (Keystore pada Android).
4. Setiap permintaan data menyertakan header `Authorization: Bearer <access_token>`.
5. Apabila server merespons 401 pada permintaan yang memakai token, aplikasi menghapus sesi dan mengembalikan pengguna ke halaman Login dengan pesan sesi berakhir.

Permintaan login yang gagal karena kata sandi salah juga menghasilkan 401. Namun, pesan yang ditampilkan adalah "Email atau password salah", karena permintaan login tidak menggunakan token.

| Gambar 4. Galat Kredensial pada Halaman Login |
|:---:|
| ![Galat kredensial](docs/02-login-salah.jpeg) |

### 5.2 Hasil Pengujian Skenario Galat

| No | Skenario | Cara Pengujian | Pesan yang Tampil | Hasil |
|---|---|---|---|---|
| 1 | Tanpa koneksi | Layanan API dihentikan | "Tidak ada koneksi ke server. Periksa internet kamu." | Sesuai |
| 2 | Server bermasalah | Layanan MySQL dihentikan | "Server sedang bermasalah (500). Coba lagi nanti." | Sesuai |
| 3 | Token kedaluwarsa | Masa berlaku token diatur 1 menit, lalu ditunggu 70 detik | "Sesi kamu sudah berakhir. Silakan masuk lagi." | Sesuai |
| 4 | Server tidak merespons | Alamat API diatur ke alamat yang salah, batas waktu 10 detik | "Server tidak merespons (...). Coba lagi sebentar lagi." | Sesuai |

Pada halaman Transaksi dan Detail tersedia tombol **Coba lagi** untuk mengulang permintaan setelah galat jaringan atau galat server.

---

## 6. Kesimpulan dan Keterbatasan

### 6.1 Kesimpulan

Aplikasi telah berhasil melakukan autentikasi, menyimpan token secara aman, menampilkan daftar dan detail transaksi dari API, menambah transaksi baru, serta menangani empat skenario galat sesuai dengan yang diharapkan.

### 6.2 Keterbatasan

1. Pengujian tampilan dilakukan pada satu perangkat Android dan belum mencakup ukuran layar lain.
2. Refresh token sudah disimpan, tetapi belum digunakan untuk memperpanjang sesi secara otomatis. Ketika access token habis, pengguna diminta untuk masuk kembali.
3. Aplikasi belum memiliki pengujian otomatis (unit test atau widget test). Pengujian dilakukan secara manual berdasarkan skenario pada Bagian 5.2.