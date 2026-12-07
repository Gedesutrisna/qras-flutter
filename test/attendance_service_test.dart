import 'package:flutter_test/flutter_test.dart';
import 'package:qras/models/attendance.dart';
import 'package:qras/models/attendance_status.dart';
import 'package:qras/models/event.dart';
import 'package:qras/models/participant.dart';
import 'package:qras/services/attendance_service.dart';
import 'package:qras/services/database_service.dart';
import 'package:qras/utils/clock.dart';

/// Implementasi DatabaseService di memori untuk pengujian tanpa SQLite asli.
class MemoryDatabaseService extends DatabaseService {
  MemoryDatabaseService() : super.protected();

  final Map<int, EventModel> _events = {};
  final Map<int, ParticipantModel> _participants = {};
  final List<AttendanceModel> _attendances = [];
  int _nextEventId = 1;
  int _nextParticipantId = 1;
  int _nextAttendanceId = 1;

  @override
  Future<EventModel> createEvent(EventModel event) async {
    final id = event.id ?? _nextEventId++;
    final saved = event.copyWith(id: id);
    _events[id] = saved;
    return saved;
  }

  @override
  Future<EventModel?> getEventById(int id) async => _events[id];

  @override
  Future<List<EventModel>> getAllEvents() async => _events.values.toList();

  @override
  Future<int> updateEvent(EventModel event) async {
    if (event.id == null || !_events.containsKey(event.id)) return 0;
    _events[event.id!] = event;
    return 1;
  }

  @override
  Future<int> deleteEvent(int id) async =>
      _events.remove(id) != null ? 1 : 0;

  @override
  Future<ParticipantModel> createParticipant(
    ParticipantModel participant,
  ) async {
    final id = participant.id ?? _nextParticipantId++;
    final saved = participant.copyWith(id: id);
    _participants[id] = saved;
    return saved;
  }

  @override
  Future<ParticipantModel?> getParticipantById(int id) async =>
      _participants[id];

  @override
  Future<List<ParticipantModel>> getAllParticipants() async =>
      _participants.values.toList();

  @override
  Future<int> updateParticipant(ParticipantModel participant) async {
    if (participant.id == null || !_participants.containsKey(participant.id)) {
      return 0;
    }
    _participants[participant.id!] = participant;
    return 1;
  }

  @override
  Future<int> deleteParticipant(int id) async =>
      _participants.remove(id) != null ? 1 : 0;

  @override
  Future<AttendanceModel> createAttendance(AttendanceModel attendance) async {
    final duplicate = await getByEventAndParticipant(
      attendance.eventId,
      attendance.participantId,
    );
    if (duplicate != null) {
      throw StateError('Peserta sudah tercatat pada kegiatan ini');
    }
    final saved = attendance.copyWith(id: _nextAttendanceId++);
    _attendances.add(saved);
    return saved;
  }

  @override
  Future<List<AttendanceModel>> getAllAttendances() async =>
      List.unmodifiable(_attendances);

  @override
  Future<AttendanceModel?> getByEventAndParticipant(
    int eventId,
    int participantId,
  ) async {
    for (final item in _attendances) {
      if (item.eventId == eventId && item.participantId == participantId) {
        return item;
      }
    }
    return null;
  }
}

void main() {
  late MemoryDatabaseService db;
  late EventModel sampleEvent;
  late ParticipantModel sampleParticipant;

  setUp(() async {
    db = MemoryDatabaseService();
    sampleEvent = await db.createEvent(
      const EventModel(
        id: 12,
        name: 'Rapat Umum Anggota',
        date: '2026-11-30',
        startTime: '09:00',
        secretCode: 'A7K2QX',
      ),
    );
    sampleParticipant = await db.createParticipant(
      const ParticipantModel(
        id: 1,
        name: 'Budi Santoso',
        memberId: 'NIM-001',
      ),
    );
  });

  AttendanceService buatServicePadaWaktu(DateTime waktuScan) {
    return AttendanceService(
      databaseService: db,
      clock: FixedClock(waktuScan),
    );
  }

  group('Pengujian Aturan Validasi & Waktu Scan QR', () {
    test('Mulai 09.00, scan tepat 09.10.00 menghasilkan status Hadir',
        () async {
      final service = buatServicePadaWaktu(DateTime(2026, 11, 30, 9, 10, 0));
      final result = await service.processScan(
        rawQr: sampleEvent.toQrPayload(),
        participantId: sampleParticipant.id!,
      );

      expect(result.isAccepted, isTrue);
      expect(result.status, AttendanceStatus.hadir);
      expect((await db.getAllAttendances()).length, 1);
    });

    test('Mulai 09.00, scan 09.11.00 menghasilkan status Terlambat', () async {
      final service = buatServicePadaWaktu(DateTime(2026, 11, 30, 9, 11, 0));
      final result = await service.processScan(
        rawQr: sampleEvent.toQrPayload(),
        participantId: sampleParticipant.id!,
      );

      expect(result.isAccepted, isTrue);
      expect(result.status, AttendanceStatus.terlambat);
      expect((await db.getAllAttendances()).length, 1);
    });

    test('Mulai 09.00, scan tepat di batas 09.30.00 tetap diterima Terlambat',
        () async {
      final service = buatServicePadaWaktu(DateTime(2026, 11, 30, 9, 30, 0));
      final result = await service.processScan(
        rawQr: sampleEvent.toQrPayload(),
        participantId: sampleParticipant.id!,
      );

      expect(result.isAccepted, isTrue);
      expect(result.status, AttendanceStatus.terlambat);
      expect((await db.getAllAttendances()).length, 1);
    });

    test('Mulai 09.00, scan 09.31.00 ditolak dan tidak disimpan ke database',
        () async {
      final service = buatServicePadaWaktu(DateTime(2026, 11, 30, 9, 31, 0));
      final result = await service.processScan(
        rawQr: sampleEvent.toQrPayload(),
        participantId: sampleParticipant.id!,
      );

      expect(result.isAccepted, isFalse);
      expect(result.status, AttendanceStatus.ditolak);
      expect(result.message, 'Waktu absen sudah ditutup');
      expect(await db.getAllAttendances(), isEmpty);
    });

    test('Scan kedua oleh peserta yang sama pada kegiatan yang sama ditolak',
        () async {
      final servicePertama =
          buatServicePadaWaktu(DateTime(2026, 11, 30, 9, 0, 0));
      final hasilPertama = await servicePertama.processScan(
        rawQr: sampleEvent.toQrPayload(),
        participantId: sampleParticipant.id!,
      );
      expect(hasilPertama.isAccepted, isTrue);

      final serviceKedua =
          buatServicePadaWaktu(DateTime(2026, 11, 30, 9, 5, 0));
      final hasilKedua = await serviceKedua.processScan(
        rawQr: sampleEvent.toQrPayload(),
        participantId: sampleParticipant.id!,
      );

      expect(hasilKedua.isAccepted, isFalse);
      expect(hasilKedua.status, AttendanceStatus.ditolak);
      expect(hasilKedua.message, 'Kamu sudah tercatat');
      expect((await db.getAllAttendances()).length, 1);
    });

    test('Scan dengan kode rahasia salah ditolak dengan pesan Kode QR tidak valid',
        () async {
      final service = buatServicePadaWaktu(DateTime(2026, 11, 30, 9, 5, 0));
      final result = await service.processScan(
        rawQr: '{"id": 12, "code": "SALAH1"}',
        participantId: sampleParticipant.id!,
      );

      expect(result.isAccepted, isFalse);
      expect(result.status, AttendanceStatus.ditolak);
      expect(result.message, 'Kode QR tidak valid');
      expect(await db.getAllAttendances(), isEmpty);
    });

    test('Scan QR dengan format bukan JSON valid ditolak', () async {
      final service = buatServicePadaWaktu(DateTime(2026, 11, 30, 9, 5, 0));
      final result = await service.processScan(
        rawQr: 'BUKAN-JSON-QR',
        participantId: sampleParticipant.id!,
      );

      expect(result.isAccepted, isFalse);
      expect(result.status, AttendanceStatus.ditolak);
      expect(result.message, 'Kode QR tidak valid');
    });

    test('Scan sebelum jam mulai kegiatan (08.50) tetap dihitung Hadir',
        () async {
      final service = buatServicePadaWaktu(DateTime(2026, 11, 30, 8, 50, 0));
      final result = await service.processScan(
        rawQr: sampleEvent.toQrPayload(),
        participantId: sampleParticipant.id!,
      );

      expect(result.isAccepted, isTrue);
      expect(result.status, AttendanceStatus.hadir);
    });

    test('Scan QR untuk ID kegiatan yang tidak ada di database ditolak',
        () async {
      final service = buatServicePadaWaktu(DateTime(2026, 11, 30, 9, 5, 0));
      final result = await service.processScan(
        rawQr: '{"id": 999, "code": "A7K2QX"}',
        participantId: sampleParticipant.id!,
      );

      expect(result.isAccepted, isFalse);
      expect(result.status, AttendanceStatus.ditolak);
      expect(result.message, 'Kegiatan tidak ditemukan');
    });
  });
}
