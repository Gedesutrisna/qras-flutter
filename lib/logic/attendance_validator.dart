import 'dart:convert';
import '../models/attendance_status.dart';
import '../models/event.dart';
import '../models/participant.dart';
import '../models/scan_result.dart';
import 'attendance_rules.dart';

/// Data hasil parsing JSON dari QR kegiatan (`{"id": 12, "code": "A7K2QX"}`).
class QrPayloadData {
  final int eventId;
  final String secretCode;

  const QrPayloadData({
    required this.eventId,
    required this.secretCode,
  });
}

/// Kumpulan fungsi validasi scan QR murni (tanpa dependensi Flutter maupun SQLite).
class AttendanceValidator {
  AttendanceValidator._();

  /// Langkah 1: Mengurai teks QR JSON menjadi [QrPayloadData].
  /// Mengembalikan null jika format tidak valid atau field kosong.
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

  /// Mengubah string tanggal ('yyyy-MM-dd') dan jam ('HH:mm') menjadi [DateTime].
  static DateTime parseEventStartDateTime(String dateStr, String timeStr) {
    final dateParts = dateStr.split('-').map(int.parse).toList();
    final timeParts = timeStr.split(':').map(int.parse).toList();
    return DateTime(
      dateParts[0],
      dateParts[1],
      dateParts[2],
      timeParts.isNotEmpty ? timeParts[0] : 0,
      timeParts.length > 1 ? timeParts[1] : 0,
      timeParts.length > 2 ? timeParts[2] : 0,
    );
  }

  /// Menjalankan urutan validasi langkah 2–5 setelah payload & data kegiatan tersedia:
  /// 2. Kegiatan ada -> jika null, ditolak.
  /// 3. Kode rahasia cocok -> jika salah, ditolak 'Kode QR tidak valid'.
  /// 4. Belum tercatat di kegiatan itu -> jika sudah, ditolak 'Kamu sudah tercatat'.
  /// 5. Hitung status waktu memakai [AttendanceRules.tentukanStatusWaktu].
  static ScanEvaluationResult evaluateScan({
    required QrPayloadData payload,
    required EventModel? event,
    required bool alreadyRecorded,
    required DateTime scanTime,
    ParticipantModel? participant,
  }) {
    // 2. Kegiatan tidak ditemukan
    if (event == null || event.id == null) {
      return ScanEvaluationResult.rejected(
        message: AttendanceRules.msgEventNotFound,
        participant: participant,
        scannedAt: scanTime,
      );
    }

    // 3. Kode rahasia tidak cocok
    if (event.secretCode != payload.secretCode) {
      return ScanEvaluationResult.rejected(
        message: AttendanceRules.msgInvalidQr,
        event: event,
        participant: participant,
        scannedAt: scanTime,
      );
    }

    // 4. Peserta sudah tercatat di kegiatan ini
    if (alreadyRecorded) {
      return ScanEvaluationResult.rejected(
        message: AttendanceRules.msgAlreadyRecorded,
        event: event,
        participant: participant,
        scannedAt: scanTime,
      );
    }

    // 5. Hitung status waktu
    final eventStart = parseEventStartDateTime(event.date, event.startTime);
    final status = AttendanceRules.tentukanStatusWaktu(
      waktuMulai: eventStart,
      waktuScan: scanTime,
    );

    if (status == AttendanceStatus.ditolak) {
      final isBeforeStart = scanTime.isBefore(eventStart);
      return ScanEvaluationResult.rejected(
        message: isBeforeStart && !AttendanceRules.izinkanScanSebelumMulai
            ? AttendanceRules.msgBeforeStartRejected
            : AttendanceRules.msgWindowClosed,
        event: event,
        participant: participant,
        scannedAt: scanTime,
      );
    }

    final successMsg = status == AttendanceStatus.hadir
        ? AttendanceRules.msgAcceptedHadir
        : AttendanceRules.msgAcceptedTerlambat;

    return ScanEvaluationResult.accepted(
      status: status,
      message: successMsg,
      event: event,
      participant: participant,
      scannedAt: scanTime,
    );
  }
}
