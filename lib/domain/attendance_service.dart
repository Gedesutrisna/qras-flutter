import 'dart:convert';
import '../core/clock.dart';
import '../core/formatter.dart';
import '../data/attendance_repository.dart';
import '../data/event_repository.dart';
import '../data/participant_repository.dart';
import 'models/attendance.dart';
import 'models/scan_result.dart';

class QrPayloadData {
  final int eventId;
  final String secretCode;

  const QrPayloadData({
    required this.eventId,
    required this.secretCode,
  });
}

/// Service logika bisnis murni tanpa dependensi UI.
/// Menerima waktu melalui abstraksi [Clock] agar deterministik dan mudah diuji.
class AttendanceService {
  final EventRepository _eventRepository;
  final AttendanceRepository _attendanceRepository;
  final ParticipantRepository? _participantRepository;
  final Clock _clock;

  static const String msgInvalidQr = 'Kode QR tidak valid';
  static const String msgEventNotFound = 'Kegiatan tidak ditemukan';
  static const String msgAlreadyRecorded = 'Kamu sudah tercatat';
  static const String msgWindowClosed = 'Waktu absen sudah ditutup';

  AttendanceService({
    required EventRepository eventRepository,
    required AttendanceRepository attendanceRepository,
    ParticipantRepository? participantRepository,
    required Clock clock,
  })  : _eventRepository = eventRepository,
        _attendanceRepository = attendanceRepository,
        _participantRepository = participantRepository,
        _clock = clock;

  /// Langkah 1: Parse QR JSON `{"id": <event_id>, "code": "<secret_code>"}`.
  /// Mengembalikan null bila format salah.
  static QrPayloadData? parseQrPayload(String rawQr) {
    try {
      final decoded = jsonDecode(rawQr);
      if (decoded is! Map<String, dynamic>) return null;

      final rawId = decoded['id'];
      final rawCode = decoded['code'];

      int? eventId;
      if (rawId is int) {
        eventId = rawId;
      } else if (rawId is String) {
        eventId = int.tryParse(rawId);
      }

      if (eventId == null || rawCode is! String || rawCode.trim().isEmpty) {
        return null;
      }

      return QrPayloadData(
        eventId: eventId,
        secretCode: rawCode,
      );
    } catch (_) {
      return null;
    }
  }

  /// Langkah 5 (fungsi murni): Menghitung status kehadiran berdasarkan selisih waktu scan
  /// dengan presisi detik:
  /// - delta <= 10 menit (600 detik, termasuk scan sebelum mulai) -> Hadir
  /// - delta > 10 menit dan <= 30 menit (601..1800 detik) -> Terlambat
  /// - delta > 30 menit (> 1800 detik) -> Ditolak
  static AttendanceStatus evaluateTimeDelta({
    required DateTime startDateTime,
    required DateTime scanDateTime,
  }) {
    final deltaSeconds = scanDateTime.difference(startDateTime).inSeconds;
    if (deltaSeconds <= 10 * 60) {
      return AttendanceStatus.hadir;
    } else if (deltaSeconds <= 30 * 60) {
      return AttendanceStatus.terlambat;
    } else {
      return AttendanceStatus.ditolak;
    }
  }

  /// Menjalankan urutan validasi wajib saat scan:
  /// 1. Parse QR; format salah -> ditolak 'Kode QR tidak valid'.
  /// 2. Kegiatan tidak ada -> ditolak.
  /// 3. Kode rahasia tidak cocok -> ditolak 'Kode QR tidak valid'.
  /// 4. Peserta sudah tercatat di kegiatan itu -> ditolak 'Kamu sudah tercatat'.
  /// 5. Hitung delta = waktuScan - (tanggal + jam mulai) dengan presisi detik:
  ///    - <= 10:00 -> Hadir
  ///    - > 10:00 dan <= 30:00 -> Terlambat
  ///    - > 30:00 -> ditolak 'Waktu absen sudah ditutup'
  /// 6. Simpan ke attendances. Scan yang ditolak TIDAK disimpan.
  Future<ScanEvaluationResult> processScan({
    required String rawQr,
    required int participantId,
  }) async {
    final scanTime = _clock.now();
    final participant =
        await _participantRepository?.getParticipantById(participantId);

    // 1. Parse QR
    final payload = parseQrPayload(rawQr);
    if (payload == null) {
      return ScanEvaluationResult.rejected(
        message: msgInvalidQr,
        participant: participant,
        scannedAt: scanTime,
      );
    }

    // 2. Cek apakah kegiatan ada
    final event = await _eventRepository.getEventById(payload.eventId);
    if (event == null || event.id == null) {
      return ScanEvaluationResult.rejected(
        message: msgEventNotFound,
        participant: participant,
        scannedAt: scanTime,
      );
    }

    // 3. Cek kode rahasia
    if (event.secretCode != payload.secretCode) {
      return ScanEvaluationResult.rejected(
        message: msgInvalidQr,
        event: event,
        participant: participant,
        scannedAt: scanTime,
      );
    }

    // 4. Cek apakah peserta sudah tercatat di kegiatan itu
    final existing = await _attendanceRepository.getByEventAndParticipant(
      event.id!,
      participantId,
    );
    if (existing != null) {
      return ScanEvaluationResult.rejected(
        message: msgAlreadyRecorded,
        event: event,
        participant: participant,
        scannedAt: scanTime,
      );
    }

    // 5. Hitung delta waktu dengan presisi detik
    final eventStart = AppFormatter.parseEventDateTime(
      event.date,
      event.startTime,
    );
    final status = evaluateTimeDelta(
      startDateTime: eventStart,
      scanDateTime: scanTime,
    );

    if (status == AttendanceStatus.ditolak) {
      return ScanEvaluationResult.rejected(
        message: msgWindowClosed,
        event: event,
        participant: participant,
        scannedAt: scanTime,
      );
    }

    // 6. Simpan ke attendances
    final newAttendance = AttendanceModel(
      eventId: event.id!,
      participantId: participantId,
      status: status,
      scannedAt: scanTime.toIso8601String(),
    );
    final saved = await _attendanceRepository.createAttendance(newAttendance);

    final successMsg = status == AttendanceStatus.hadir
        ? 'Kehadiran berhasil dicatat tepat waktu'
        : 'Kehadiran dicatat dengan status terlambat';

    return ScanEvaluationResult.accepted(
      status: status,
      message: successMsg,
      event: event,
      participant: participant,
      scannedAt: scanTime,
      savedAttendance: saved,
    );
  }
}
