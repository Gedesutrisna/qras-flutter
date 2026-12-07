import 'attendance_status.dart';
import 'participant.dart';

/// Satu baris pada Daftar Hadir per Kegiatan.
class ParticipantAttendanceItem {
  final ParticipantModel participant;
  final AttendanceStatus status;
  final String? scannedAt;

  const ParticipantAttendanceItem({
    required this.participant,
    required this.status,
    this.scannedAt,
  });
}

/// Rekap persentase kehadiran per peserta di seluruh kegiatan.
class ParticipantRecap {
  final ParticipantModel participant;
  final int hadirCount;
  final int terlambatCount;
  final int totalEvents;
  final double percentage;
  final String formattedPercentage;

  const ParticipantRecap({
    required this.participant,
    required this.hadirCount,
    required this.terlambatCount,
    required this.totalEvents,
    required this.percentage,
    required this.formattedPercentage,
  });

  int get attendedCount => hadirCount + terlambatCount;

  int get belumHadirCount =>
      (totalEvents - attendedCount).clamp(0, totalEvents);
}
