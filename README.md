<p align="center">
  <img src="assets/wordmark.svg" alt="QRAS - Quick Responsible Attendance Solution" width="720">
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

## Identitas Mahasiswa

- **Nama:** `[I KOMANG GEDE SUTRISNA]`
- **NIM:** `[2401020054]`
- **Mata Kuliah:** Pemrograman Mobile (UAS)
- **Aplikasi:** **QRAS — Quick Responsible Attendance Solution**

## Tentang

**QRAS** (Quick Responsible Attendance Solution) adalah aplikasi Flutter untuk mencatat kehadiran pada kegiatan organisasi. Panitia membuat kegiatan dan menampilkan QR; peserta memilih namanya lalu memindai QR tersebut. Status kehadiran (**Hadir**, **Terlambat**, atau **ditolak**) ditentukan otomatis dari selisih waktu scan terhadap jam mulai kegiatan.

Aplikasi berjalan **offline (local-first)**: semua data disimpan di database SQLite pada perangkat, tanpa backend.

## Fitur

- **Data kegiatan (CRUD)**: tambah, lihat daftar, ubah, dan hapus kegiatan (nama, tanggal, jam mulai, kode rahasia otomatis yang bisa diedit).
- **QR kegiatan**: ditampilkan dengan `qr_flutter`; isinya `{"id": <event_id>, "code": "<secret_code>"}`.
- **Pemindai QR**: memakai `mobile_scanner`, langsung mencatat kehadiran peserta serta mencegah scan ganda.
- **Daftar hadir per kegiatan**: status tiap peserta (Hadir, Terlambat, Belum Hadir) beserta jam scan dan ringkasan jumlah.
- **Rekap kehadiran**: persentase kehadiran tiap peserta untuk semua kegiatan, diurutkan dari persentase tertinggi.
- **Kelola peserta (CRUD)**: tambah, lihat, cari, ubah, dan hapus peserta dengan validasi anti-duplikat ID.
- **Ekspor CSV (bonus)**: mengekspor daftar hadir kegiatan ke file `.csv` dan membagikannya via `share_plus`.

## Aturan Bisnis

Seluruh konstanta aturan bisnis dipusatkan pada [`lib/logic/attendance_rules.dart`](lib/logic/attendance_rules.dart):

| Aturan                                 | Keterangan                                                                                                                          |
| -------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| Isi QR                                 | Berisi `id` kegiatan dan `code` rahasia. Format salah, kode salah, atau kegiatan tidak ditemukan → ditolak (`Kode QR tidak valid`). |
| Scan sampai 10 menit setelah jam mulai | **Hadir** (scan sebelum jam mulai juga dihitung Hadir).                                                                             |
| Lebih dari 10 sampai 30 menit          | **Terlambat**.                                                                                                                      |
| Lebih dari 30 menit                    | **Ditolak** (`Waktu absen sudah ditutup`).                                                                                          |
| Satu peserta per kegiatan              | Hanya tercatat sekali; scan kedua ditolak (`Kamu sudah tercatat`).                                                                  |
| Persentase kehadiran                   | `(Hadir + Terlambat) / jumlah kegiatan × 100`, dibulatkan 1 angka desimal dengan koma (contoh: `75,0%`). Jika 0 kegiatan → `0,0%`.  |

## Teknologi

- Flutter (Dart 3), Material 3
- `qr_flutter` untuk menampilkan QR
- `mobile_scanner` untuk memindai QR
- `sqflite` untuk database SQLite lokal
- `provider` (`ChangeNotifier`) untuk state management
- `intl`, `csv`, `share_plus`, `path_provider`, `google_fonts`

## Struktur Folder

```text
lib/
  main.dart
  models/        # EventModel, ParticipantModel, AttendanceModel, AttendanceStatus
  logic/         # Aturan bisnis murni Dart (attendance_rules, attendance_validator, recap_calculator)
  services/      # database_service (SQLite), attendance_service, csv_export_service
  providers/     # QrasProvider (ChangeNotifier + Provider)
  screens/       # 9 layar aplikasi
  widgets/       # Komponen UI reusable (PastelCard, StatusPill, FloatingPillNav, StateViews, dll.)
  theme/         # app_theme.dart (pastel bento theme)
  utils/         # clock.dart, formatter.dart, responsive.dart
test/            # Unit test aturan bisnis, round-trip model, dan widget test responsif
docs/            # AUDIT.md, PENJELASAN_KODE.md, SKRIP_DEMO.md, screenshots/
assets/          # Logo & ikon aplikasi QRAS
```

## Cara Menjalankan

Prasyarat: Flutter SDK stable terbaru terpasang, perangkat Android atau emulator dengan kamera.

```bash
# 1. Ambil dependensi
flutter pub get

# 2. Jalankan aplikasi di perangkat/emulator
flutter run

# 3. Analisis kode & jalankan seluruh unit/widget test
flutter analyze
flutter test

# 4. Build APK release
flutter build apk --release
```

## Screenshot

Tampilan 5 layar utama aplikasi QRAS (*Pindai QR Kehadiran*, *Daftar Kegiatan*, *Beranda*, *Rekap Persentase*, dan *Kelola Peserta*):

<p align="center">
  <img src="docs/screenshots/preview_5_layar.jpg" alt="Screenshot 5 Layar Utama QRAS" width="840">
</p>

## Dokumentasi Tambahan

- [Audit Ketentuan UAS](docs/AUDIT.md)
- [Penjelasan Kode & Persiapan Tanya Jawab](docs/PENJELASAN_KODE.md)
- [Skrip Demo 3–5 Menit](docs/SKRIP_DEMO.md)
