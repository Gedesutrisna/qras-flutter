# Audit Ketentuan UAS Pemrograman Mobile — QRAS

Tanggal audit: 1 Desember 2026

## 1. Tabel Audit Ketentuan 1–11

| No | Ketentuan UAS | Status | Bukti Saat Ini | Apa yang Perlu Diperbaiki |
| --- | --- | --- | --- | --- |
| 1 | Flutter stable terbaru, Dart 3 | LULUS | `pubspec.yaml` (`sdk: ^3.8.1`), Flutter 3.32.1 | Tidak ada. |
| 2 | Minimal 4 layar terhubung dengan navigasi (`Navigator` / `go_router`) | LULUS | `lib/presentation/screens/` (9 layar: `HomeScreen`, `EventListScreen`, `EventFormScreen`, `EventQrScreen`, `ParticipantScreen`, `ScannerScreen`, `ScanResultScreen`, `AttendanceListScreen`, `RecapScreen`) menggunakan `Navigator` | Perbarui path import setelah reorganisasi ke `lib/screens/`. |
| 3 | Kelas model utama lengkap dengan `fromMap` dan `toMap` | LULUS | `lib/domain/models/event.dart` (`EventModel`), `participant.dart` (`ParticipantModel`), `attendance.dart` (`AttendanceModel`) | Pindahkan ke `lib/models/`, pisahkan `AttendanceStatus` ke `lib/models/attendance_status.dart`, dan tambahkan unit test round-trip `fromMap`/`toMap`. |
| 4 | Data tersimpan di perangkat & tetap ada setelah app ditutup lalu dibuka lagi | LULUS | `lib/data/db_helper.dart` (`DbHelper`, SQLite `sqflite` file `qras_attendance.db`) | Pindahkan ke `lib/services/database_service.dart` dengan nama kelas sederhana `DatabaseService`. |
| 5 | Entitas utama bisa ditambah, dilihat, diubah, dan dihapus (CRUD) | KURANG | Kegiatan (`events`) sudah lengkap CRUD (`EventFormScreen`, `EventListScreen`). Peserta (`participants`) baru punya tambah, lihat, dan hapus (`ParticipantScreen`). | Tambahkan fitur **Ubah (edit nama/ID)** pada peserta di `DatabaseService`, `QrasProvider`, dan `ParticipantScreen`. |
| 6 | Setiap form punya validasi dan pesan error jelas | KURANG | `EventFormScreen` dan bottom sheet tambah peserta sudah memiliki validator Bahasa Indonesia. | Pastikan validasi **ID peserta tidak boleh duplikat**, tanggal/jam kegiatan valid, dan nama/kode kegiatan rapi; dukung form ubah peserta. |
| 7 | State management: Provider, Riverpod, atau Bloc (SATU saja) | LULUS | `lib/presentation/providers/qras_provider.dart` (`QrasProvider extends ChangeNotifier` + `provider`) | Pindahkan ke `lib/providers/qras_provider.dart`; pindahkan perhitungan roster/ringkasan ke `logic/` agar provider bebas logika bisnis. |
| 8 | Logika dipisah dari tampilan; minimal ada folder `models`, `services`/`logic`, `screens`, `widgets` | KURANG | Saat ini memakai struktur `core/`, `data/`, `domain/`, `presentation/`. Logika ekspor CSV masih berada di `attendance_list_screen.dart` dan logika roster/summary ada di `QrasProvider`. | Rapikan folder menjadi `lib/models/`, `lib/logic/`, `lib/services/`, `lib/providers/`, `lib/screens/`, `lib/widgets/`, `lib/theme/`, `lib/utils/`, lalu hapus `core/`, `data/`, `domain/`, `presentation/`. Pindahkan ekspor CSV ke `lib/services/csv_export_service.dart`. |
| 9 | Aturan bisnis berupa fungsi/kelas Dart biasa (tanpa widget) + minimal 5 unit test (termasuk contoh uji soal) | KURANG | `lib/domain/attendance_service.dart`, `percentage_calculator.dart`, serta 12 unit test di `test/attendance_service_test.dart` dan `test/percentage_calculator_test.dart`. | Pisahkan aturan bisnis murni ke `lib/logic/attendance_rules.dart` (dengan konstanta `batasHadir`, `batasTerlambat`, `digitPersentase`), `attendance_validator.dart`, dan `recap_calculator.dart`. Pastikan seluruh kode & UI membaca konstanta tersebut tanpa angka `10`/`30` tersebar, serta beri nama test Bahasa Indonesia yang deskriptif + test model `fromMap`/`toMap`. |
| 10 | Ada tampilan untuk data kosong, sedang memuat, dan error | KURANG | Tampilan data kosong (`empty`) sudah ada di `EventListScreen`, `ParticipantScreen`, `AttendanceListScreen`, `RecapScreen`. | Tambahkan state `isLoading` (indikator memuat) dan `errorMessage` (tampilan error + tombol **Coba lagi**) pada provider serta semua layar yang memuat data dari SQLite, dibungkus `try/catch`. |
| 11 | `flutter analyze` tidak menampilkan error | LULUS | `flutter analyze lib test` menghasilkan `No issues found!`. | Pertahankan `0` issue setelah seluruh perubahan. |

---

## 2. Struktur Folder `lib/` dan `test/` Saat Ini (Sebelum Refactoring)

```text
lib/
  main.dart
  core/
    app_theme.dart
    clock.dart
    formatter.dart
    responsive.dart
  data/
    attendance_repository.dart
    db_helper.dart
    event_repository.dart
    participant_repository.dart
  domain/
    attendance_service.dart
    percentage_calculator.dart
    models/
      attendance.dart
      event.dart
      participant.dart
      participant_recap.dart
      scan_result.dart
  presentation/
    providers/
      qras_provider.dart
    screens/
      attendance_list_screen.dart
      event_form_screen.dart
      event_list_screen.dart
      event_qr_screen.dart
      home_screen.dart
      participant_screen.dart
      recap_screen.dart
      scan_result_screen.dart
      scanner_screen.dart
    widgets/
      black_circle_button.dart
      date_strip.dart
      floating_pill_nav.dart
      initial_avatar.dart
      outlined_pill_button.dart
      pastel_card.dart
      progress_bar_thin.dart
      ring_gauge.dart
      segmented_pills.dart
      stat_tile.dart
      status_pill.dart

test/
  attendance_service_test.dart
  percentage_calculator_test.dart
  responsive_layout_test.dart
```
