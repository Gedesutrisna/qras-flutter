import '../logic/attendance_rules.dart';
import '../logic/attendance_validator.dart';
import '../models/attendance.dart';
import '../models/scan_result.dart';
import '../utils/clock.dart';
import 'database_service.dart';

/// Service yang menghubungkan logika validasi scan QR ([AttendanceValidator])
/// dengan penyimpanan lokal SQLite ([DatabaseService]) dan waktu ([Clock]).
class AttendanceService {
  final DatabaseService _db;
  final Clock _clock;

  AttendanceService({
    DatabaseService? databaseService,
    Clock clock = const SystemClock(),
  })  : _db = databaseService ?? DatabaseService.instance,
        _clock = clock;

  /// Menjalankan seluruh alur scan QR:
  /// 1. Parse payload QR
  /// 2. Ambil data kegiatan & peserta dari SQLite
  /// 3. Validasi kode rahasia, duplikasi, dan selisih waktu lewat [AttendanceValidator]
  /// 4. Simpan ke tabel `attendances` bila diterima (scan ditolak TIDAK disimpan)
  Future<ScanEvaluationResult> processScan({
    required String rawQr,
    required int participantId,
  }) async {
    final scanTime = _clock.now();
    final participant = await _db.getParticipantById(participantId);

    // 1. Parse QR
    final payload = AttendanceValidator.parseQrPayload(rawQr);
    if (payload == null) {
      return ScanEvaluationResult.rejected(
        message: AttendanceRules.msgInvalidQr,
        participant: participant,
        scannedAt: scanTime,
      );
    }

    // 2. Ambil data kegiatan dan cek apakah peserta sudah tercatat
    final event = await _db.getEventById(payload.eventId);
    final existing = (event != null && event.id != null)
        ? await _db.getByEventAndParticipant(event.id!, participantId)
        : null;

    // 3–5. Evaluasi aturan bisnis murni
    final evaluation = AttendanceValidator.evaluateScan(
      payload: payload,
      event: event,
      alreadyRecorded: existing != null,
      scanTime: scanTime,
      participant: participant,
    );

    if (!evaluation.isAccepted) {
      return evaluation;
    }

    // 6. Simpan ke tabel attendances jika diterima
    final newAttendance = AttendanceModel(
      eventId: event!.id!,
      participantId: participantId,
      status: evaluation.status,
      scannedAt: scanTime.toIso8601String(),
    );
    final saved = await _db.createAttendance(newAttendance);

    return ScanEvaluationResult.accepted(
      status: evaluation.status,
      message: evaluation.message,
      event: event,
      participant: participant,
      scannedAt: scanTime,
      savedAttendance: saved,
    );
  }
}
