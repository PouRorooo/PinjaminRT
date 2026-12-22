::: title
LAPORAN UAS
PEMROGRAMAN BERGERAK (PB26)
:::

::: subtitle
PinjamRT
:::

::: center
Aplikasi Pinjam-Meminjam Inventaris RT
:::

| Identitas | Keterangan |
|---|---|
| **Nama** | Audivo Seftutiano Freza |
| **NIM** | 2505101081P |
| **Kelas** | 7E |
| **Mata Kuliah** | Pemrograman Bergerak (PB26) |
| **Dosen Pengampu** | Moch Yusuf Asyhari, S.Tr.Kom., M.Kom. |
| **Program Studi** | [Nama Program Studi] |
| **Repositori** | https://github.com/PouRorooo/PinjaminRT |

::: center
UNIVERSITAS PGRI MADIUN
2026
:::

::: pagebreak

## Rubrik Penilaian

**CPL 10:** Mampu merancang dan mengembangkan solusi komputasional untuk
berbagai tantangan di bidang teknologi informasi dan komunikasi.

| Sub-CPMK | Nomor Soal | Skor |
|---|---|---|
| Mengembangkan aplikasi bergerak menggunakan bahasa pemrograman dan framework yang sesuai (seperti Kotlin, Java, Flutter, atau React Native). | 1 | 80 |
| Mempersiapkan publikasi aplikasi bergerak yang telah dibangun sesuai aturan dan ketentuan komunitas yang berlaku. | 2 | 20 |

| No | Soal | Bobot (%) |
|---|---|---|
| 1 | Kembangkan aplikasi bergerak menggunakan bahasa pemrograman dan framework yang sesuai dengan perancangan pada tugas/UTS sebelumnya (seperti Kotlin, Java, Flutter, atau React Native). | 80 |
| 2 | Persiapkan dokumen publikasi aplikasi bergerak yang telah dibangun sesuai aturan dan ketentuan komunitas yang berlaku. | 20 |

## Ringkasan Pengerjaan

Aplikasi **PinjamRT** dikembangkan menggunakan **Flutter (Dart)** dan
**Firebase** untuk mengelola peminjaman inventaris barang di lingkungan RT.
Kode sumber tersedia di https://github.com/PouRorooo/PinjaminRT dan berkas
APK release (51,8 MB) dilampirkan pada pengumpulan eLMA.

Laporan ini terdiri atas dua bagian sesuai rubrik: **Jawaban Soal 1** berisi
pengembangan aplikasi bergerak, dan **Jawaban Soal 2** berisi dokumen
publikasi aplikasi sesuai aturan dan ketentuan komunitas yang berlaku
(Google Play).

---

## Jawaban Soal 1 (Bobot 80%)

### 1.1 Deskripsi Aplikasi

PinjamRT adalah aplikasi bergerak untuk mengelola peminjaman inventaris
barang di lingkungan RT, misalnya kursi, tenda, dan meja. Sebelumnya
pencatatan pinjaman dilakukan secara manual sehingga riwayat dan stok barang
sulit dipantau. PinjamRT menggantikannya dengan pencatatan digital yang
realtime dan dapat diakses dari ponsel.

Aplikasi memiliki dua peran pengguna:

1. **Warga** — melihat katalog barang, mengajukan pinjaman, memantau status
   pinjaman, dan melihat profil.
2. **Pengelola** — mengelola data barang dan menyetujui atau menolak
   pengajuan pinjaman warga.

### 1.2 Kesesuaian dengan Perancangan Tugas/UTS

Aplikasi ini merupakan realisasi rancangan pada tugas/UTS, yaitu aplikasi
pinjam-meminjam inventaris RT dengan dua peran pengguna. Rancangan tersebut
diimplementasikan sebagai berikut:

| Rancangan | Implementasi pada PinjamRT |
|---|---|
| Login warga dan pengelola | Login nomor WhatsApp + kata sandi melalui Firebase Authentication. Akun dibuat manual oleh pengelola; tidak ada pendaftaran publik. |
| Katalog barang inventaris | Koleksi `items` pada Cloud Firestore, tampil realtime dengan pencarian, filter kategori, stok, dan foto barang. |
| Pengajuan pinjaman | Form pengajuan berisi barang, jumlah, tanggal pinjam, tanggal kembali, nama peminjam, dan catatan. |
| Persetujuan pengelola | Halaman detail pinjaman dengan aksi setujui/tolak; status dan stok barang diperbarui otomatis. |
| Riwayat pinjaman | Tab Pinjaman menampilkan seluruh pinjaman dengan filter status dan pencarian. |
| Pengembangan tambahan | Notifikasi pengajuan baru di dalam aplikasi dan notifikasi lokal Android. |

### 1.3 Fitur Utama

| No | Fitur | Keterangan |
|---|---|---|
| 1 | Login nomor WhatsApp | Login memakai nomor WA + kata sandi (Firebase Authentication). Tidak ada pendaftaran publik; akun dibuat manual oleh pengelola. |
| 2 | Katalog barang | Daftar barang realtime dari Firestore, lengkap dengan pencarian, filter kategori, stok, dan foto barang (disimpan sebagai base64 di Firestore, tanpa Firebase Storage). |
| 3 | Pengajuan pinjaman | Warga memilih barang, jumlah, dan tanggal kembali, lalu mengirim pengajuan. |
| 4 | Persetujuan pengelola | Pengelola menyetujui atau menolak pengajuan; status berubah otomatis di sisi warga. |
| 5 | Pinjaman saya | Beranda menampilkan hingga 5 pinjaman aktif/menunggu milik warga. |
| 6 | Notifikasi dalam aplikasi | Badge angka di menu Pinjaman, lonceng di Beranda, dan banner "X pengajuan menunggu persetujuan" untuk pengelola. |
| 7 | Notifikasi HP Android | Notifikasi lokal ("Pengajuan pinjaman baru — Budi mengajukan 2 Kursi") saat aplikasi berjalan di Android 13+. |
| 8 | Profil | Menampilkan nama, alamat (RT/RW), dan peran pengguna. |

### 1.4 Arsitektur Sistem dan Model Data

Aplikasi menggunakan arsitektur client–server: aplikasi Flutter sebagai
client, Firebase Authentication untuk autentikasi, dan Cloud Firestore
sebagai basis data realtime. Perubahan data langsung diterima aplikasi
melalui stream Firestore tanpa perlu memuat ulang halaman.

| Koleksi | Fungsi | Field Utama |
|---|---|---|
| `users` | Data akun warga dan pengelola | `name`, `address`, `role` (`warga` / `pengelola`) |
| `items` | Data barang inventaris | `name`, `category`, `total`, `available`, `imageBase64` |
| `loans` | Data pengajuan dan pinjaman | `itemId`, `itemName`, `userId`, `borrowerName`, `qty`, `note`, `borrowDate`, `returnDate`, `status`, `createdAt` |

Status pinjaman yang digunakan: **Menunggu**, **Disetujui**, **Ditolak**,
**Selesai**, dan **Dibatalkan**. Saat pengajuan disetujui, stok `available`
pada barang berkurang; saat pinjaman selesai atau ditolak, stok dikembalikan.

### 1.5 Teknologi yang Digunakan

- **Bahasa:** Dart
- **Framework:** Flutter (Web, Android)
- **Backend:** Firebase Authentication (Email/Password dengan email internal
  `628xxxx@pinjamrt.app`), Cloud Firestore
- **Notifikasi lokal:** `flutter_local_notifications` 23.0.4
- **Konfigurasi:** `--dart-define-from-file=config/firebase.dev.json`
  (kredensial Firebase tidak ditulis langsung di kode sumber / GitHub)
- **Keamanan data:** Firestore Security Rules berbasis peran; warga hanya
  dapat membaca pinjamannya sendiri, pengelola dapat mengelola seluruh data.

### 1.6 Struktur Proyek

```text
lib/
  main.dart                    # Inisialisasi aplikasi dan Firebase
  auth_gate.dart               # Penentu halaman berdasarkan status login
  auth_session.dart            # Sesi pengguna yang sedang aktif
  login_menu.dart              # Halaman login nomor WhatsApp
  welcome_menu.dart            # Halaman pembuka
  main_shell.dart              # Navigasi utama + badge notifikasi
  menu_utama_warga.dart        # Beranda (ringkasan, pinjaman, katalog)
  menu_katalog.dart            # Katalog barang dan form pengajuan
  menu_pinjaman.dart           # Daftar pinjaman dan filter status
  detail_pinjaman.dart         # Detail pinjaman dan aksi pengelola
  menu_profil.dart             # Profil pengguna
  loan_notification_service.dart # Notifikasi lokal Android
  phone_utils.dart             # Normalisasi nomor WhatsApp
  app_theme.dart               # Warna dan tema aplikasi
```

### 1.7 Alur Penggunaan Aplikasi

1. Warga membuka aplikasi dan login memakai nomor WhatsApp serta kata sandi
   yang dibuatkan oleh pengelola.
2. Beranda menampilkan jumlah unit tersedia, hingga 5 pinjaman aktif, dan
   barang yang siap dipinjam.
3. Warga membuka menu **Katalog**, mencari atau memfilter barang, lalu
   memilih barang yang akan dipinjam.
4. Warga mengisi jumlah, tanggal pinjam, tanggal kembali, nama peminjam, dan
   catatan, kemudian mengirim pengajuan dengan status **Menunggu**.
5. Pengelola menerima badge, lonceng, dan notifikasi pengajuan baru, lalu
   membuka detail untuk menyetujui atau menolak. Stok berkurang saat
   pengajuan disetujui.
6. Warga melihat status terbaru pada tab **Pinjaman**. Setelah barang
   dikembalikan, pengelola menandai pinjaman **Selesai** dan stok bertambah.

### 1.8 Dokumentasi Tampilan

Tangkapan layar berikut diambil dari aplikasi yang berjalan. Sebelum laporan
dikumpulkan, tempel gambar pada kolom **Gambar**.

| No | Layar | Isi yang Ditampilkan | Gambar |
|---|---|---|---|
| 1 | Login | Form nomor WhatsApp dan kata sandi | [Sisipkan screenshot] |
| 2 | Beranda | Unit tersedia, pinjaman aktif, barang siap dipinjam | [Sisipkan screenshot] |
| 3 | Katalog | Daftar barang, pencarian, filter kategori, tombol pinjam | [Sisipkan screenshot] |
| 4 | Pengajuan | Form jumlah, tanggal, nama peminjam, dan catatan | [Sisipkan screenshot] |
| 5 | Pinjaman pengelola | Daftar pengajuan, filter status, badge notifikasi | [Sisipkan screenshot] |

### 1.9 Cara Menjalankan dan Membangun APK

Menjalankan aplikasi pada perangkat atau emulator:

```bash
flutter pub get
flutter run --dart-define-from-file=config/firebase.dev.json
```

Membangun APK release:

```bash
flutter build apk --release --dart-define-from-file=config/firebase.dev.json
```

### 1.10 Tautan dan Berkas

- **Kode sumber:** https://github.com/PouRorooo/PinjaminRT
- **APK release:** `app-release.apk` (51,8 MB), dilampirkan pada eLMA
  (tidak di-commit ke GitHub karena berkas `.apk` di-ignore)
- **Konfigurasi Firebase:** `config/firebase.dev.json` (tidak di-commit)

---

## Jawaban Soal 2 (Bobot 20%)

### Dokumen Publikasi Aplikasi Bergerak (Android / Google Play)

Dokumen ini menyiapkan seluruh materi dan persyaratan publikasi aplikasi
PinjamRT di Google Play Store sesuai **Kebijakan Developer Google Play**
(Developer Program Policies), **Persyaratan Aset Listing**, dan
**Ketentuan Data Safety** yang berlaku.

### 2.1 Identitas Aplikasi

| Aturan Google Play | Isian PinjamRT |
|---|---|
| Nama aplikasi (maks. 30 karakter) | `PinjamRT` |
| Package name (unik, tidak boleh diawali `com.example`) | `id.ac.unipma.pinjamrt` (rencana; saat ini masih `com.example.pinjam_rt` dan **harus diganti** sebelum rilis) |
| Versi | `1.0.0+1` (versionName 1.0.0, versionCode 1) |
| Kategori | Tools / House & Home |
| Jenis konten | Aplikasi (bukan game) |
| Bahasa utama | Indonesia |
| Alamat email pengembang | email aktif pemilik akun |

### 2.2 Teks Listing

**Judul (maks. 30 karakter):**

```text
PinjamRT
```

**Deskripsi singkat (maks. 80 karakter):**

```text
Pinjam barang inventaris RT dengan mudah: ajukan, setujui, pantau.
```

**Deskripsi lengkap (maks. 4000 karakter):**

```text
PinjamRT adalah aplikasi pinjam-meminjam inventaris RT yang praktis dan
tertata. Warga dapat melihat katalog barang yang tersedia, mengajukan
pinjaman, dan memantau status pinjaman tanpa harus mencatat manual.

Fitur utama:
• Katalog barang realtime lengkap dengan kategori, stok, dan foto barang
• Pengajuan pinjaman dengan jumlah barang dan tanggal kembali
• Persetujuan atau penolakan pengajuan oleh pengelola
• Pemantauan pinjaman aktif langsung dari Beranda
• Notifikasi pengajuan baru di dalam aplikasi dan di perangkat Android
• Login aman memakai nomor WhatsApp dan kata sandi

Akun dibuat oleh pengelola RT, sehingga aplikasi ini dikhususkan untuk
warga dan pengelola RT yang terdaftar. Tidak ada iklan dan tidak ada
pembelian di dalam aplikasi.
```

### 2.3 Aset Publikasi yang Wajib Disiapkan

| Aset | Ketentuan Google Play | Status PinjamRT |
|---|---|---|
| Ikon aplikasi | PNG 32-bit, 512 × 512 piksel, tanpa sudut membulat | ✅ Ikon khusus PinjamRT (dari logo yang diberikan) sudah dipasang pada Android (adaptive icon), iOS, dan web; aset unggahan Play Store tersedia di `assets/icon/play_store_icon_512.png` |
| Feature graphic | JPEG/PNG 24-bit, 1024 × 500 piksel | ⚠️ Belum ada; perlu dibuat |
| Tangkapan layar ponsel | Minimal 2, maksimal 8; JPEG/PNG 24-bit; sisi 320–3840 piksel; rasio 16:9 atau 9:16 | ⚠️ Ambil 5 layar pada bagian 1.8 |
| Tangkapan layar tablet | Opsional (disarankan untuk mendukung tablet) | Opsional |
| Video pratinjau | Opsional, tautan YouTube | Tidak wajib |
| Kebijakan privasi | Wajib berupa URL publik yang dapat diakses | ⚠️ Perlu di-host (mis. GitHub Pages) memakai teks pada 2.4 |

### 2.4 Kebijakan Privasi (Teks Siap Pakai)

```text
KEBIJAKAN PRIVASI APLIKASI PINJAMRT
Terakhir diperbarui: [tanggal]

PinjamRT ("Aplikasi") dikelola oleh pengelola RT [nama RT/RW] untuk keperluan
pencatatan pinjam-meminjam inventaris warga. Kebijakan ini menjelaskan data
apa yang dikumpulkan dan bagaimana data tersebut digunakan.

1. Data yang Dikumpulkan

   a. Nama lengkap
   b. Alamat (RT/RW)
   c. Nomor WhatsApp
   d. Data pengajuan dan riwayat pinjaman (barang, jumlah, tanggal kembali,
      status persetujuan)
   e. Foto barang yang diunggah oleh pengelola.

   Kata sandi disimpan dalam bentuk hash oleh Firebase Authentication dan
   tidak dapat dibaca oleh pengelola.

2. Cara Penggunaan Data

   Data digunakan hanya untuk menampilkan profil, memproses pengajuan
   pinjaman, serta menampilkan status persetujuan dan notifikasi kepada
   pengguna yang berhak.

3. Penyimpanan dan Keamanan

   Data disimpan di Cloud Firestore dan Firebase Authentication (Google
   Cloud) serta dienkripsi saat dikirim melalui HTTPS/TLS. Akses data diatur
   berdasarkan peran (warga hanya dapat membaca data pinjaman miliknya
   sendiri; pengelola dapat membaca dan mengelola seluruh data pinjaman).

4. Pembagian Data

   Kami tidak menjual, menyewakan, atau membagikan data pribadi kepada pihak
   ketiga. Data hanya diproses oleh penyedia layanan infrastruktur, yaitu
   Google Firebase, sesuai ketentuan Google.

5. Hak Pengguna

   Pengguna dapat meminta akses, perbaikan, atau penghapusan data dengan
   menghubungi pengelola RT melalui [email/WhatsApp pengelola]. Permintaan
   penghapusan akun akan ditindaklanjuti paling lambat 7 hari kerja.

6. Perubahan Kebijakan

   Perubahan kebijakan akan diumumkan di halaman ini.

Kontak: [nama pengelola] — [email] — [nomor WhatsApp]
```

### 2.5 Formulir Keamanan Data (Data Safety)

| Pertanyaan Google Play | Jawaban PinjamRT |
|---|---|
| Apakah aplikasi mengumpulkan data pengguna? | Ya |
| Data yang dikumpulkan | Nama, alamat, nomor telepon, riwayat aktivitas dalam aplikasi (data pinjaman), foto |
| Apakah data dibagikan ke pihak ketiga? | Tidak |
| Apakah data dienkripsi saat transit? | Ya (HTTPS/TLS) |
| Apakah pengguna dapat meminta data dihapus? | Ya, melalui pengelola RT |
| Apakah aplikasi memakai ID iklan? | Tidak |
| Apakah ada pembelian dalam aplikasi? | Tidak |

### 2.6 Izin Aplikasi dan Justifikasinya

| Izin | Alasan |
|---|---|
| `INTERNET` | Mengakses Firebase Authentication dan Cloud Firestore |
| `POST_NOTIFICATIONS` | Menampilkan notifikasi lokal pengajuan pinjaman baru di Android 13+ (diminta dengan dialog persetujuan pengguna) |

Aplikasi **tidak** meminta izin lokasi, kamera, kontak, mikrofon, atau
penyimpanan.

### 2.7 Rating Konten (IARC)

- Kekerasan: tidak ada
- Konten seksual: tidak ada
- Bahasa kasar: tidak ada
- Judi / alkohol / rokok / narkoba: tidak ada
- Berbagi lokasi / pembelian digital: tidak ada
- Konten buatan pengguna: tidak ada (teks pengajuan hanya berisi data barang)

**Perkiraan rating:** Semua Umur (3+) / Everyone.

### 2.8 Kepatuhan Teknis terhadap Kebijakan Google Play

| Ketentuan | Status PinjamRT | Tindakan sebelum rilis |
|---|---|---|
| Target API level minimal sesuai kebijakan (API 35 untuk aplikasi baru) | ✅ `compileSdk = 37`, `targetSdk` mengikuti Flutter (36) | Tidak ada |
| Format unggah wajib **Android App Bundle (.aab)** | ⚠️ Saat ini baru APK | Jalankan `flutter build appbundle --release` |
| Ditandatangani dengan release keystore dan Play App Signing | ⚠️ APK saat ini memakai debug signing key | Buat keystore rilis lalu daftarkan Play App Signing |
| Package name unik, bukan `com.example` | ⚠️ Masih `com.example.pinjam_rt` | Ganti `applicationId` |
| Akun developer Google Play (dibuat setelah 13 Nov 2023) wajib **closed testing minimal 12 penguji selama 14 hari** sebelum akses produksi | ⚠️ Belum dijalankan | Daftar Google Play Console dan jalankan uji tertutup |
| Pertanyaan formulir Keamanan Data diisi | ⚠️ Belum | Isi sesuai bagian 2.5 |
| Kebijakan privasi tersedia di URL publik | ⚠️ Belum | Host teks pada 2.4 (mis. GitHub Pages) |
| Tidak memakai Firebase Storage / kredensial di kode sumber | ✅ Foto barang base64 di Firestore; konfigurasi Firebase lewat file yang di-ignore | Tidak ada |
| Tidak ada iklan / pembelian dalam aplikasi | ✅ | Tidak ada |

### 2.9 Alternatif Distribusi (Komunitas RT)

Jika aplikasi tidak dipublikasikan di Google Play, aplikasi dapat
didistribusikan langsung kepada warga melalui **GitHub Releases** pada
repositori publik, dengan ketentuan:

1. Rilis APK ditandatangani dengan keystore rilis dan disertai nilai checksum
   (SHA-256) agar warga dapat memverifikasi berkas.
2. Halaman rilis mencantumkan catatan perubahan, persyaratan Android, dan
   tautan kebijakan privasi.
3. APK memakai proyek Firebase terpisah dari data asli RT (proyek demo)
   agar data warga tidak terpengaruh.

---

## Kesimpulan

PinjamRT dikembangkan dengan Flutter dan Firebase serta telah memenuhi
kebutuhan fungsional aplikasi pinjam-meminjam inventaris RT, meliputi login
aman berbasis nomor WhatsApp, katalog realtime, pengajuan dan persetujuan
pinjaman, serta notifikasi di dalam aplikasi dan Android. Dokumen publikasi
di atas merangkum seluruh materi dan persyaratan yang dibutuhkan untuk
menerbitkan aplikasi di Google Play sesuai kebijakan komunitas yang berlaku,
beserta daftar perbaikan yang masih diperlukan sebelum rilis.
