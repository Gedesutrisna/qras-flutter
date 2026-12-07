import 'dart:math';
import 'package:intl/intl.dart';
import '../logic/attendance_rules.dart';
import '../logic/attendance_validator.dart';

/// Utilitas pemformatan tanggal, jam, dan generator kode rahasia QR.
class AppFormatter {
  AppFormatter._();

  static const List<String> _indonesianMonths = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _indonesianShortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const List<String> _indonesianDays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _indonesianShortDays = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  /// Mengubah DateTime menjadi string 'yyyy-MM-dd' untuk disimpan di SQLite.
  static String toIsoDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  /// Mengubah string 'yyyy-MM-dd' dan 'HH:mm' menjadi DateTime.
  static DateTime parseEventDateTime(String dateStr, String timeStr) {
    return AttendanceValidator.parseEventStartDateTime(dateStr, timeStr);
  }

  /// Menampilkan tanggal ramah Bahasa Indonesia, misal: "Senin, 30 November 2026".
  static String formatFullDate(String isoDate) {
    try {
      final dt = DateTime.parse(isoDate);
      final dayName = _indonesianDays[dt.weekday - 1];
      final monthName = _indonesianMonths[dt.month - 1];
      return '$dayName, ${dt.day} $monthName ${dt.year}';
    } catch (_) {
      return isoDate;
    }
  }

  /// Menampilkan tanggal singkat, misal: "30 Nov 2026".
  static String formatShortDate(String isoDate) {
    try {
      final dt = DateTime.parse(isoDate);
      final monthName = _indonesianShortMonths[dt.month - 1];
      return '${dt.day} $monthName ${dt.year}';
    } catch (_) {
      return isoDate;
    }
  }

  /// Nama hari singkat (Sen, Sel, Rab, dst).
  static String shortDayName(DateTime dt) {
    return _indonesianShortDays[dt.weekday - 1];
  }

  /// Menampilkan jam scan 'HH:mm:ss' dari ISO-8601 timestamp.
  static String formatScanTime(String? isoTimestamp) {
    if (isoTimestamp == null || isoTimestamp.isEmpty) return '-';
    try {
      final dt = DateTime.parse(isoTimestamp);
      return DateFormat('HH:mm:ss').format(dt);
    } catch (_) {
      return isoTimestamp;
    }
  }

  /// Menampilkan tanggal + jam scan untuk ekspor CSV.
  static String formatCsvScanTime(String? isoTimestamp) {
    if (isoTimestamp == null || isoTimestamp.isEmpty) return '-';
    try {
      final dt = DateTime.parse(isoTimestamp);
      return DateFormat('yyyy-MM-dd HH:mm:ss').format(dt);
    } catch (_) {
      return isoTimestamp;
    }
  }

  /// Menghasilkan kode rahasia acak huruf besar & angka (default 6 karakter).
  static String generateSecretCode({
    int length = AttendanceRules.panjangKodeRahasiaDefault,
  }) {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rnd = Random();
    return List.generate(length, (_) => chars[rnd.nextInt(chars.length)]).join();
  }
}
