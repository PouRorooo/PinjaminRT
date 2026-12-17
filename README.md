<div align="center">

# 🏘️ PinjamRT

### Pinjam barang RT, tanpa ribet.

Aplikasi pinjam-meminjam inventaris RT. Warga mengajukan, pengelola menyetujui, semuanya tercatat rapi.

<br>

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth_+_Firestore-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Platform](https://img.shields.io/badge/Platform-Web_|_Android-2E7D32?style=for-the-badge)

<br>

[Fitur](#-fitur) · [Alur](#-alur-peminjaman) · [Teknologi](#-teknologi) · [Cara Menjalankan](#-cara-menjalankan) · [Membuat Akun](#-membuat-akun) · [Membuat APK](#-membuat-apk)

</div>

---

## 📖 Tentang Aplikasi

**PinjamRT** adalah aplikasi untuk mencatat barang inventaris RT dan mengelola peminjamannya.

- 👨‍👩‍👧 **Warga** bisa melihat daftar barang dan mengajukan pinjaman.
- 🛠️ **Pengelola RT** bisa menambah barang serta menyetujui atau menolak pengajuan.
- 🔒 **Akses terkontrol:** akun tidak bisa didaftarkan sendiri. Akun dibuat oleh pengelola RT, sehingga hanya warga terdaftar yang bisa masuk.

---

## ✨ Fitur

| | Fitur | Keterangan |
|---|---|---|
| 📱 | **Login WhatsApp** | Masuk dengan nomor WhatsApp dan kata sandi |
| 🖼️ | **Katalog barang** | Daftar barang lengkap dengan foto |
| 🔍 | **Cari & filter** | Cari barang dan filter berdasarkan kategori |
| ✍️ | **Ajukan pinjaman** | Warga mengajukan peminjaman langsung dari aplikasi |
| 🔔 | **Notifikasi** | Badge di aplikasi dan notifikasi HP Android untuk pengajuan baru |
| ✅ | **Setujui / tolak** | Pengelola memproses setiap pengajuan |
| 📦 | **Pengembalian** | Tandai pinjaman selesai saat barang dikembalikan |
| 🕘 | **Riwayat** | Riwayat pinjaman untuk setiap warga |
| 👤 | **Profil** | Profil pengguna dan logout |

---

## 🔄 Alur Peminjaman

```mermaid
flowchart LR
    A([👨‍👩‍👧 Warga<br>pilih barang]) --> B[✍️ Ajukan<br>pinjaman]
    B --> C[🔔 Pengelola<br>dapat notifikasi]
    C --> D{🛠️ Keputusan<br>pengelola}
    D -- Setuju --> E[📦 Barang<br>dipinjam]
    D -- Tolak --> F([❌ Ditolak])
    E --> G([✅ Dikembalikan<br>& selesai])
```

---

## 👥 Peran Pengguna

| Peran | Yang bisa dilakukan |
|---|---|
| 👨‍👩‍👧 **Warga** | Melihat dan mencari barang, mengajukan pinjaman, melihat riwayat pinjaman sendiri |
| 🛠️ **Pengelola** | Menambah barang inventaris, menyetujui atau menolak pengajuan, menandai pinjaman selesai, membuat akun warga |

---

## 🧰 Teknologi

| Teknologi | Fungsi |
|---|---|
| 💙 **Flutter** | Tampilan aplikasi untuk web dan Android |
| 🔑 **Firebase Authentication** | Login pengguna |
| 🗄️ **Cloud Firestore** | Penyimpanan data barang dan pinjaman |

---

## 🗂️ Struktur Proyek

```text
PinjaminRT/
├── lib/                 # Kode utama aplikasi (Dart)
├── android/             # Konfigurasi platform Android
├── ios/                 # Konfigurasi platform iOS
├── web/                 # Konfigurasi platform web
├── config/              # Konfigurasi Firebase
├── test/                # Pengujian
├── firebase.json        # Pengaturan Firebase
├── firestore.rules      # Aturan keamanan Firestore
└── pubspec.yaml         # Dependensi proyek
```

---

## 🚀 Cara Menjalankan

```bash
flutter pub get
flutter run -d chrome --dart-define-from-file=config/firebase.dev.json
```

Untuk Android:

```bash
flutter run --dart-define-from-file=config/firebase.dev.json
```

> [!NOTE]
> File `config/firebase.dev.json` berisi konfigurasi Firebase dan tidak disertakan di GitHub. Salin dari `config/firebase.example.json` lalu isi dengan data project Firebase milikmu.

---

## 👤 Membuat Akun

Akun dibuat manual di Firebase Console:

1. Buka **Authentication → Users → Add user**.
2. Email memakai format nomor WA: `628xxxxxxxxxx@pinjamrt.app`.
3. Salin **UID** user tersebut.
4. Buat dokumen di koleksi `users` dengan **Document ID = UID**.
5. Isi field: `name`, `phone`, `role` (`warga` atau `pengelola`), `rt`, `rw`, `desa`.

<details>
<summary><b>💡 Contoh format nomor</b></summary>

<br>

Nomor `081234567890` menjadi `6281234567890@pinjamrt.app`.
Di aplikasi, pengguna tetap mengetik nomor `081234567890`.

</details>

---

## 📦 Membuat APK

```bash
flutter build apk --release --dart-define-from-file=config/firebase.dev.json
```

Hasilnya ada di:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## 🎓 Identitas Mahasiswa

| | |
|---|---|
| **Nama** | Audivo Seftutiano Freza |
| **NIM** | 2505101081P |
| **Mata Kuliah** | Pemrograman Bergerak |
| **Dosen Pengampu** | Moch Yusuf Asyhari, S.Tr.Kom., M.Kom. |
| **Kelas** | 7E |

---

<div align="center">

Tugas kuliah · **PinjamRT** 🏘️

[⭐ Beri bintang jika proyek ini bermanfaat](https://github.com/PouRorooo/PinjaminRT)

</div>
