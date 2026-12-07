import '../models/attendance.dart';
import '../models/attendance_status.dart';
import '../models/participant.dart';
import '../models/participant_recap.dart';
import 'attendance_rules.dart';

/// Kalkulator murni untuk daftar hadir per kegiatan dan rekap persentase peserta.
/// Tidak bergantung pada Flutter UI maupun SQLite.
class RecapCalculator {
  RecapCalculator._();

  /// Menghitung persentase kehadiran: (Hadir + Terlambat) / total_kegiatan * 100.
  /// Dibulatkan sesuai [AttendanceRules.digitPersentase].
  /// Jika total_kegiatan <= 0, mengembalikan 0.0 tanpa error pembagian nol.
  static double calculateValue({
    required int hadirCount,
    required int terlambatCount,
    required int totalEvents,
  }) {
    if (totalEvents <= 0) return 0.0;
    final raw = ((hadirCount + terlambatCount) / totalEvents) * 100.0;
    return double.parse(raw.toStringAsFixed(AttendanceRules.digitPersentase));
  }

  /// Memformat angka persentase memakai koma desimal (contoh: `75,0%`).
  static String formatWithComma(double percentage) {
    final fixed = percentage
        .toStringAsFixed(AttendanceRules.digitPersentase)
        .replaceAll('.', ',');
    return '$fixed%';
  }

  /// Menghitung dan memformat persentase kehadiran sekaligus (contoh: `75,0%`).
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

  /// Menyusun daftar hadir seluruh peserta untuk satu kegiatan tertentu.
  /// Peserta yang belum melakukan scan diberi status [AttendanceStatus.belumHadir].
  static List<ParticipantAttendanceItem> buildEventRoster({
    required int eventId,
    required List<ParticipantModel> participants,
    required List<AttendanceModel> allAttendances,
  }) {
    final mapByParticipant = <int, AttendanceModel>{};
    for (final item in allAttendances) {
      if (item.eventId == eventId) {
        mapByParticipant[item.participantId] = item;
      }
    }

    return participants.map((p) {
      final record = mapByParticipant[p.id];
      return ParticipantAttendanceItem(
        participant: p,
        status: record?.status ?? AttendanceStatus.belumHadir,
        scannedAt: record?.scannedAt,
      );
    }).toList();
  }

  /// Menghitung jumlah peserta untuk tiap status pada daftar hadir satu kegiatan.
  static Map<AttendanceStatus, int> countEventSummary(
    List<ParticipantAttendanceItem> roster,
  ) {
    int hadir = 0;
    int terlambat = 0;
    int belumHadir = 0;

    for (final item in roster) {
      if (item.status == AttendanceStatus.hadir) {
        hadir++;
      } else if (item.status == AttendanceStatus.terlambat) {
        terlambat++;
      } else {
        belumHadir++;
      }
    }

    return {
      AttendanceStatus.hadir: hadir,
      AttendanceStatus.terlambat: terlambat,
      AttendanceStatus.belumHadir: belumHadir,
    };
  }

  /// Membangun rekap persentase semua peserta, diurutkan dari persentase tertinggi.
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

  /// Menghitung rata-rata persentase kehadiran dari daftar rekap peserta.
  static double calculateAveragePercentage({
    required List<ParticipantRecap> recaps,
    required int totalEvents,
  }) {
    if (recaps.isEmpty || totalEvents <= 0) return 0.0;
    final sum = recaps.fold<double>(0.0, (acc, r) => acc + r.percentage);
    return double.parse(
      (sum / recaps.length).toStringAsFixed(AttendanceRules.digitPersentase),
    );
  }
}
