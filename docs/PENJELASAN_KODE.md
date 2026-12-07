# Penjelasan Kode QRAS (Panduan Tanya Jawab UAS)

Dokumen ini disusun dengan bahasa yang sederhana agar mudah dipelajari dan dijelaskan saat sesi tanya jawab UAS Pemrograman Mobile.

---

## 1. Gambaran Arsitektur Satu Halaman

Aplikasi **QRAS** memisahkan kode ke dalam beberapa folder sesuai tugasnya masing-masing:

| Folder | Peran Utama | Contoh File |
| --- | --- | --- |
| `lib/models/` | Cetakan data (struktur objek) dan konversi ke/dari SQLite (`toMap`/`fromMap`). | `event.dart`, `participant.dart`, `attendance.dart`, `attendance_status.dart` |
| `lib/logic/` | **Otak aturan bisnis murni** (Dart biasa, tanpa UI Flutter, tanpa SQLite). | `attendance_rules.dart`, `attendance_validator.dart`, `recap_calculator.dart` |
| `lib/services/` | Penghubung ke dunia luar: database lokal (`sqflite`), alur scan, dan ekspor file CSV. | `database_service.dart`, `attendance_service.dart`, `csv_export_service.dart` |
| `lib/providers/` | Pengelola state UI (`ChangeNotifier`) agar layar otomatis berubah saat data berubah. | `qras_provider.dart` |
| `lib/screens/` | Halaman-halaman antarmuka yang dilihat pengguna. | `home_screen.dart`, `event_list_screen.dart`, `scanner_screen.dart`, dll. |
| `lib/widgets/` | Komponen UI kecil yang dipakai ulang di banyak halaman. | `pastel_card.dart`, `status_pill.dart`, `floating_pill_nav.dart`, `state_views.dart` |
| `lib/theme/` & `lib/utils/` | Pengaturan warna/font, jam (`Clock`), format tanggal, dan helper layar responsif. | `app_theme.dart`, `clock.dart`, `formatter.dart`, `responsive.dart` |

### Alur Data Secara Umum
```text
Tombol di Screen
   ↓ memanggil method
QrasProvider (lib/providers/qras_provider.dart)
   ↓ meneruskan ke Service
DatabaseService / AttendanceService (lib/services/)
   ↓ memakai aturan murni di
AttendanceRules / AttendanceValidator / RecapCalculator (lib/logic/)
   ↓ menyimpan / membaca SQLite lewat
Model toMap() / fromMap() (lib/models/)
   ↑ notifyListeners() memperbarui tampilan di Screen
```

---

## 2. Alur Lengkap Setiap Fitur (Tombol → Database)

### A. Membuat / Mengubah Kegiatan
1. Di `EventListScreen` (`lib/screens/event_list_screen.dart`), tombol **Kegiatan Baru** atau menu **Ubah Kegiatan** membuka `EventFormScreen` lewat `Navigator.push`.
2. Di `EventFormScreen` (`lib/screens/event_form_screen.dart`), kode rahasia otomatis dibuat oleh `AppFormatter.generateSecretCode()` dengan panjang dari `AttendanceRules.panjangKodeRahasiaDefault`.
3. Saat tombol **Simpan Kegiatan** ditekan, `_saveEvent()` menjalankan `_formKey.currentState!.validate()`.
4. Jika valid, memanggil `provider.addEvent(event)` (atau `provider.updateEvent(event)`).
5. `QrasProvider` memanggil `DatabaseService.instance.createEvent(event)` yang mengubah objek menjadi `Map` lewat `event.toMap()` lalu menyimpannya ke tabel `events` SQLite.
6. `provider.loadAll()` membaca ulang daftar kegiatan dari SQLite dan memanggil `notifyListeners()`, sehingga `EventListScreen` dan `HomeScreen` otomatis terbarui.

### B. Scan QR oleh Peserta
1. Di `ScannerScreen` (`lib/screens/scanner_screen.dart`), peserta memilih namanya dari `DropdownButton` (menyimpan `selectedScannerParticipantId` di `QrasProvider`).
2. Kamera (`MobileScanner`) memanggil `_onDetect(BarcodeCapture)` lalu meneruskan isi QR ke `_handleRawQr(rawValue)`.
3. Scanner langsung dihentikan sementara (`_scannerController?.stop()`) agar satu QR tidak diproses dua kali.
4. `ScannerScreen` memanggil `provider.scanQr(rawQr, participantId)`.
5. `QrasProvider` memanggil `AttendanceService.processScan(...)` (`lib/services/attendance_service.dart`):
   - Mengambil waktu saat ini dari `_clock.now()`.
   - Mengurai JSON QR dengan `AttendanceValidator.parseQrPayload(rawQr)`.
   - Mengambil kegiatan dari `DatabaseService.getEventById(...)` dan mengecek catatan lama via `getByEventAndParticipant(...)`.
   - Mengevaluasi urutan aturan di `AttendanceValidator.evaluateScan(...)` + `AttendanceRules.tentukanStatusWaktu(...)`.
   - Jika diterima (`Hadir` atau `Terlambat`), menyimpan baris baru ke tabel `attendances` lewat `_db.createAttendance(...)`. Jika ditolak, **tidak disimpan**.
6. `ScannerScreen` membuka `ScanResultScreen` (`lib/screens/scan_result_screen.dart`) untuk menampilkan status dan alasannya.

### C. Daftar Hadir per Kegiatan
1. Dari `HomeScreen` atau `EventListScreen`, tombol **Daftar Hadir** membuka `AttendanceListScreen(event: event)`.
2. `AttendanceListScreen` memanggil `provider.getEventAttendanceRoster(eventId)` dan `provider.getEventSummaryCounts(eventId)`.
3. `QrasProvider` meneruskan ke fungsi murni `RecapCalculator.buildEventRoster(...)` dan `RecapCalculator.countEventSummary(...)` (`lib/logic/recap_calculator.dart`) untuk mencocokkan semua peserta dengan data `attendances` kegiatan tersebut. Peserta yang tidak punya catatan otomatis berstatus `Belum Hadir`.

### D. Rekap Persentase Kehadiran
1. Tab **Rekap** membuka `RecapScreen` (`lib/screens/recap_screen.dart`).
2. `RecapScreen` membaca `provider.participantRecaps` dan `provider.formattedAverageAttendancePercentage`.
3. `RecapCalculator.buildParticipantRecaps(...)` menghitung `(Hadir + Terlambat) / totalEvents * 100` (jika `totalEvents == 0`, hasilnya `0,0%`), lalu mengurutkan dari persentase tertinggi.

### E. Ekspor CSV (Bonus)
1. Di `AttendanceListScreen`, tombol **Ekspor CSV** memanggil `_exportCsv(roster)`.
2. `_exportCsv` memanggil `CsvExportService.exportAndShare(event: widget.event, roster: roster)` (`lib/services/csv_export_service.dart`).
3. `CsvExportService` membentuk tabel CSV (`kegiatan, peserta, id_peserta, status, waktu_scan`), menyimpannya ke folder sementara via `path_provider`, lalu membuka share sheet lewat `SharePlus.instance.share(...)`.

---

## 3. Tabel Pemetaan Ketentuan UAS 1–11

| No | Ketentuan UAS | File / Kelas yang Memenuhi |
| --- | --- | --- |
| 1 | Flutter stable terbaru, Dart 3 | `pubspec.yaml` (`sdk: ^3.8.1`), Flutter 3.32.1 |
| 2 | Minimal 4 layar + navigasi | 9 layar di `lib/screens/` terhubung dengan `Navigator.push` / `Navigator.pop` & `FloatingPillNav` |
| 3 | Model utama lengkap dengan `fromMap` & `toMap` | `EventModel` (`lib/models/event.dart`), `ParticipantModel` (`lib/models/participant.dart`), `AttendanceModel` (`lib/models/attendance.dart`) |
| 4 | Data tersimpan lokal & persisten | `DatabaseService` (`lib/services/database_service.dart`) memakai `sqflite` (`qras_attendance.db`) |
| 5 | CRUD lengkap entitas utama | Kegiatan: `EventListScreen`, `EventFormScreen`; Peserta: `ParticipantScreen` (Tambah, Lihat, Ubah, Hapus) |
| 6 | Validasi form + pesan error jelas | `EventFormScreen` (nama, kode >= 4 karakter) & `ParticipantScreen` (nama, ID wajib & anti-duplikat) |
| 7 | Satu state management | `QrasProvider extends ChangeNotifier` (`lib/providers/qras_provider.dart`) dengan paket `provider` |
| 8 | Pemisahan logika & tampilan (`models`, `logic`, `services`, `screens`, `widgets`) | Struktur folder `lib/models/`, `lib/logic/`, `lib/services/`, `lib/providers/`, `lib/screens/`, `lib/widgets/` |
| 9 | Aturan bisnis murni + min. 5 unit test | `lib/logic/` + 16 unit test murni + widget test di `test/` |
| 10 | Tampilan data kosong, loading, dan error | `LoadingStateView`, `ErrorStateCard` (`lib/widgets/state_views.dart`) & empty card di semua layar data |
| 11 | `flutter analyze` tanpa error | Terverifikasi `No issues found!` |

---

## 4. Penjelasan Konsep Penting (Bahasa Sederhana)

- **State Management (`ChangeNotifier` & `Provider`)**: Anggap `QrasProvider` sebagai papan pengumuman pusat. Ketika ada kegiatan baru ditambahkan, `QrasProvider` memanggil `notifyListeners()`. Semua layar yang "mendengarkan" lewat `context.watch<QrasProvider>()` otomatis menggambar ulang tampilannya tanpa perlu kita refresh manual.
- **`async` / `await` dan `Future`**: Membaca database SQLite atau membuka file membutuhkan waktu (tidak instan). `Future` artinya "hasil yang akan datang nanti", `async` menandai fungsi yang bisa menunggu, dan `await` menyuruh program menunggu sampai proses database selesai sebelum lanjut ke baris berikutnya.
- **`sqflite`**: Paket Flutter untuk menyimpan data di database SQLite langsung di HP Android (tanpa internet/server), sehingga data tetap ada meski aplikasi ditutup.
- **`fromMap` dan `toMap`**: SQLite hanya mengerti bentuk tabel/kamus (`Map<String, dynamic>` seperti `{'name': 'Rapat'}`), bukan objek Dart (`EventModel`). `toMap()` mengubah objek Dart menjadi `Map` untuk disimpan; `fromMap()` mengubah `Map` hasil baca SQLite kembali menjadi objek Dart.
- **`enum` (`AttendanceStatus`)**: Daftar pilihan tetap (`hadir`, `terlambat`, `belumHadir`, `ditolak`) supaya kita tidak salah ketik teks status di berbagai file.
- **`Navigator`**: Tumpukan halaman di Flutter. `Navigator.push` menumpuk halaman baru di atas halaman lama; `Navigator.pop` menutup halaman teratas dan kembali ke sebelumnya.
- **Validasi Form (`Form` + `validator`)**: Setiap `TextFormField` punya fungsi `validator`. Ketika tombol simpan ditekan, `formKey.currentState!.validate()` mengecek semua field; jika ada yang mengembalikan teks error (bukan `null`), teks merah muncul di bawah field dan penyimpanan dibatalkan.
- **Kenapa logika dipisah dari UI?** Supaya aturan bisnis (seperti hitung telat 10/30 menit) bisa diuji langsung dengan `flutter test` dalam hitungan milidetik tanpa harus membuka layar HP atau kamera.
- **Kenapa waktu disuntikkan (`Clock`) saat test?** Jika kode memanggil `DateTime.now()` langsung, hasil test akan berubah tergantung jam laptop saat kita menjalankan test. Dengan `Clock` (`FixedClock`), kita bisa berpura-pura sekarang jam `09:10:00` atau `09:31:00` secara pasti.

---

## 5. Latihan "Ubah Aturan" (Simulasi Permintaan Dosen)

Semua konstanta aturan berada di **`lib/logic/attendance_rules.dart`**.

### (a) Ubah batas Hadir dari 10 menit menjadi 15 menit
- **File & baris:** `lib/logic/attendance_rules.dart` → ubah `static const Duration batasHadir = Duration(minutes: 10);` menjadi `Duration(minutes: 15);`.
- **Test yang akan gagal:** Di `test/attendance_service_test.dart`, test `'Mulai 09.00, scan 09.11.00 menghasilkan status Terlambat'` akan gagal karena `09.11` kini masih `<= 15 menit` (dianggap `Hadir`).
- **Cara memperbaiki:** Sesuaikan data uji di test tersebut (misal scan `09.16.00` untuk `Terlambat`, dan tambah/ubah batas menjadi `09.15.00` untuk `Hadir`).

### (b) Ubah batas Terlambat dari 30 menit menjadi 45 menit
- **File & baris:** `lib/logic/attendance_rules.dart` → ubah `static const Duration batasTerlambat = Duration(minutes: 30);` menjadi `Duration(minutes: 45);`.
- **Test yang akan gagal:** `'Mulai 09.00, scan 09.31.00 ditolak dan tidak disimpan ke database'` akan gagal karena `09.31` kini diterima sebagai `Terlambat`.
- **Cara memperbaiki:** Ubah skenario uji ditolak di `test/attendance_service_test.dart` menjadi scan `09.46.00` (melewati 45 menit) dan batas inklusif menjadi `09.45.00`.

### (c) Persentase dibulatkan 0 atau 2 angka desimal
- **File & baris:** `lib/logic/attendance_rules.dart` → ubah `static const int digitPersentase = 1;` menjadi `0` atau `2`.
- **Test yang akan gagal:** Di `test/percentage_calculator_test.dart`, ekspektasi `'75,0%'`, `'0,0%'`, `'33,3%'`, `'100,0%'`, `'50,0%'` akan gagal karena format string menjadi `'75%'` (jika 0) atau `'75,00%'` (jika 2).
- **Cara memperbaiki:** Perbarui string ekspektasi pada `test/percentage_calculator_test.dart` sesuai jumlah digit desimal yang baru.

### (d) Scan sebelum jam mulai menjadi ditolak
- **File & baris:** `lib/logic/attendance_rules.dart` → ubah `static const bool izinkanScanSebelumMulai = true;` menjadi `false;`.
- **Test yang akan gagal:** `'Scan sebelum jam mulai kegiatan (08.50) tetap dihitung Hadir'` di `test/attendance_service_test.dart` akan gagal karena hasilnya kini `ditolak` dengan pesan `'Presensi belum dibuka'`.
- **Cara memperbaiki:** Ubah ekspektasi test tersebut menjadi `expect(result.isAccepted, isFalse)` dan `expect(result.status, AttendanceStatus.ditolak)`.

### (e) Mengganti nama label status (misal `Terlambat` → `Telat`)
- **File & baris:** `lib/models/attendance_status.dart` → ubah `terlambat('Terlambat')` menjadi `terlambat('Telat')` dan sesuaikan `case 'telat':` di `AttendanceStatus.fromString`.
- **Test yang akan gagal:** Tidak ada test unit yang gagal jika hanya membandingkan enum `AttendanceStatus.terlambat`, namun tampilan UI, ekspor CSV, dan data lama di SQLite yang tersimpan sebagai `'Terlambat'` perlu ditangani dengan tetap menyisipkan `case 'terlambat':` di `fromString` agar data lama tetap terbaca.

---

## 6. 15 Kemungkinan Pertanyaan Dosen & Jawaban Singkat

1. **Mengapa pakai SQLite (`sqflite`) bukan SharedPreferences?**
   SharedPreferences hanya cocok untuk data kecil seperti setting/pengaturan. QRAS punya 3 tabel yang saling berelasi (`events`, `participants`, `attendances`) dengan constraint `UNIQUE`, jadi SQLite jauh lebih tepat.
2. **Bagaimana aplikasi mencegah satu peserta absen dua kali di kegiatan yang sama?**
   Ada dua lapis pengaman: pertama pengecekan di `AttendanceService` / `AttendanceValidator` (`alreadyRecorded`), kedua constraint `UNIQUE(event_id, participant_id)` di tabel `attendances` SQLite.
3. **Kenapa kode rahasia perlu dimasukkan ke dalam QR?**
   Agar peserta tidak bisa memalsukan absen hanya dengan menebak angka ID kegiatan (`{"id": 1}`); kode rahasia di QR harus cocok dengan `secret_code` kegiatan di database.
4. **Bagaimana cara mencegah scan ganda saat kamera terus-menerus membaca QR yang sama?**
   Di `ScannerScreen`, begitu 1 QR terbaca, state `_isProcessingScan` langsung diubah menjadi `true` dan kamera dihentikan dengan `_scannerController?.stop()` sebelum memproses hasil dan membuka halaman hasil.
5. **Bagaimana Anda menguji aturan waktu jam 09.00–09.30 tanpa menunggu 30 menit beneran?**
   Dengan menyuntikkan abstraksi `Clock` (`FixedClock`) ke `AttendanceService`, sehingga di unit test waktu scan bisa diatur tepat ke `09:10:00`, `09:11:00`, `09:30:00`, atau `09:31:00`.
6. **Mengapa perhitungan persentase tetap aman saat belum ada kegiatan (0 kegiatan)?**
   Di `RecapCalculator.calculateValue`, ada pengecekan `if (totalEvents <= 0) return 0.0;` sebelum membagi, sehingga tidak terjadi error pembagian nol (`NaN` atau `Infinity`).
7. **Apa perbedaan `fromMap` dan `toMap` di kelas model?**
   `toMap()` mengubah objek Dart menjadi `Map` untuk dimasukkan ke SQLite; `fromMap()` mengubah `Map` hasil query SQLite kembali menjadi objek Dart.
8. **Apa fungsi `notifyListeners()` di `QrasProvider`?**
   Memberi tahu semua widget yang memakai `context.watch<QrasProvider>()` agar merender ulang tampilannya dengan data terbaru.
9. **Apa perbedaan `context.watch` dan `context.read`?**
   `context.watch` digunakan di dalam `build()` agar widget ikut rebuild saat data berubah; `context.read` digunakan di dalam aksi tombol (`onPressed`) hanya untuk memanggil fungsi tanpa berlangganan rebuild.
10. **Kenapa logika bisnis ditaruh di `lib/logic/` dan tidak di dalam `Screen`?**
    Agar kode bersih, mudah dibaca, mudah diubah jika aturan berubah, dan bisa di-unit-test tanpa UI Flutter.
11. **Bagaimana aplikasi menangani error database agar tidak force close?**
    Operasi database di `QrasProvider` dibungkus `try/catch`; jika gagal, pesan error disimpan ke `errorMessage` dan layar menampilkan `ErrorStateCard` beserta tombol **Coba Lagi**.
12. **Apa yang terjadi jika izin kamera ditolak oleh pengguna?**
    `MobileScanner` memanggil `errorBuilder` yang menampilkan kartu error ramah Bahasa Indonesia beserta tombol **Coba Lagi**, dan tersedia juga tombol **Input Kode Manual**.
13. **Bagaimana cara ekspor daftar hadir ke CSV bekerja?**
    `CsvExportService` menyusun baris data menjadi string CSV menggunakan paket `csv`, menulisnya ke file sementara via `path_provider`, lalu membagikannya lewat share sheet sistem menggunakan `share_plus`.
14. **Bagaimana memastikan tampilan tidak overflow di HP layar kecil atau font besar?**
    Memakai `Responsive` (`lib/utils/responsive.dart`) dengan `Expanded`/`Flexible`, `Wrap`, `ResponsiveActionRow`, `ClampedTextScale`, serta diuji otomatis di `test/responsive_layout_test.dart` pada ukuran `320x640` hingga `800x1280` dengan skala font `1.5x`.
15. **Jika saya menghapus sebuah kegiatan, apakah data kehadirannya masih tertinggal di database?**
    Tidak, karena di `DatabaseService` sudah diaktifkan `PRAGMA foreign_keys = ON` dan `ON DELETE CASCADE` pada kolom `event_id` dan `participant_id` di tabel `attendances`.
