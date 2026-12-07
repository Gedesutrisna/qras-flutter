import 'package:flutter_test/flutter_test.dart';
import 'package:qras/models/attendance.dart';
import 'package:qras/models/attendance_status.dart';
import 'package:qras/models/event.dart';
import 'package:qras/models/participant.dart';

void main() {
  group('Pengujian Round-Trip Model toMap dan fromMap', () {
    test('EventModel tetap identik setelah dikonversi toMap lalu fromMap', () {
      const original = EventModel(
        id: 7,
        name: 'Musyawarah Tahunan',
        date: '2026-12-10',
        startTime: '08:30',
        secretCode: 'K9P2MN',
      );

      final map = original.toMap();
      final restored = EventModel.fromMap(map);

      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.date, original.date);
      expect(restored.startTime, original.startTime);
      expect(restored.secretCode, original.secretCode);
    });

    test('ParticipantModel tetap identik setelah toMap lalu fromMap', () {
      const original = ParticipantModel(
        id: 3,
        name: 'Siti Rahmawati',
        memberId: 'NIM-240101',
      );

      final map = original.toMap();
      final restored = ParticipantModel.fromMap(map);

      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.memberId, original.memberId);
    });

    test('AttendanceModel tetap identik setelah toMap lalu fromMap', () {
      const original = AttendanceModel(
        id: 15,
        eventId: 7,
        participantId: 3,
        status: AttendanceStatus.terlambat,
        scannedAt: '2026-12-10T08:45:00.000',
      );

      final map = original.toMap();
      final restored = AttendanceModel.fromMap(map);

      expect(restored.id, original.id);
      expect(restored.eventId, original.eventId);
      expect(restored.participantId, original.participantId);
      expect(restored.status, AttendanceStatus.terlambat);
      expect(restored.scannedAt, original.scannedAt);
    });
  });
}
