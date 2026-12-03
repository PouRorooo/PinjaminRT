# Pinjam.In RT

Aplikasi mobile peminjaman barang inventaris RT berbasis **Flutter** (Mode Lokal / Offline-First dengan `SharedPreferences`), disusun sesuai dokumen spesifikasi UI/UX & Analisis Kebutuhan mata kuliah Pemrograman Bergerak.

## Fitur Utama
- **Autentikasi & 2 Peran (`Warga` & `Pengurus RT`)**: Login dengan nomor WhatsApp & kata sandi, daftar warga baru, serta tombol cepat mode demo.
- **Alur Warga**:
  - **Beranda**: Ringkasan pinjaman aktif, pengingat H-1, stok tersedia, dan katalog singkat.
  - **Katalog Barang**: Pencarian, filter kategori (`Semua`, `Kursi`, `Meja`, `Perlengkapan`), dan filter ketersediaan.
  - **Kalender Booking (`table_calendar`)**: Pemilihan rentang tanggal pinjam & kembali dengan deteksi bentrok jadwal otomatis.
  - **Riwayat & Detail Peminjaman**: Pelacakan status dan dokumentasi foto kondisi barang.
- **Alur Pengurus RT**:
  - **Dasbor**: Ringkasan permintaan menunggu, barang sedang dipinjam, total aset, dan barang dalam perbaikan.
  - **Permintaan**: Setujui, tolak (dengan alasan), tandai diambil, dan konfirmasi pengembalian.
  - **Kelola Inventaris**: Tambah, ubah stok/kondisi, dan hapus barang inventaris RT.
- **Interaksi Hardware**:
  - **Kamera & Galeri (`image_picker`)**: Dokumentasi `fotoAwal` dan `fotoAkhir` dengan kompresi gambar dan penyimpanan lokal.
  - **Getar (`HapticFeedback`)**: Umpan balik getar saat pengajuan terkirim, disetujui, dan foto disimpan.
  - **Berbagi (`share_plus`)**: Share sheet Android ke WhatsApp dengan fallback otomatis ke clipboard.
  - **Notifikasi Lokal H-1 (`flutter_local_notifications`)**: Pengingat H-1 sebelum batas pengembalian + tombol simulasi di halaman Notifikasi.

## Akun Demo Bawaan
- **Warga**: `081234567890` | Sandi: `123456`
- **Pengurus RT**: `081298765432` | Sandi: `123456`

## Cara Menjalankan di Android Studio
1. Pastikan **Flutter SDK** sudah terpasang dan terdaftar di PATH.
2. Buka folder `pinjam_in_rt` di Android Studio (atau terminal di dalam folder ini).
3. Jalankan perintah berikut untuk melengkapi file platform Android/Gradle dan mengunduh dependensi:
   ```bash
   flutter create . --project-name pinjam_in_rt --org com.example
   flutter pub get
   ```
4. Pilih emulator/perangkat Android (minimum Android 8.0 / API 26) lalu klik **Run**.
