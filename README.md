<p align="center">
  <img src="assets/logo_banner.svg" alt="QRAS - Quick Responsible Attendance Solution" width="720">
</p>

<p align="center">
  Aplikasi attendance kegiatan organisasi dengan QR: panitia menampilkan QR, peserta memindai untuk hadir.
</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-Dart-02569B?logo=flutter&logoColor=white">
  <img alt="Platform" src="https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white">
  <img alt="Database" src="https://img.shields.io/badge/Database-SQLite-003B57?logo=sqlite&logoColor=white">
  <img alt="Mode" src="https://img.shields.io/badge/Mode-Offline-151515">
</p>

---

## Tentang

**QRAS** (Quick Responsible Attendance Solution) adalah aplikasi Flutter untuk mencatat kehadiran pada kegiatan organisasi. Panitia membuat kegiatan dan menampilkan QR; peserta memilih namanya lalu memindai QR tersebut. Status kehadiran (**Hadir**, **Terlambat**, atau **ditolak**) ditentukan otomatis dari selisih waktu scan terhadap jam mulai kegiatan.

Aplikasi berjalan **offline (local-first)**: semua data disimpan di database SQLite pada perangkat, tanpa backend.

## Fitur

- **Data kegiatan**: nama, tanggal, jam mulai, dan kode rahasia (dibuat otomatis, bisa diedit).
- **QR kegiatan**: ditampilkan dengan `qr_flutter`; isinya id kegiatan dan kode rahasia.
- **Pemindai QR**: memakai `mobile_scanner`, langsung mencatat kehadiran peserta.
- **Daftar hadir per kegiatan**: status tiap peserta (Hadir, Terlambat, Belum Hadir) beserta jam scan.
- **Rekap kehadiran**: persentase kehadiran tiap peserta untuk semua kegiatan.
- **Kelola peserta**: tambah dan hapus peserta.
- **Ekspor CSV** daftar hadir (bonus).

## Aturan bisnis

| Aturan                                 | Keterangan                                                                                  |
| -------------------------------------- | ------------------------------------------------------------------------------------------- |
| Isi QR                                 | Berisi id kegiatan dan kode rahasia. Kode salah atau kegiatan tidak ditemukan: ditolak.     |
| Scan sampai 10 menit setelah jam mulai | **Hadir** (scan sebelum jam mulai juga dihitung Hadir)                                      |
| Lebih dari 10 sampai 30 menit          | **Terlambat**                                                                               |
| Lebih dari 30 menit                    | **Ditolak**                                                                                 |
| Satu peserta per kegiatan              | Hanya tercatat sekali; scan kedua ditolak.                                                  |
| Persentase kehadiran                   | `(Hadir + Terlambat) / jumlah kegiatan x 100`, dibulatkan 1 angka desimal (contoh: `75,0%`) |

Batas 10:00 dan 30:00 bersifat inklusif dan dihitung sampai detik. Scan yang ditolak tidak disimpan sebagai kehadiran.

### Contoh

| Jam mulai | Jam scan                          | Hasil     |
| --------- | --------------------------------- | --------- |
| 09.00     | 09.10                             | Hadir     |
| 09.00     | 09.11                             | Terlambat |
| 09.00     | 09.31                             | Ditolak   |
| 09.00     | Scan kedua oleh peserta yang sama | Ditolak   |

2 Hadir dan 1 Terlambat dari 4 kegiatan menghasilkan **75,0%**.

## Cara pakai

**Panitia**

1. Buka **Mode Panitia**, lalu buat kegiatan baru (nama, tanggal, jam mulai).
2. Tambahkan peserta di menu **Peserta**.
3. Buka kegiatan dan pilih **Tampilkan QR**. Peserta memindai QR ini.
4. Lihat **Daftar Hadir** atau **Rekap**, lalu ekspor CSV bila perlu.

**Peserta**

1. Buka **Mode Peserta** dan pilih nama.
2. Arahkan kamera ke QR kegiatan.
3. Hasil (Hadir, Terlambat, atau alasan penolakan) langsung ditampilkan.

## Teknologi

- Flutter (Dart), Material 3
- `qr_flutter` untuk menampilkan QR
- `mobile_scanner` untuk memindai QR
- `sqflite` untuk database SQLite lokal
- `provider` / `flutter_riverpod` untuk state management
- `intl`, `csv`, `share_plus`, `path_provider`, `google_fonts`

## Struktur proyek

```
lib/
  core/            # clock, formatter, app_theme, responsive
  data/            # database helper dan repository
  domain/          # model dan logika aturan bisnis murni
  presentation/
    screens/       # halaman aplikasi
    widgets/       # komponen UI yang dipakai ulang
test/              # unit test aturan bisnis dan widget test
assets/            # logo
```

## Menjalankan proyek

Prasyarat: Flutter SDK terpasang, perangkat Android atau emulator dengan kamera.

```bash
# 1. Ambil dependensi
flutter pub get

# 2. Jalankan aplikasi
flutter run

# 3. Analisis kode dan jalankan test
flutter analyze
flutter test
```

Aplikasi meminta izin kamera saat pertama kali membuka pemindai QR.

## Database

Data disimpan di database SQLite lokal melalui `sqflite`, pada direktori database aplikasi (`getDatabasesPath()`). Tabel utama:

| Tabel          | Isi                                                                             |
| -------------- | ------------------------------------------------------------------------------- |
| `events`       | id, nama, tanggal, jam mulai, kode rahasia                                      |
| `participants` | id, nama, id/NIM anggota                                                        |
| `attendances`  | id, id kegiatan, id peserta, status, waktu scan (unik per kegiatan dan peserta) |

Untuk melihat isinya saat development, gunakan App Inspection di Android Studio atau DB Browser for SQLite pada file database yang diambil dari perangkat.

## Pengujian

Aturan bisnis diuji dengan unit test (status waktu, kode salah, scan ganda, dan perhitungan persentase). Jalankan dengan:

```bash
flutter test
```

## Logo

Logo ada di folder [`assets/`](assets/):

| File                    | Kegunaan                                                          |
| ----------------------- | ----------------------------------------------------------------- |
| `logo.svg` / `logo.png` | Ikon (lingkaran hitam dengan motif QR), cocok untuk ikon aplikasi |
| `logo_banner.svg`       | Banner untuk README dan presentasi                                |

## Di luar cakupan

Backend dan sinkronisasi antarperangkat, autentikasi akun, QR yang berubah berkala, dan notifikasi.
