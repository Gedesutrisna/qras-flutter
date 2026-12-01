# QRAS — Quick Responsible Code Attendance Solution

---

## Bagian 1 — PRD

### 1.1 Ringkasan

QRAS adalah aplikasi Flutter untuk attendance kegiatan organisasi. Panitia membuat kegiatan dan menampilkan QR; peserta memindai QR tersebut untuk mencatat kehadiran. Status kehadiran (Hadir / Terlambat / ditolak) ditentukan otomatis dari selisih waktu scan terhadap jam mulai kegiatan.

### 1.2 Tujuan

- Mencatat kehadiran peserta secara cepat dan tidak bisa dipalsukan (kode rahasia di dalam QR).
- Menerapkan aturan bisnis waktu dengan akurat dan teruji.
- Menyajikan daftar hadir per kegiatan dan rekap persentase kehadiran per peserta.

### 1.3 Pengguna

| Peran   | Kebutuhan                                                                         |
| ------- | --------------------------------------------------------------------------------- |
| Panitia | Membuat kegiatan, menampilkan QR, melihat daftar hadir, melihat rekap, ekspor CSV |
| Peserta | Memilih identitas, memindai QR, melihat hasil scan                                |

### 1.4 Asumsi (agar tidak ambigu)

1. Aplikasi bersifat **offline / local-first**: semua data disimpan di database lokal (SQLite). Tanpa backend.
2. Satu aplikasi memiliki dua mode: **Mode Panitia** dan **Mode Peserta**, dipilih di layar awal (tanpa login).
3. Peserta didaftarkan terlebih dahulu (nama + ID/NIM). Saat scan, peserta memilih namanya dari daftar lalu memindai QR.
4. Scan **sebelum** jam mulai dianggap **Hadir**.
5. Batas waktu dihitung presisi detik: selisih <= 10 menit 00 detik = Hadir; > 10:00 sampai <= 30:00 = Terlambat; > 30:00 = ditolak.
6. Peserta yang tidak pernah scan (atau scan ditolak) berstatus **Belum Hadir** di daftar hadir dan dihitung tidak hadir pada rekap.
7. Waktu scan memakai jam perangkat, tetapi **harus bisa diinjeksi** (Clock abstraction) supaya mudah diuji.

### 1.5 Fitur wajib (Functional Requirements)

**FR-1 Data kegiatan**

- Field: id, nama, tanggal, jam mulai, kode rahasia.
- CRUD: tambah, lihat daftar, ubah, hapus.
- Kode rahasia dibuat otomatis (6 karakter alfanumerik, huruf besar) dan boleh diedit. Validasi: nama wajib, kode minimal 4 karakter.

**FR-2 Tampilan QR kegiatan**

- Layar QR menampilkan QR besar (qr_flutter), nama kegiatan, tanggal/jam mulai.
- Isi QR (JSON, ringkas):

```json
{ "id": 12, "code": "A7K2QX" }
```

**FR-3 Pemindai QR**

- Memakai mobile_scanner. Setelah QR terbaca: parse, validasi, simpan, lalu tampilkan hasil (sukses / ditolak beserta alasan).
- Hindari scan ganda beruntun dari satu frame (debounce / stop scanner setelah terbaca).

**FR-4 Daftar hadir per kegiatan**

- Menampilkan semua peserta terdaftar dengan status: Hadir, Terlambat, Belum Hadir, plus jam scan.
- Ringkasan di atas daftar: jumlah Hadir, Terlambat, Belum Hadir.

**FR-5 Rekap persentase per peserta**

- Tabel/daftar: nama peserta, jumlah Hadir, jumlah Terlambat, total kegiatan, persentase.
- Urut dari persentase tertinggi.

**FR-6 (Bonus) Ekspor CSV**

- Tombol ekspor di layar daftar hadir; menghasilkan file CSV lalu dibagikan lewat share sheet.
- Kolom: kegiatan, peserta, id_peserta, status, waktu_scan.

### 1.6 Aturan bisnis

| #    | Aturan                                                                                                                |
| ---- | --------------------------------------------------------------------------------------------------------------------- |
| BR-1 | QR berisi id kegiatan dan kode rahasia. Kegiatan tidak ditemukan atau kode salah → ditolak (Kode QR tidak valid).     |
| BR-2 | Selisih waktu scan − jam mulai <= 10 menit → **Hadir**.                                                               |
| BR-3 | > 10 menit sampai <= 30 menit → **Terlambat**.                                                                        |
| BR-4 | > 30 menit → **ditolak** (Waktu absen sudah ditutup).                                                                 |
| BR-5 | Satu peserta hanya tercatat sekali per kegiatan. Scan kedua → ditolak (Sudah tercatat).                               |
| BR-6 | Persentase = (Hadir + Terlambat) / jumlah kegiatan × 100, dibulatkan 1 angka desimal. Tampil dengan koma, mis. 75,0%. |

Urutan validasi saat scan: (1) format QR → (2) kegiatan ada → (3) kode cocok → (4) belum tercatat → (5) hitung status waktu → (6) simpan.

Pseudocode status:

```
delta = scanTime - startDateTime
if delta <= 10 menit  -> HADIR   (termasuk scan sebelum mulai)
elif delta <= 30 menit -> TERLAMBAT
else                   -> DITOLAK
```

### 1.7 Contoh uji (wajib lulus)

| Kasus | Input                                 | Hasil                                  |
| ----- | ------------------------------------- | -------------------------------------- |
| T1    | Mulai 09.00, scan 09.10               | Hadir                                  |
| T2    | Mulai 09.00, scan 09.11               | Terlambat                              |
| T3    | Mulai 09.00, scan 09.31               | Ditolak                                |
| T4    | Peserta sama scan dua kali            | Scan kedua ditolak                     |
| T5    | 2 Hadir + 1 Terlambat dari 4 kegiatan | 75,0%                                  |
| T6    | Kode rahasia salah                    | Ditolak                                |
| T7    | Scan tepat 09.30.00                   | Terlambat (batas inklusif)             |
| T8    | Tidak ada kegiatan                    | Persentase 0,0% (tanpa error bagi nol) |

### 1.8 Model data

```
events(id PK, name, date, start_time, secret_code)
participants(id PK, name, member_id)
attendances(id PK, event_id FK, participant_id FK, status, scanned_at,
            UNIQUE(event_id, participant_id))
```

Constraint UNIQUE menjamin BR-5 di level database, selain pengecekan di service.

### 1.9 Arsitektur & stack

- Flutter + Dart, Material 3.
- Paket: `qr_flutter`, `mobile_scanner`, `sqflite` (+ `path`), `provider` atau `flutter_riverpod`, `intl`, `csv`, `share_plus`, `path_provider`.
- Lapisan: `data` (database, repository) → `domain` (model, logika aturan bisnis murni) → `presentation` (screen, state).
- Logika aturan bisnis dipisah sebagai fungsi murni agar mudah di-unit-test.

Struktur folder:

```
lib/
  core/        (clock, formatter, constants)
  data/        (db_helper, repositories)
  domain/      (models, attendance_service, percentage_calculator)
  presentation/
    screens/   (home, event_list, event_form, event_qr, scanner, attendance_list, recap, participants)
    widgets/
test/
  attendance_service_test.dart
  percentage_calculator_test.dart
```

### 1.10 Layar

1. Beranda (pilih mode Panitia / Peserta)
2. Daftar kegiatan
3. Form kegiatan (tambah/ubah)
4. Tampilan QR kegiatan
5. Kelola peserta
6. Pilih peserta + Pemindai QR
7. Hasil scan (sukses / ditolak)
8. Daftar hadir per kegiatan (+ ekspor CSV)
9. Rekap kehadiran per peserta

### 1.11 Non-functional

- Izin kamera diminta dengan penjelasan; tangani kondisi izin ditolak.
- Pesan error jelas dalam Bahasa Indonesia.
- Responsif untuk layar ponsel; target Android (iOS opsional).
- Unit test untuk seluruh kasus T1–T8.

**Gaya visual:** bergaya ekosistem Google — ceria, bersih, dan ramah. Material 3 dengan latar putih/abu sangat muda, aksen empat warna Google (biru #4285F4, merah #EA4335, kuning #FBBC04, hijau #34A853), font Google Sans (cadangan Outfit via `google_fonts`), sudut sangat membulat, elevasi tipis.

### 1.12 Di luar cakupan

Backend/sinkronisasi multi-perangkat, autentikasi akun, QR yang berubah berkala, notifikasi.

### 1.13 Kriteria penerimaan

- Semua fitur FR-1 sampai FR-5 berfungsi end-to-end.
- Semua kasus uji T1–T8 lulus sebagai unit test otomatis.
- Tidak ada duplikasi absensi walau scan cepat berulang.
- Bonus CSV menghasilkan file yang terbuka benar di spreadsheet.

### 1.14 Urutan pengerjaan

1. Setup project, database, model
2. Logika aturan bisnis + unit test
3. CRUD kegiatan & peserta
4. QR + scanner + alur scan
5. Daftar hadir + rekap
6. Ekspor CSV, polishing UI

---
