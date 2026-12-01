import 'package:flutter_test/flutter_test.dart';
import 'package:qras/domain/models/attendance.dart';
import 'package:qras/domain/models/participant.dart';
import 'package:qras/domain/percentage_calculator.dart';

void main() {
  group('PercentageCalculator Tests', () {
    test('T5: 2 Hadir + 1 Terlambat dari 4 kegiatan -> 75,0%', () {
      final formatted = PercentageCalculator.calculateFormatted(
        hadirCount: 2,
        terlambatCount: 1,
        totalEvents: 4,
      );
      final value = PercentageCalculator.calculateValue(
        hadirCount: 2,
        terlambatCount: 1,
        totalEvents: 4,
      );

      expect(value, 75.0);
      expect(formatted, '75,0%');
    });

    test('T8: 0 kegiatan -> 0,0% tanpa error pembagian nol', () {
      final formatted = PercentageCalculator.calculateFormatted(
        hadirCount: 0,
        terlambatCount: 0,
        totalEvents: 0,
      );
      final value = PercentageCalculator.calculateValue(
        hadirCount: 0,
        terlambatCount: 0,
        totalEvents: 0,
      );

      expect(value, 0.0);
      expect(formatted, '0,0%');
    });

    test('Pembulatan 1 angka desimal ditampilkan dengan koma (1/3 -> 33,3%)',
        () {
      final formatted = PercentageCalculator.calculateFormatted(
        hadirCount: 1,
        terlambatCount: 0,
        totalEvents: 3,
      );
      expect(formatted, '33,3%');
    });

    test('buildParticipantRecaps mengurutkan dari persentase tertinggi', () {
      const participants = [
        ParticipantModel(id: 1, name: 'Andi', memberId: 'A01'),
        ParticipantModel(id: 2, name: 'Budi', memberId: 'B02'),
      ];
      const attendances = [
        AttendanceModel(
          id: 1,
          eventId: 10,
          participantId: 1,
          status: AttendanceStatus.hadir,
          scannedAt: '2026-11-30T09:00:00',
        ),
        AttendanceModel(
          id: 2,
          eventId: 10,
          participantId: 2,
          status: AttendanceStatus.hadir,
          scannedAt: '2026-11-30T09:00:00',
        ),
        AttendanceModel(
          id: 3,
          eventId: 11,
          participantId: 2,
          status: AttendanceStatus.terlambat,
          scannedAt: '2026-11-30T09:15:00',
        ),
      ];

      final recaps = PercentageCalculator.buildParticipantRecaps(
        participants: participants,
        allAttendances: attendances,
        totalEvents: 2,
      );

      expect(recaps.first.participant.name, 'Budi');
      expect(recaps.first.formattedPercentage, '100,0%');
      expect(recaps.last.participant.name, 'Andi');
      expect(recaps.last.formattedPercentage, '50,0%');
    });
  });
}
