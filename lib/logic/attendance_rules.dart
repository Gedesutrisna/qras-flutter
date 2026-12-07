import '../models/attendance_status.dart';

/// Pusat semua konstanta & aturan bisnis waktu kehadiran QRAS.
/// Ubah angka di kelas ini jika aturan kegiatan berubah; seluruh logic dan UI
/// membaca konstanta dari sini secara langsung.
class AttendanceRules {
  AttendanceRules._();

  /// Batas maksimal keterlambatan untuk tetap dianggap Hadir (inklusif).
  /// Contoh: mulai 09.00, scan sampai 09.10.00 masih Hadir.
  static const Duration batasHadir = Duration(minutes: 10);

  /// Batas maksimal keterlambatan untuk masih diterima sebagai Terlambat (inklusif).
  /// Contoh: mulai 09.00, scan > 09.10 sampai 09.30.00 berstatus Terlambat.
  /// Lewat dari batas ini, scan ditolak.
  static const Duration batasTerlambat = Duration(minutes: 30);

  /// Jumlah angka di belakang koma saat menampilkan persentase kehadiran.
  static const int digitPersentase = 1;

  /// Apakah peserta yang scan sebelum jam mulai tetap dihitung Hadir.
  static const bool izinkanScanSebelumMulai = true;

  /// Panjang kode rahasia default yang dibuat otomatis.
  static const int panjangKodeRahasiaDefault = 6;

  /// Panjang minimal kode rahasia pada form kegiatan.
  static const int panjangKodeRahasiaMinimal = 4;

  // Pesan hasil validasi dalam Bahasa Indonesia
  static const String msgInvalidQr = 'Kode QR tidak valid';
  static const String msgEventNotFound = 'Kegiatan tidak ditemukan';
  static const String msgAlreadyRecorded = 'Kamu sudah tercatat';
  static const String msgWindowClosed = 'Waktu absen sudah ditutup';
  static const String msgBeforeStartRejected = 'Presensi belum dibuka';
  static const String msgAcceptedHadir = 'Kehadiran berhasil dicatat tepat waktu';
  static const String msgAcceptedTerlambat =
      'Kehadiran dicatat dengan status terlambat';

  /// Teks ringkasan aturan waktu untuk ditampilkan di UI (mengambil nilai konstanta).
  static String deskripsiAturanWaktu() {
    final menitHadir = batasHadir.inMinutes;
    final menitTerlambat = batasTerlambat.inMinutes;
    return 'Aturan waktu: <= $menitHadir menit Hadir, $menitHadir–$menitTerlambat menit Terlambat, > $menitTerlambat menit Ditolak otomatis.';
  }

  /// Menentukan status kehadiran berdasarkan selisih waktu scan terhadap jam mulai.
  /// Dihitung dengan presisi detik dan batas [batasHadir] serta [batasTerlambat] inklusif.
  static AttendanceStatus tentukanStatusWaktu({
    required DateTime waktuMulai,
    required DateTime waktuScan,
  }) {
    final selisihDetik = waktuScan.difference(waktuMulai).inSeconds;

    if (!izinkanScanSebelumMulai && selisihDetik < 0) {
      return AttendanceStatus.ditolak;
    }

    if (selisihDetik <= batasHadir.inSeconds) {
      return AttendanceStatus.hadir;
    } else if (selisihDetik <= batasTerlambat.inSeconds) {
      return AttendanceStatus.terlambat;
    } else {
      return AttendanceStatus.ditolak;
    }
  }
}
