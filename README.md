<div align="center">

<img src="docs/images/logo.png" alt="Logo PinjamRT" width="120">

# PinjamRT

**Pinjam barang RT, tanpa ribet.**

Aplikasi pinjam-meminjam inventaris warga: warga mengajukan, pengelola menyetujui, semuanya tercatat rapi.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth_+_Firestore-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Platform](https://img.shields.io/badge/Platform-Web_|_Android-2E6B4E?style=for-the-badge)

[Tentang](#-tentang) · [Fitur](#-fitur) · [Alur](#-alur-peminjaman) · [Teknologi](#-teknologi) · [Cara Menjalankan](#-cara-menjalankan) · [Membuat Akun](#-membuat-akun) · [APK](#-membuat-apk)

<br>

<img src="docs/images/banner.png" alt="PinjamRT: aplikasi pinjam-meminjam inventaris warga RT" width="100%">

</div>

---

## 📖 Tentang

Kursi untuk hajatan, meja untuk rapat, karpet untuk pengajian. Barang milik RT sering dipinjam, tetapi catatannya mudah tercecer.

**PinjamRT** mengumpulkan semuanya di satu aplikasi: apa saja barang yang ada, berapa unit yang tersedia, siapa yang meminjam, dan kapan harus kembali.

> [!NOTE]
> Akun tidak bisa didaftarkan sendiri. Akun dibuat oleh pengelola RT, sehingga hanya warga terdaftar yang bisa masuk.

---

## ✨ Fitur

<table>
<tr>
<th width="50%">👨‍👩‍👧 Untuk Warga</th>
<th width="50%">🔑 Untuk Pengelola RT</th>
</tr>
<tr>
<td valign="top">

- Melihat katalog barang dan stoknya
- Mencari dan memfilter barang per kategori
- Mengajukan pinjaman lengkap dengan jumlah, keperluan, dan tanggal
- Membatalkan pengajuan yang masih menunggu
- Melihat riwayat dan status pinjaman sendiri

</td>
<td valign="top">

- Menambah, mengubah, dan menghapus barang
- Mengunggah foto barang dari galeri
- Menyetujui atau menolak pengajuan
- Menandai barang sudah dikembalikan
- Melihat dan mencari seluruh riwayat pinjaman

</td>
</tr>
</table>

**Yang membuatnya praktis:**

- 📱 **Masuk pakai nomor WhatsApp** dan kata sandi, dengan opsi *Ingat saya*.
- 📊 **Stok otomatis.** Unit langsung berkurang saat diajukan, lalu kembali jika ditolak, dibatalkan, atau selesai.
- ⚡ **Data realtime.** Katalog dan daftar pinjaman diperbarui tanpa perlu muat ulang.
- 🔔 **Notifikasi pengajuan baru** untuk pengelola: badge di aplikasi, serta notifikasi HP di Android selama aplikasi berjalan.

---

## 🔄 Alur Peminjaman

```mermaid
stateDiagram-v2
    direction LR
    [*] --> Menunggu : Warga mengajukan
    Menunggu --> Aktif : Disetujui
    Menunggu --> Ditolak : Ditolak
    Menunggu --> Dibatalkan : Dibatalkan warga
    Aktif --> Selesai : Dikembalikan
    Ditolak --> [*]
    Dibatalkan --> [*]
    Selesai --> [*]
```

| Status | Artinya | Stok |
|---|---|---|
| 🟠 **Menunggu** | Pengajuan belum diproses pengelola | Sudah dikurangi |
| 🟢 **Aktif** | Disetujui, barang sedang dipinjam | Tetap berkurang |
| 🔵 **Selesai** | Barang sudah dikembalikan | Dikembalikan |
| 🔴 **Ditolak** | Pengajuan ditolak pengelola | Dikembalikan |
| ⚪ **Dibatalkan** | Dibatalkan oleh warga | Dikembalikan |

---

## 🧰 Teknologi

| Teknologi | Fungsi |
|---|---|
| **Flutter & Dart** | Antarmuka aplikasi untuk web dan Android |
| **Firebase Authentication** | Login pengguna |
| **Cloud Firestore** | Data pengguna, barang (termasuk foto), dan pinjaman |
| **flutter_local_notifications** | Notifikasi di Android |
| **image_picker** | Memilih foto barang dari galeri |
| **shared_preferences** | Menyimpan nomor untuk fitur *Ingat saya* |

<details>
<summary><b>📁 Struktur proyek</b></summary>

<br>

```text
PinjaminRT/
├── lib/
│   ├── main.dart                       # Titik awal & inisialisasi Firebase
│   ├── auth_gate.dart                  # Menentukan halaman sesuai status login
│   ├── welcome_menu.dart               # Halaman sambutan
│   ├── login_menu.dart                 # Halaman masuk
│   ├── main_shell.dart                 # Navigasi bawah
│   ├── menu_utama_warga.dart           # Beranda
│   ├── menu_katalog.dart               # Katalog & kelola barang
│   ├── menu_pinjaman.dart              # Riwayat pinjaman
│   ├── detail_pinjaman.dart            # Detail & aksi pinjaman
│   ├── menu_profil.dart                # Profil & keluar akun
│   ├── loan_notification_service.dart  # Notifikasi Android
│   └── app_theme.dart                  # Warna & tema
├── config/firebase.example.json        # Contoh konfigurasi Firebase
├── firestore.rules                     # Aturan keamanan Firestore
└── pubspec.yaml                        # Dependensi
```

</details>

<details>
<summary><b>🗄️ Struktur data Firestore</b></summary>

<br>

| Koleksi | Field |
|---|---|
| `users/{uid}` | `name`, `phone`, `role`, `rt`, `rw`, `desa` |
| `items/{itemId}` | `name`, `category`, `available`, `total`, `imageBase64` |
| `loans/{loanId}` | `itemId`, `itemName`, `userId`, `borrowerName`, `qty`, `note`, `borrowDate`, `returnDate`, `status`, `createdAt` |

Kategori barang: **Kursi**, **Meja**, dan **Perlengkapan**.

</details>

---

## 🚀 Cara Menjalankan

### Prasyarat

- Flutter SDK (Dart 3.14 atau lebih baru)
- Project Firebase milik sendiri
- [Firebase CLI](https://firebase.google.com/docs/cli)

### 1. Clone repository

```bash
git clone https://github.com/PouRorooo/PinjaminRT.git
cd PinjaminRT
flutter pub get
```

### 2. Siapkan Firebase

1. Buat project di [Firebase Console](https://console.firebase.google.com).
2. Aktifkan **Authentication → Sign-in method → Email/Password**.
3. Buat database **Cloud Firestore**.
4. Salin file contoh konfigurasi, lalu isi dengan data project kamu.

```bash
cp config/firebase.example.json config/firebase.dev.json
```

5. Pasang aturan keamanan:

```bash
firebase login
firebase deploy --only firestore:rules --project ID_PROJECT_KAMU
```

### 3. Jalankan aplikasi

```bash
# Web
flutter run -d chrome --dart-define-from-file=config/firebase.dev.json

# Android
flutter run --dart-define-from-file=config/firebase.dev.json
```

> [!IMPORTANT]
> `config/firebase.dev.json` sengaja tidak disertakan di GitHub. Jangan commit file konfigurasi asli.

---

## 👤 Membuat Akun

Akun dibuat manual melalui Firebase Console:

1. Buka **Authentication → Users → Add user**.
2. Isi email dengan format `628xxxxxxxxxx@pinjamrt.app`, lalu tentukan kata sandi.
3. Salin **UID** pengguna tersebut.
4. Di Firestore, buat dokumen pada koleksi `users` dengan **Document ID = UID**.
5. Isi field berikut:

| Field | Contoh |
|---|---|
| `name` | `Budi Santoso` |
| `phone` | `6281234567890` |
| `role` | `warga` atau `pengelola` |
| `rt` | `22` |
| `rw` | `05` |
| `desa` | `Sukamaju` |

Saat masuk, pengguna cukup mengetik `081234567890` dan memilih peran yang sesuai dengan akunnya.

---

## 📦 Membuat APK

```bash
flutter build apk --release --dart-define-from-file=config/firebase.dev.json
```

Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`.

---

## 🎓 Identitas Mahasiswa

| | |
|---|---|
| **Nama** | Audivo Seftutiano Freza |
| **NIM** | 2505101081P |
| **Kelas** | 7E |
| **Mata Kuliah** | Pemrograman Bergerak |
| **Dosen Pengampu** | Moch Yusuf Asyhari, S.Tr.Kom., M.Kom. |

---

<div align="center">

**PinjamRT** · Dari warga, untuk warga 🏘️

[⭐ Beri bintang jika proyek ini bermanfaat](https://github.com/PouRorooo/PinjaminRT)

</div>
