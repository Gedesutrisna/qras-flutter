import 'models/attendance.dart';
import 'models/participant.dart';
import 'models/participant_recap.dart';

/// Kalkulator persentase kehadiran murni tanpa dependensi UI.
class PercentageCalculator {
  PercentageCalculator._();

  /// Menghitung nilai persentase numerik (dibulatkan 1 angka desimal):
  /// Persentase = (Hadir + Terlambat) / jumlah_kegiatan * 100
  /// Jika jumlah_kegiatan <= 0 -> 0.0 (tanpa error pembagian nol).
  static double calculateValue({
    required int hadirCount,
    required int terlambatCount,
    required int totalEvents,
  }) {
    if (totalEvents <= 0) return 0.0;
    final raw = ((hadirCount + terlambatCount) / totalEvents) * 100.0;
    return double.parse(raw.toStringAsFixed(1));
  }

  /// Memformat angka persentase menjadi string 1 desimal dengan koma (contoh: '75,0%').
  static String formatWithComma(double percentage) {
    final fixed = percentage.toStringAsFixed(1).replaceAll('.', ',');
    return '$fixed%';
  }

  /// Menghitung dan langsung memformat persentase kehadiran dengan koma (contoh: '75,0%').
  static String calculateFormatted({
    required int hadirCount,
    required int terlambatCount,
    required int totalEvents,
  }) {
    final value = calculateValue(
      hadirCount: hadirCount,
      terlambatCount: terlambatCount,
      totalEvents: totalEvents,
    );
    return formatWithComma(value);
  }

  /// Membangun daftar rekap seluruh peserta, diurutkan dari persentase tertinggi.
  static List<ParticipantRecap> buildParticipantRecaps({
    required List<ParticipantModel> participants,
    required List<AttendanceModel> allAttendances,
    required int totalEvents,
  }) {
    final recaps = participants.map((participant) {
      final pAttendances = allAttendances
          .where((a) => a.participantId == participant.id)
          .toList();

      final hadirCount = pAttendances
          .where((a) => a.status == AttendanceStatus.hadir)
          .length;
      final terlambatCount = pAttendances
          .where((a) => a.status == AttendanceStatus.terlambat)
          .length;

      final pct = calculateValue(
        hadirCount: hadirCount,
        terlambatCount: terlambatCount,
        totalEvents: totalEvents,
      );

      return ParticipantRecap(
        participant: participant,
        hadirCount: hadirCount,
        terlambatCount: terlambatCount,
        totalEvents: totalEvents,
        percentage: pct,
        formattedPercentage: formatWithComma(pct),
      );
    }).toList();

    recaps.sort((a, b) {
      final cmp = b.percentage.compareTo(a.percentage);
      if (cmp != 0) return cmp;
      return a.participant.name
          .toLowerCase()
          .compareTo(b.participant.name.toLowerCase());
    });

    return recaps;
  }
}
