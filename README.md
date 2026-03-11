# 📒 Catatan Harian (v1.0.1)

Aplikasi Catatan Harian sederhana namun bertenaga yang dibangun menggunakan **Flutter** dan **SQLite**. Aplikasi ini dirancang untuk kemudahan penggunaan, performa cepat, dan dukungan offline penuh.

## ✨ Fitur Utama
- **CRUD Lengkap:** Tambah, baca, edit, dan hapus catatan dengan mudah.
- **Pencarian Real-time:** Cari catatan Anda berdasarkan judul atau isi secara instan.
- **Dukungan Offline:** Data disimpan secara lokal menggunakan database SQLite.
- **Deteksi Jaringan:** Banner pintar yang muncul otomatis saat koneksi terputus/tersambung.
- **Efek Visual Premium:** 
  - Shimmer loading effect ala aplikasi modern.
  - Animasi transisi halaman yang halus (Zoom & Fade).
  - Splash screen dengan animasi logo dan kutipan acak.
- **Halaman Pengaturan:** Informasi aplikasi lengkap dengan identitas versi.

## 🛠️ Teknologi yang Digunakan
- **Framework:** Flutter
- **Database:** SQLite (`sqflite` & `path`)
- **Visual:** `shimmer`
- **Networking:** `connectivity_plus`
- **Assets:** Custom PNG Logo

## 🚀 Cara Menjalankan Project
1. Clone repository ini.
2. Jalankan `flutter pub get` di terminal.
3. Hubungkan perangkat Android/iOS atau jalankan emulator.
4. Jalankan perintah `flutter run`.

## 📦 Build untuk Produksi
Untuk membuat paket aplikasi (Android App Bundle) yang siap diunggah ke Play Store:
```sh
flutter build appbundle
```

---
Dibuat dengan ❤️ oleh [Rafael Paulus Sitompul]
