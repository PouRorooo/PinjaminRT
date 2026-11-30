<div align="center">

# 🏠 Pinjam.In RT

**Inventaris RT dalam Satu Genggaman**

Aplikasi mobile untuk peminjaman barang inventaris warga RT — dari katalog, booking tanggal, persetujuan pengurus, hingga pengingat pengembalian dan dokumentasi foto kondisi barang.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black)
![Android](https://img.shields.io/badge/Android-8.0%2B-3DDC84?logo=android&logoColor=white)
![Status](https://img.shields.io/badge/status-dalam%20pengembangan-orange)

</div>

---

## 📖 Tentang Proyek

Proyek ini merupakan tugas mata kuliah **Pemrograman Bergerak**.

| | |
|---|---|
| **Nama** | Audivo Seftutiano Freza |
| **NIM** | 2505101081P |
| **Kelas** | 7E |
| **Dosen Pengampu** | Moch Yusuf Asyhari, S.Tr.Kom., M.Kom. |

## 🎯 Latar Belakang

Di hampir setiap RT terdapat barang milik bersama yang dibeli dari kas warga, seperti tenda, kursi plastik, meja, dan terpal. Barang ini sangat berguna untuk hajatan, duka cita, atau kegiatan warga. Namun, proses peminjamannya sering masih manual: warga bertanya lewat WhatsApp atau datang ke rumah pengurus, sementara pengurus mengandalkan ingatan atau buku catatan.

**Masalah yang muncul:**

- Jadwal peminjaman bentrok
- Barang lupa dikembalikan
- Kondisi barang tidak tercatat saat keluar dan masuk
- Pengurus sungkan menagih ke tetangga sendiri

Akibatnya barang lebih cepat rusak atau hilang, dan hubungan antarwarga dapat terganggu. Pinjam.In RT hadir sebagai **pihak ketiga yang netral** untuk mengatasi masalah tersebut.

### Rumusan Masalah

1. Bagaimana warga mengecek ketersediaan barang tanpa bertanya satu per satu?
2. Bagaimana mencegah jadwal peminjaman bentrok?
3. Bagaimana mengingatkan pengembalian tanpa membuat canggung?

### Tujuan Aplikasi

- Menyediakan katalog dan status barang yang selalu terbarui
- Mempermudah pengajuan dan persetujuan peminjaman
- Mengingatkan pengembalian serta menyimpan riwayat dan foto kondisi barang

## ✨ Fitur Utama

| Fitur | Deskripsi |
|---|---|
| 📦 **Katalog Aset** | Daftar barang RT dengan status *Tersedia*, *Dipinjam*, atau *Dalam Perbaikan*, lengkap dengan pencarian dan filter kategori |
| 📅 **Kalender Booking** | Pilih tanggal mulai dan selesai langsung dari layar HP; bentrok jadwal terdeteksi otomatis |
| ✅ **Persetujuan** | Pengurus menerima notifikasi dan menekan *Setujui* atau *Tolak* |
| 🔔 **Pengingat** | Notifikasi otomatis H-1 sebelum batas pengembalian |
| 📷 **Foto Kondisi** | Dokumentasi kondisi barang saat diambil dan saat dikembalikan |
| 🧾 **Riwayat** | Catatan peminjaman tersimpan secara digital |
| 📳 **Haptic & Berbagi** | Getar sebagai konfirmasi aksi, dan berbagi rincian pinjaman ke WhatsApp lewat share sheet |

## 👥 Peran Pengguna

**Warga (Peminjam)**
- Melihat katalog dan ketersediaan barang
- Memilih tanggal dan mengajukan peminjaman
- Menerima pengingat pengembalian
- Melihat riwayat pinjam pribadi

**Pengurus RT (Admin)**
- Mengelola daftar barang / inventaris
- Menyetujui atau menolak pengajuan
- Memantau status barang
- Mengonfirmasi pengembalian

## 🔄 Alur Sistem

```mermaid
flowchart TD
    A([Mulai]) --> B[Warga membuka aplikasi]
    B --> C[Memilih barang]
    C --> D[Memilih tanggal pinjam]
    D --> E[Mengajukan peminjaman]
    E --> F[Sistem kirim notifikasi ke Pengurus]
    F --> G{Pengurus setuju?}
    G -- Tidak --> H[Sistem kirim notifikasi penolakan]
    H --> C
    G -- Ya --> I[Aplikasi mencatat barang & tanggal di logbook]
    I --> J[Status barang menjadi 'Dipinjam']
    J --> K[Notifikasi pengingat H-1 pengembalian]
    K --> L[Warga mengembalikan barang & Pengurus konfirmasi di aplikasi]
    L --> M([Selesai])
```

### Perbandingan Manual vs Aplikasi

| Aspek | Sistem Manual | Dengan Pinjam.In RT |
|---|---|---|
| Cek ketersediaan | Tanya lewat WhatsApp / datang ke rumah pengurus | Lihat katalog dan status barang langsung di HP |
| Jadwal | Lisan atau chat, rawan bentrok | Kalender booking, bentrok terdeteksi otomatis |
| Persetujuan | Menunggu balasan pengurus | Pengurus menekan setuju atau tolak |
| Pengingat | Tidak ada, bergantung ingatan | Notifikasi otomatis H-1 |
| Kondisi barang | Tidak terdokumentasi | Foto saat dipinjam dan dikembalikan |
| Pencatatan | Buku kertas, mudah hilang | Riwayat digital tersimpan rapi |

## 🎨 Desain UI/UX

Desain dibuat dengan **Figma** menggunakan frame **390 × 844 px** (ukuran perangkat Android kelas menengah).

🔗 [Lihat desain di Figma](https://www.figma.com/design/2UhXsfEf8JOpPj46j8iN9V/Untitled?node-id=2-6158&t=r4o2olWIEeRQVzp7-1)

**Layar utama:**

1. **Welcome Page** — memperkenalkan nilai aplikasi dan mengarahkan ke login
2. **Login** — autentikasi dua peran dengan nomor WhatsApp dan kata sandi
3. **Beranda** — ringkasan pinjaman aktif, stok tersedia, pengingat H-1, dan katalog singkat
4. **Katalog** — pencarian dan filter berdasarkan kategori, spesifikasi, serta ketersediaan
5. **Profil** — kelola akun, notifikasi, dan peran
6. **Ubah Profil**
7. **Ubah Sandi**

> Rancangan untuk peran Pengurus masih dalam tahap pengembangan.

<!-- Tambahkan screenshot di sini, contoh:
<p align="center">
  <img src="docs/screenshots/welcome.png" width="200" />
  <img src="docs/screenshots/login.png" width="200" />
  <img src="docs/screenshots/katalog.png" width="200" />
</p>
-->

## 🧭 Struktur Navigasi

| Alur | Route / Layar | Akses | Tujuan |
|---|---|---|---|
| Awal | Welcome → Login / Daftar | Publik | Memperkenalkan aplikasi dan autentikasi |
| Warga | Beranda · Katalog · Peminjaman · Profil | Warga | Empat tujuan utama lewat *bottom navigation* |
| Pengajuan | Detail Barang → Pengajuan → Berhasil | Warga | Alur linear hingga pengajuan terkirim |
| Riwayat | Peminjaman → Detail Peminjaman | Warga | Melihat status, foto kondisi, dan riwayat |
| Pengurus | Dasbor · Permintaan · Kelola Inventaris | Pengurus | Memantau, menyetujui, dan mengelola inventaris |
| Akun | Profil → Ubah Profil / Ubah Sandi / Notifikasi | Keduanya | Pengaturan akun dan preferensi |
| Notifikasi | Daftar Notifikasi → Detail Peminjaman | Keduanya | *Deep link* dari pengingat ke pinjaman terkait |

## 🛠️ Teknologi

| Komponen | Pilihan | Fungsi |
|---|---|---|
| Framework | Flutter | Membangun antarmuka dari satu kode untuk Android dan iOS |
| Autentikasi | Firebase Auth (2 peran) | Login warga dan pengurus, pembeda hak akses |
| Database | Cloud Firestore | Menyimpan barang, peminjaman, dan riwayat |
| Notifikasi | FCM + `flutter_local_notifications` | Notifikasi status dan pengingat lokal H-1 |
| Foto | Kamera + penyimpanan | Dokumentasi kondisi barang |
| Kalender | `table_calendar` | Pemilihan tanggal booking |
| Desain UI | Figma | Prototipe tampilan sebelum coding |
| IDE | Android Studio | Menulis kode dan menguji aplikasi |

## 🗄️ Rancangan Data

| Entitas | Atribut Utama | Fungsi |
|---|---|---|
| **Users** | `id`, `nama`, `nomor WhatsApp`, `alamat`, `rt`, `role`, `verified`, `joinedAt`, `totalLoans` | Identitas warga dan pengurus; `role` menentukan hak akses |
| **Items** | `id`, `nama`, `kategori`, `total`, `reserved`, `kondisi`, `lokasi`, `maxPerLoan`, `deskripsi`, `art` | Inventaris RT dan batas peminjaman |
| **Loans** | `id`, `userId`, `itemId`, `jumlah`, `tglMulai`, `tglSelesai`, `status`, `keperluan`, `catatan`, `fotoAwal`, `fotoAkhir`, `createdAt`, `updatedAt` | Transaksi peminjaman beserta riwayat status |
| **Notifications** | `id`, `userId`, `title`, `body`, `type`, `loanId`, `read`, `createdAt` | Pengingat dan kabar status di dalam aplikasi |

> Pada **versi sederhana (prototipe awal)**, skema dipersingkat: `Users (id, nama)`, `Items (id, nama, jumlah, status)`, dan `Loans (id, itemId, userId, tglMulai, tglSelesai, status, fotoAwal, fotoAkhir)`.

## 📱 Interaksi Hardware

### 📷 Kamera — Dokumentasi Kondisi
Kamera dipakai dua kali dalam satu siklus pinjaman:

1. **Saat pengambilan** → foto kondisi awal disimpan di `fotoAwal`
2. **Saat pengembalian** → foto kondisi akhir disimpan di `fotoAkhir`

Detail implementasi:
- Akses kamera menggunakan package `camera` atau `image_picker`
- Gambar dikompresi sebelum diunggah ke Firebase Storage
- Jika izin kamera ditolak, pengguna tetap dapat memilih foto dari galeri
- Jika tidak ada foto, pengajuan tetap diproses, namun pengurus melihat penanda bahwa dokumentasi belum lengkap

### 📳 Getar (Haptic Feedback) & Berbagi
- **Getar** sebagai konfirmasi non-visual saat pengajuan terkirim, pengurus menyetujui, dan foto berhasil disimpan
- **Berbagi** memakai *share sheet* Android untuk mengirim ID dan rincian pinjaman ke WhatsApp; jika tidak tersedia, teks disalin ke *clipboard*

## 📋 Kebutuhan Perangkat

- **Platform:** Android (iOS opsional)
- **Versi minimum:** Android 8.0 ke atas
- **RAM:** minimum 2 GB
- Kamera belakang untuk foto kondisi barang
- Koneksi internet untuk sinkronisasi dan notifikasi
- Izin notifikasi dan kamera diaktifkan

## ⚠️ Batasan Versi Sederhana

- Foto tersimpan di HP peminjam, sehingga pengurus belum dapat melihatnya dari perangkat lain
- Pemilihan peran lewat tombol cocok untuk prototipe, bukan untuk keamanan penuh
- **Pengembangan lanjutan:** penyimpanan cloud dan login berbasis peran

## 🚀 Instalasi & Menjalankan

> Pastikan [Flutter SDK](https://docs.flutter.dev/get-started/install) dan Android Studio sudah terpasang.

```bash
# 1. Clone repository
git clone https://github.com/<username>/<nama-repo>.git
cd <nama-repo>

# 2. Install dependensi
flutter pub get

# 3. Hubungkan ke Firebase (jika sudah menggunakan Firebase)
#    - Buat project di Firebase Console
#    - Tambahkan google-services.json ke android/app/
#    atau gunakan: flutterfire configure

# 4. Jalankan aplikasi
flutter run
```

## 🎯 Target Keberhasilan

- Pengajuan pinjam selesai dalam **kurang dari 1 menit**
- Pengembalian tepat waktu meningkat setelah menggunakan aplikasi

## 🗺️ Roadmap

- [x] Analisis kebutuhan & spesifikasi
- [x] Rancangan UI/UX di Figma (layar warga)
- [ ] Rancangan UI peran Pengurus
- [ ] Implementasi autentikasi (Firebase Auth)
- [ ] Katalog & kalender booking
- [ ] Alur pengajuan & persetujuan
- [ ] Notifikasi pengingat H-1
- [ ] Foto kondisi (kamera) & penyimpanan cloud
- [ ] Riwayat peminjaman
- [ ] Pengujian & perilisan

## 📄 Lisensi

Proyek ini dibuat untuk keperluan akademik mata kuliah Pemrograman Bergerak.

---

<div align="center">

Dibuat dengan ❤️ oleh **Audivo Seftutiano Freza** · 2505101081P · 7E

</div>
