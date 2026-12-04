# PinjamRT

Aplikasi pinjam-meminjam inventaris RT (Flutter + Firebase).

## Fitur

- Login warga / pengelola dengan nomor WhatsApp + kata sandi (Firebase Authentication).
- Katalog barang realtime, pencarian, filter kategori, dan foto barang.
- Pengajuan pinjaman, persetujuan, penolakan, dan pengembalian.
- Profil pengguna + logout.
- Foto barang disimpan sebagai base64 di dokumen Firestore `items`
  (dibatasi ±700 KB per foto agar tidak melewati batas 1 MB per dokumen).

## 1. Siapkan Firebase

1. Buat project Firebase.
2. Tambahkan aplikasi **Web** (dan Android jika perlu) di Project Settings.
3. Buka **Authentication → Sign-in method → Email/Password**, lalu aktifkan.
   Aplikasi memakai email internal, tetapi pengguna tetap login dengan nomor WA.
4. Buka **Firestore Database**, buat database.
5. Salin `config/firebase.example.json` menjadi `config/firebase.dev.json`,
   lalu isi dengan data project Firebase kamu.

File `config/firebase.dev.json` **tidak boleh di-commit** (sudah masuk `.gitignore`).

## 2. Jalankan aplikasi

```powershell
flutter pub get
flutter run -d chrome --dart-define-from-file=config/firebase.dev.json
```

Android:

```powershell
flutter run --dart-define-from-file=config/firebase.dev.json
```

Jika config belum diisi, aplikasi akan menampilkan halaman petunjuk.

## 3. Membuat akun (manual, tanpa halaman daftar)

Akun dibuat oleh pengelola di Firebase Console supaya orang di luar RT tidak
bisa mendaftar sendiri.

### Normalisasi nomor WA

Nomor diseragamkan menjadi format `62xxxxxxxxxx`:

| Input | Disimpan / email Auth |
|---|---|
| `081234567890` | `6281234567890` |
| `+62 812-3456-7890` | `6281234567890` |
| `81234567890` | `6281234567890` |

Email internal untuk Firebase Auth:

```
6281234567890@pinjamrt.app
```

### Langkah membuat akun

1. **Authentication → Users → Add user**
   - Email: `628xxxxxxxxxx@pinjamrt.app`
   - Password: tentukan sendiri
2. Salin **UID** user tersebut.
3. **Firestore → koleksi `users` → Add document**
   - Document ID: **UID** dari langkah 2
   - Field:
     - `name` (string)
     - `phone` (string, format `62xxxxxxxxxx`)
     - `role` (string: `warga` atau `pengelola`)
     - `rt` (string)
     - `rw` (string)
     - `desa` (string)
4. Jangan menyimpan field `password` di Firestore.

Aplikasi akan menolak login jika role akun tidak cocok dengan pilihan
Warga/Pengelola di halaman login.

### Migrasi data lama

Data lama dari versi sebelum Firebase Auth tidak otomatis terpakai:

- Dokumen `users` lama harus dibuat ulang dengan **ID = UID Auth** dan tanpa
  field `password`.
- Dokumen `loans` lama belum punya field `userId`, sehingga tidak akan muncul
  di halaman warga. Tambahkan `userId` berisi UID peminjam, atau hapus data uji
  lama dan mulai dari data baru.

## 4. Pasang Firestore Rules

Rules ada di `firestore.rules`. Isinya:

- semua pengguna harus login untuk membaca data,
- hanya pengelola yang boleh menambah/mengubah/menghapus barang,
- warga hanya bisa melihat dan membatalkan pinjamannya sendiri,
- field `available` boleh diubah warga saat meminjam/mengembalikan.

Cara pasang:

**Opsi A — Firebase Console**

Salin isi `firestore.rules` ke **Firestore → Rules**, lalu Publish.

**Opsi B — Firebase CLI**

```powershell
npm install -g firebase-tools
firebase login
firebase deploy --only firestore:rules --project pinjam-rt
```

## 5. APK publik dan isolasi data di GitHub

Config Firebase **tidak disimpan di repo**. Setiap orang yang clone harus
memakai project Firebase sendiri, sehingga data mereka tidak bertabrakan
dengan data desa kamu.

- Project asli (data desa): `config/firebase.dev.json`
- Project demo (data contoh untuk tugas/APK publik): `config/firebase.demo.json`
- Contoh config: `config/firebase.example.json`

### Membuat project demo

1. Buat project Firebase kedua, misalnya `pinjam-rt-demo`.
2. Aktifkan Authentication (Email/Password), Firestore, dan pasang rules yang
   sama.
3. Buat beberapa akun + data contoh.
4. Salin config project demo ke `config/firebase.demo.json`.

Build APK dengan project demo:

```powershell
flutter build apk --release --dart-define-from-file=config/firebase.demo.json
```

Jika memakai GitHub Actions, simpan isi config di **Repository Secrets**,
lalu generate `config/firebase.demo.json` saat workflow berjalan. Fork orang
lain tidak akan mewarisi secrets kamu.

## Catatan keamanan

- Jangan pernah meng-commit `config/firebase.*.json` berisi project asli.
- API key Firebase memang terlihat di APK; keamanan berasal dari
  **Firebase Auth + Firestore Rules**, bukan dari menyembunyikan API key.
- Untuk skala besar, pindahkan foto dari base64 ke Firebase Storage,
  Cloudinary, atau Supabase Storage.
- Warga saat ini boleh mengubah field `available` barang. Untuk keamanan
  lebih ketat, pindahkan logika stok ke Cloud Function/transaksi server.
