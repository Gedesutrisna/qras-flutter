# Skrip Demo Aplikasi QRAS (Durasi 3–5 Menit)

Gunakan urutan ini saat mendemonstrasikan aplikasi atau merekam video UAS:

## 0. Persiapan Sebelum Demo (30 detik sebelum mulai)
- Pastikan aplikasi sudah terpasang di HP (`flutter run` atau APK release).
- Siapkan satu HP/laptop lain atau cetak payload QR jika ingin memindai QR lewat kamera langsung (atau gunakan tombol **Input Kode Manual** di layar Scanner bila hanya memakai 1 perangkat).
- Siapkan terminal di folder proyek untuk menjalankan `flutter test`.

---

## 1. Pembukaan & Arsitektur (0:00 – 0:30)
- Perkenalkan diri (Nama & NIM) dan judul proyek: **QRAS — Quick Responsible Attendance Solution**.
- Jelaskan singkat: aplikasi presensi kegiatan organisasi **offline / local-first** berbasis Flutter + SQLite (`sqflite`) tanpa backend, dengan dua mode (**Mode Panitia** dan **Mode Peserta**).

## 2. Kelola Peserta — CRUD Lengkap (0:30 – 1:15)
1. Buka tab **Peserta**.
2. Tekan **Tambah** → coba tekan **Tambahkan Peserta** saat kosong untuk menunjukkan **validasi form**.
3. Isi 2 peserta, misalnya:
   - `Budi Santoso` / `NIM-001`
   - `Siti Rahmawati` / `NIM-002`
4. Coba tambah lagi dengan ID `NIM-001` untuk menunjukkan **validasi anti-duplikat ID**.
5. Tekan ikon **Edit** pada salah satu peserta, ubah namanya sedikit lalu simpan.

## 3. Kelola Kegiatan & Tampilkan QR (1:15 – 2:00)
1. Buka tab **Kegiatan** → tekan **Kegiatan Baru**.
2. Tunjukkan kode rahasia 6 karakter yang dibuat otomatis, dan tunjukkan ringkasan aturan waktu di bawah form.
3. Buat kegiatan dengan jam mulai **saat ini** (untuk uji *Hadir*), lalu simpan.
4. Pada kartu kegiatan, tekan **Tampilkan QR** untuk memperlihatkan QR JSON (`{"id": ..., "code": "..."}`).

## 4. Pemindai QR & Aturan Bisnis (2:00 – 3:15)
1. Buka tab **Scan QR** (Mode Peserta).
2. Pilih `Budi Santoso` di dropdown, pindai QR kegiatan tadi → tampil **Presensi Berhasil (Hadir)**.
3. Kembali ke **Scan QR**, dengan peserta yang sama (`Budi Santoso`) pindai QR yang sama lagi → **Ditolak: "Kamu sudah tercatat"**.
4. Ubah jam mulai kegiatan (atau buat kegiatan kedua) menjadi **15 menit yang lalu**, lalu pilih `Siti Rahmawati` dan pindai → tampil **Tercatat Terlambat**.
5. Ubah jam mulai menjadi **40 menit yang lalu**, lalu coba pindai → **Ditolak: "Waktu absen sudah ditutup"**.

## 5. Daftar Hadir, Ekspor CSV & Rekap Persentase (3:15 – 4:00)
1. Buka **Daftar Hadir** pada kegiatan pertama → tunjukkan ringkasan jumlah (*Hadir*, *Terlambat*, *Belum Hadir*) dan filter status.
2. Tekan **Ekspor CSV** (fitur bonus) → tunjukkan share sheet sistem yang membagikan file `.csv`.
3. Buka tab **Rekap** → tunjukkan grafik lingkaran rata-rata kehadiran dan daftar peserta yang diurutkan dari persentase tertinggi dengan format koma (mis. `100,0%` / `50,0%`).

## 6. Uji Persistensi Data & Unit Test (4:00 – 4:45)
1. Tutup aplikasi sepenuhnya (*swipe* dari *Recent Apps*), lalu buka kembali **QRAS** → tunjukkan seluruh data kegiatan, peserta, dan kehadiran **tetap ada** karena tersimpan di SQLite.
2. Di terminal VS Code / PowerShell, jalankan:
   ```bash
   flutter test
   ```
   Tunjukkan seluruh unit test (aturan 10 menit, 11 menit, 30 menit, 31 menit, scan ganda, kode salah, persentase `75,0%` & `0,0%`, model `toMap`/`fromMap`, dan uji responsif) lulus hijau.
