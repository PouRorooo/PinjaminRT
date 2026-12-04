# 🏘️ PinjamRT

**Aplikasi pinjam-meminjam inventaris RT.**

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%2B%20Firestore-FFCA28?logo=firebase&logoColor=black)
![Platform](https://img.shields.io/badge/Platform-Web%20%7C%20Android-2E7D32)

---

## 👤 Identitas Mahasiswa

| | |
|---|---|
| **Nama** | `Audivo Seftutiano Freza` |
| **NIM** | `2505101081P` |
| **Mata Kuliah** | `Pemrograman Bergerak` |
| **Dosen Pengampu** | `Moch Yusuf Asyhari, S.Tr.Kom., M.Kom.` |
| **Kelas** | `7E` |

---

## 📖 Tentang Aplikasi

PinjamRT adalah aplikasi untuk mencatat barang inventaris RT dan mengelola
peminjamannya. Warga bisa melihat daftar barang dan mengajukan pinjaman,
sedangkan pengelola RT bisa menambah barang serta menyetujui atau menolak
pengajuan.

Akun tidak bisa didaftarkan sendiri. Akun dibuat oleh pengelola RT, sehingga
hanya warga terdaftar yang bisa masuk.

---

## ✨ Fitur

- Login dengan nomor WhatsApp dan kata sandi.
- Melihat katalog barang beserta foto.
- Mencari barang dan memfilter berdasarkan kategori.
- Mengajukan pinjaman barang.
- Notifikasi pengajuan baru: badge di aplikasi dan notifikasi HP Android.
- Pengelola dapat menyetujui atau menolak pinjaman.
- Menandai pinjaman sebagai selesai (dikembalikan).
- Riwayat pinjaman untuk setiap warga.
- Profil pengguna dan logout.

---

## 🧰 Teknologi

- **Flutter** — tampilan aplikasi.
- **Firebase Authentication** — login pengguna.
- **Cloud Firestore** — penyimpanan data barang dan pinjaman.

---

## 🚀 Cara Menjalankan

```powershell
flutter pub get
flutter run -d chrome --dart-define-from-file=config/firebase.dev.json
```

Untuk Android:

```powershell
flutter run --dart-define-from-file=config/firebase.dev.json
```

> File `config/firebase.dev.json` berisi konfigurasi Firebase dan tidak
> disertakan di GitHub. Salin dari `config/firebase.example.json` lalu isi
> dengan data project Firebase milikmu.

---

## 👤 Membuat Akun

Akun dibuat manual di Firebase Console:

1. Buka **Authentication → Users → Add user**.
2. Email memakai format nomor WA: `628xxxxxxxxxx@pinjamrt.app`.
3. Salin **UID** user tersebut.
4. Buat dokumen di koleksi `users` dengan **Document ID = UID**.
5. Isi field: `name`, `phone`, `role` (`warga` atau `pengelola`), `rt`, `rw`,
   `desa`.

Contoh: nomor `081234567890` menjadi `6281234567890@pinjamrt.app`. Di aplikasi,
pengguna tetap mengetik nomor `081234567890`.

---

## 📦 Membuat APK

```powershell
flutter build apk --release --dart-define-from-file=config/firebase.dev.json
```

Hasilnya:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

<p align="center">
  Tugas kuliah · <strong>PinjamRT</strong> 🏘️
</p>
