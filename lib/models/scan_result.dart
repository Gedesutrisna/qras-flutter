import 'attendance.dart';
import 'attendance_status.dart';
import 'event.dart';
import 'participant.dart';

/// Hasil evaluasi pemindaian QR (diterima sebagai Hadir/Terlambat atau Ditolak).
class ScanEvaluationResult {
  final bool isAccepted;
  final AttendanceStatus status;
  final String message;
  final EventModel? event;
  final ParticipantModel? participant;
  final DateTime? scannedAt;
  final AttendanceModel? savedAttendance;

  const ScanEvaluationResult({
    required this.isAccepted,
    required this.status,
    required this.message,
    this.event,
    this.participant,
    this.scannedAt,
    this.savedAttendance,
  });

  factory ScanEvaluationResult.accepted({
    required AttendanceStatus status,
    required String message,
    required EventModel event,
    required DateTime scannedAt,
    ParticipantModel? participant,
    AttendanceModel? savedAttendance,
  }) {
    return ScanEvaluationResult(
      isAccepted: true,
      status: status,
      message: message,
      event: event,
      participant: participant,
      scannedAt: scannedAt,
      savedAttendance: savedAttendance,
    );
  }

  factory ScanEvaluationResult.rejected({
    required String message,
    EventModel? event,
    ParticipantModel? participant,
    DateTime? scannedAt,
  }) {
    return ScanEvaluationResult(
      isAccepted: false,
      status: AttendanceStatus.ditolak,
      message: message,
      event: event,
      participant: participant,
      scannedAt: scannedAt,
    );
  }
}
