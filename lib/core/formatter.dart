import 'dart:math';
import 'package:intl/intl.dart';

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

  /// Mengubah DateTime menjadi string 'yyyy-MM-dd' untuk penyimpanan SQLite.
  static String toIsoDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  /// Mengubah string 'yyyy-MM-dd' dan 'HH:mm' (atau 'HH:mm:ss') menjadi DateTime.
  static DateTime parseEventDateTime(String dateStr, String timeStr) {
    final dateParts = dateStr.split('-').map(int.parse).toList();
    final timeParts = timeStr.split(':').map(int.parse).toList();
    final year = dateParts[0];
    final month = dateParts[1];
    final day = dateParts[2];
    final hour = timeParts.isNotEmpty ? timeParts[0] : 0;
    final minute = timeParts.length > 1 ? timeParts[1] : 0;
    final second = timeParts.length > 2 ? timeParts[2] : 0;
    return DateTime(year, month, day, hour, minute, second);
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

  /// Nama bulan lengkap Bahasa Indonesia.
  static String monthYearLabel(DateTime dt) {
    return '${_indonesianMonths[dt.month - 1]} ${dt.year}';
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

  /// Menghasilkan kode rahasia 6 karakter alfanumerik huruf besar.
  static String generateSecretCode({int length = 6}) {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rnd = Random();
    return List.generate(length, (_) => chars[rnd.nextInt(chars.length)]).join();
  }
}
