# TabungKu Getx: Integrasi Aplikasi Mobile dengan REST API Berautentikasi Token

## Data Mahasiswa

| **Keterangan** | **Informasi** |
|---|---|
| **Nama** | Angga Aditya Nugraha |
| **NIM** | 20240801165 |
| **Mata kuliah** | TI505 – Pemrograman Mobile |
| **Tugas** | Pertemuan 14 – Integrasi Aplikasi TabungKu Mobile dengan REST API Berautentikasi Token |
| **Nama Proyek** | TabungKu Getx |

## Ringkasan

Proyek ini menghubungkan aplikasi Flutter **TabungKu Mobile** ke **REST API TabungKu Cloud** (FastAPI) yang dilindungi token JWT. Data transaksi tidak lagi disimpan di HP. Semua data diambil dan dikirim ke server, dan hanya pengguna yang sudah login yang bisa mengaksesnya.

Fitur yang dikerjakan:

- **Login** dengan email dan password. Token JWT disimpan dengan aman di HP.
- **Daftar transaksi** dari API (`GET /kegiatan`).
- **Detail transaksi** dari API (`GET /kegiatan/{id}`).
- **Tambah transaksi** ke API (`POST /kegiatan`).
- **Penanganan galat**: tanpa koneksi, server tidak merespons, server bermasalah (500), dan sesi berakhir (token kedaluwarsa).

## Teknologi yang Digunakan

| Bagian | Teknologi | Fungsi |
|---|---|---|
| Aplikasi | Flutter (Dart) | Membuat tampilan aplikasi Android, iOS, dan Windows dari satu kode |
| State dan navigasi | GetX (`get`) | Menyimpan status aplikasi dan berpindah antarhalaman |
| Komunikasi API | `http` | Mengirim permintaan `GET`, `POST` ke server |
| Penyimpanan token | `flutter_secure_storage` | Menyimpan token JWT secara terenkripsi |
| Backend | FastAPI (Python) | Menyediakan REST API |
| Database | MySQL 8.4 | Menyimpan akun dan transaksi |
| Lingkungan server | Docker Compose | Menjalankan API, MySQL, dan Adminer dalam container |

## Istilah Penting

| Istilah | Penjelasan singkat |
|---|---|
| **API** | Penghubung antara aplikasi dan server. Aplikasi meminta data lewat API, lalu server membalas. |
| **REST API** | Gaya API yang memakai alamat (*endpoint*) untuk setiap jenis data, misalnya `/kegiatan`, dan metode HTTP seperti `GET` (ambil), `POST` (tambah). |
| **Endpoint** | Satu alamat di API yang memiliki fungsi tertentu, misalnya `POST /auth/login`. |
| **JSON** | Format teks untuk pertukaran data antara server dan aplikasi, bentuknya `{"nama": "Makan siang"}`. |
| **Base URL** | Bagian awal alamat API, misalnya `http://192.168.0.100:8000`. Endpoint ditulis setelahnya. |
| **Autentikasi** | Proses memastikan siapa yang sedang meminta data, yaitu lewat email dan password. |
| **JWT (JSON Web Token)** | Kode panjang yang dikirim server setelah login. Kode ini membuktikan bahwa pengguna sudah login. |
| **Access token** | JWT yang dipakai untuk setiap permintaan data. Umurnya pendek (15 menit di konfigurasi default). |
| **Refresh token** | JWT berumur lebih panjang (7 hari). Disimpan, tetapi belum dipakai untuk memperpanjang sesi di aplikasi ini. |
| **Bearer** | Jenis token yang dikirim di header `Authorization: Bearer <token>`. |
| **401 Unauthorized** | Server menolak permintaan karena token tidak ada atau sudah kedaluwarsa. |
| **500 Internal Server Error** | Server mengalami masalah di sisi server, misalnya database mati. |
| **GetX** | Kerangka kerja Flutter untuk mengatur state, navigasi, dan dependensi. |
| **Controller (GetX)** | Kelas yang menyimpan state dan logika, misalnya `AuthController`. |
| **Obx** | Widget GetX yang otomatis membangun ulang tampilan saat nilai yang diamati berubah. |
| **Docker** | Alat untuk menjalankan program di dalam *container*, sehingga API dan database berjalan tanpa instalasi manual. |
| **Swagger (`/docs`)** | Halaman di API untuk mencoba setiap endpoint langsung dari browser. |

## Struktur Folder

```
tabungku_getx/
├── backend/              # API FastAPI (salinan pertemuan 10)
├── docker-compose.yml    # MySQL, API, dan Adminer
├── .env                  # konfigurasi API (jangan di-commit)
└── mobile/               # aplikasi Flutter
    └── lib/
        ├── app/          # tema dan rute GetX
        ├── controllers/  # AuthController, KegiatanController
        ├── models/       # Kegiatan dan Tipe
        ├── pages/        # login, daftar, detail, tambah
        └── services/     # ApiService dan TokenStore
```

## Gambaran Arsitektur

```
┌─────────────────────────┐        HTTP + JSON         ┌──────────────────┐        ┌──────────┐
│  Aplikasi Flutter (HP)  │ ─────────────────────────► │  REST API        │ ─────► │  MySQL   │
│                         │ ◄───────────────────────── │  (FastAPI)       │ ◄───── │          │
│  Halaman → Controller   │                            │  /auth, /kegiatan│        │          │
│  → ApiService → Server  │                            └──────────────────┘        └──────────┘
└─────────────────────────┘
```

Aliran satu transaksi:

1. Halaman mengirim perintah ke **controller** (misalnya `KegiatanController.tambah`).
2. Controller memanggil **ApiService**, yang menambahkan token ke header.
3. **ApiService** mengirim permintaan ke server dan menerjemahkan galat menjadi pesan yang ramah.
4. Hasil dikembalikan ke controller, lalu halaman diperbarui otomatis lewat GetX.

## Alur Navigasi

```
Login ──(berhasil)──► Transaksi ──(tekan item)──► Detail
                        │  ▲                        │
                        │  └────(kembali)───────────┘
                        └──(tombol Tambah)──► Tambah ──(simpan)──► kembali ke Transaksi
                        │
                        └──(Keluar atau sesi berakhir)──► Login
```

Pindah halaman memakai `Get.toNamed` dan `Get.offAllNamed`. Data untuk halaman Detail dikirim lewat `arguments`.

## Cara Menjalankan

### 1. Backend

Dari folder `tabungku_getx`:

```bash
docker compose -p tabungku-tugas up -d --build
```

Cek API hidup: buka `http://localhost:8000/health`. Hasilnya JSON dengan `"status":"ok"`. Dokumentasi interaktif ada di `http://localhost:8000/docs`.

### 2. Aplikasi Flutter

Dari folder `tabungku_getx/mobile`:

```bash
flutter pub get
flutter run --dart-define=API_URL=http://192.168.0.100:8000
```

Ganti `192.168.0.100` dengan IP laptop yang satu WiFi dengan HP. Cara mengeceknya: jalankan `ipconfig` di Windows, lalu lihat `IPv4 Address` pada adapter Wi-Fi.

## Konfigurasi Base URL API

Base URL diatur lewat `--dart-define=API_URL=...` saat `flutter run`. Bila tidak diisi, nilai bawaannya `http://10.0.2.2:8000`. Alamat ini khusus **emulator Android** untuk menuju `localhost` di laptop, jadi tidak bisa dipakai di HP asli.

| Perangkat | Nilai `API_URL` |
|---|---|
| Emulator Android | `http://10.0.2.2:8000` (bawaan, tidak perlu diisi) |
| HP asli (satu WiFi dengan laptop) | `http://IP-LAPTOP:8000` |
| Windows / Chrome di laptop yang sama | `http://localhost:8000` |

Nilai ini didefinisikan di `lib/services/api_service.dart`.

## Alur Autentikasi

1. Pengguna mengisi email dan password di halaman **Login**.
2. Aplikasi mengirim `POST /auth/login` dalam bentuk form. Field `username` berisi email, dan `password` berisi password.
3. Server memeriksa password. Kalau benar, server membalas `access_token` dan `refresh_token`.
4. Token disimpan lewat `TokenStore` di penyimpanan terenkripsi (`flutter_secure_storage`): Keystore di Android dan Keychain di iOS.
5. Setiap permintaan data (`GET /kegiatan`, `GET /kegiatan/{id}`, `POST /kegiatan`) membawa header `Authorization: Bearer <token>`.
6. Saat pengguna menekan **Keluar**, atau server menolak token (401), token dihapus lalu pengguna kembali ke halaman Login.

Catatan: password salah juga membalas 401, tetapi aplikasi menampilkannya sebagai "Email atau password salah", bukan sesi berakhir.

## Penanganan Galat

| Skenario | Pesan yang tampil | Cara menguji |
|---|---|---|
| Tanpa koneksi / API mati | "Tidak ada koneksi ke server. Periksa internet kamu." | `docker compose -p tabungku-tugas stop api` |
| Server tidak merespons (batas waktu 10 detik) | "Server tidak merespons (...). Coba lagi sebentar lagi." | Alamat API salah, misalnya `10.0.2.2` di HP asli |
| Server bermasalah (500) | "Server sedang bermasalah (500). Coba lagi nanti." | `docker compose -p tabungku-tugas stop mysql` |
| Token kedaluwarsa (401) | "Sesi kamu sudah berakhir. Silakan masuk lagi." lalu kembali ke Login | Ubah `ACCESS_TOKEN_MENIT=1` di `.env`, tunggu 70 detik |

Pada halaman Transaksi dan Detail tersedia tombol **Coba lagi** untuk mengulang permintaan.

## Hasil Pengujian Skenario Galat

| Skenario | Hasil |
|---|---|
| Tanpa koneksi (API dihentikan) | Sesuai |
| Server bermasalah (MySQL dihentikan) | Sesuai, muncul "Server sedang bermasalah (500)" |
| Token kedaluwarsa | Sesuai |

## Catatan Pengembangan

- Aplikasi ini sengaja dibuat ramping dan hanya memuat fitur yang diminta soal. Data tidak disimpan lokal (tidak ada SQLite).
- Tipe **Tanpa uang** dan tombol **Keluar** ditambahkan untuk melengkapi alur tiga tipe transaksi dan penghapusan sesi.
- Refresh token sudah disimpan, tetapi belum dipakai untuk memperpanjang sesi secara otomatis. Saat token habis, pengguna diminta login ulang.

## Akun Uji

Akun yang dipakai saat pengujian: `angga@contoh.id` dengan password `rahasia123`. Akun ini dibuat lewat `POST /auth/register` di Swagger.

## Demo

Rekaman demo alur login sampai menampilkan data (login, daftar transaksi, detail, dan tambah transaksi):

[Tonton rekaman demo](https://drive.google.com/file/d/1l4fzesNFM7Uc60ODjGLIh07LjKVUa8g-/view?usp=sharing)