import 'package:flutter_test/flutter_test.dart';
import 'package:qras/core/clock.dart';
import 'package:qras/data/attendance_repository.dart';
import 'package:qras/data/event_repository.dart';
import 'package:qras/data/participant_repository.dart';
import 'package:qras/domain/attendance_service.dart';
import 'package:qras/domain/models/attendance.dart';
import 'package:qras/domain/models/event.dart';
import 'package:qras/domain/models/participant.dart';

class InMemoryEventRepository implements EventRepository {
  final Map<int, EventModel> _events = {};
  int _nextId = 1;

  @override
  Future<EventModel> createEvent(EventModel event) async {
    final id = event.id ?? _nextId++;
    final saved = event.copyWith(id: id);
    _events[id] = saved;
    return saved;
  }

  @override
  Future<int> deleteEvent(int id) async {
    return _events.remove(id) != null ? 1 : 0;
  }

  @override
  Future<List<EventModel>> getAllEvents() async {
    return _events.values.toList();
  }

  @override
  Future<EventModel?> getEventById(int id) async {
    return _events[id];
  }

  @override
  Future<int> updateEvent(EventModel event) async {
    if (event.id == null || !_events.containsKey(event.id)) return 0;
    _events[event.id!] = event;
    return 1;
  }
}

class InMemoryParticipantRepository implements ParticipantRepository {
  final Map<int, ParticipantModel> _participants = {};
  int _nextId = 1;

  @override
  Future<ParticipantModel> createParticipant(
      ParticipantModel participant) async {
    final id = participant.id ?? _nextId++;
    final saved = participant.copyWith(id: id);
    _participants[id] = saved;
    return saved;
  }

  @override
  Future<int> deleteParticipant(int id) async {
    return _participants.remove(id) != null ? 1 : 0;
  }

  @override
  Future<List<ParticipantModel>> getAllParticipants() async {
    return _participants.values.toList();
  }

  @override
  Future<ParticipantModel?> getParticipantById(int id) async {
    return _participants[id];
  }
}

class InMemoryAttendanceRepository implements AttendanceRepository {
  final List<AttendanceModel> _items = [];
  int _nextId = 1;

  @override
  Future<AttendanceModel> createAttendance(AttendanceModel attendance) async {
    final duplicate = await getByEventAndParticipant(
      attendance.eventId,
      attendance.participantId,
    );
    if (duplicate != null) {
      throw StateError('Duplicate attendance for event and participant');
    }
    final saved = attendance.copyWith(id: _nextId++);
    _items.add(saved);
    return saved;
  }

  @override
  Future<List<AttendanceModel>> getAllAttendances() async {
    return List.unmodifiable(_items);
  }

  @override
  Future<List<AttendanceModel>> getAttendancesByEvent(int eventId) async {
    return _items.where((a) => a.eventId == eventId).toList();
  }

  @override
  Future<AttendanceModel?> getByEventAndParticipant(
    int eventId,
    int participantId,
  ) async {
    for (final item in _items) {
      if (item.eventId == eventId && item.participantId == participantId) {
        return item;
      }
    }
    return null;
  }
}

void main() {
  late InMemoryEventRepository eventRepo;
  late InMemoryParticipantRepository participantRepo;
  late InMemoryAttendanceRepository attendanceRepo;
  late EventModel sampleEvent;
  late ParticipantModel sampleParticipant;

  setUp(() async {
    eventRepo = InMemoryEventRepository();
    participantRepo = InMemoryParticipantRepository();
    attendanceRepo = InMemoryAttendanceRepository();

    sampleEvent = await eventRepo.createEvent(
      const EventModel(
        id: 12,
        name: 'Rapat Umum Anggota',
        date: '2026-11-30',
        startTime: '09:00',
        secretCode: 'A7K2QX',
      ),
    );

    sampleParticipant = await participantRepo.createParticipant(
      const ParticipantModel(
        id: 1,
        name: 'Budi Santoso',
        memberId: 'NIM-001',
      ),
    );
  });

  AttendanceService createServiceAt(DateTime scanTime) {
    return AttendanceService(
      eventRepository: eventRepo,
      attendanceRepository: attendanceRepo,
      participantRepository: participantRepo,
      clock: FixedClock(scanTime),
    );
  }

  group('AttendanceService Validation & Time Rules', () {
    test('T1: Mulai 09.00, scan 09.10 -> Hadir (batas inklusif 10:00)', () async {
      final service = createServiceAt(DateTime(2026, 11, 30, 9, 10, 0));
      final result = await service.processScan(
        rawQr: sampleEvent.toQrPayload(),
        participantId: sampleParticipant.id!,
      );

      expect(result.isAccepted, isTrue);
      expect(result.status, AttendanceStatus.hadir);
      expect((await attendanceRepo.getAllAttendances()).length, 1);
    });

    test('T2: Mulai 09.00, scan 09.11 -> Terlambat', () async {
      final service = createServiceAt(DateTime(2026, 11, 30, 9, 11, 0));
      final result = await service.processScan(
        rawQr: sampleEvent.toQrPayload(),
        participantId: sampleParticipant.id!,
      );

      expect(result.isAccepted, isTrue);
      expect(result.status, AttendanceStatus.terlambat);
      expect((await attendanceRepo.getAllAttendances()).length, 1);
    });

    test('T7: Mulai 09.00, scan 09.30.00 -> Terlambat (batas inklusif 30:00)',
        () async {
      final service = createServiceAt(DateTime(2026, 11, 30, 9, 30, 0));
      final result = await service.processScan(
        rawQr: sampleEvent.toQrPayload(),
        participantId: sampleParticipant.id!,
      );

      expect(result.isAccepted, isTrue);
      expect(result.status, AttendanceStatus.terlambat);
      expect((await attendanceRepo.getAllAttendances()).length, 1);
    });

    test('T3: Mulai 09.00, scan 09.31 -> ditolak & tidak disimpan', () async {
      final service = createServiceAt(DateTime(2026, 11, 30, 9, 31, 0));
      final result = await service.processScan(
        rawQr: sampleEvent.toQrPayload(),
        participantId: sampleParticipant.id!,
      );

      expect(result.isAccepted, isFalse);
      expect(result.status, AttendanceStatus.ditolak);
      expect(result.message, 'Waktu absen sudah ditutup');
      expect((await attendanceRepo.getAllAttendances()), isEmpty);
    });

    test('T4: Scan kedua peserta yang sama -> ditolak "Kamu sudah tercatat"',
        () async {
      final serviceFirst = createServiceAt(DateTime(2026, 11, 30, 9, 0, 0));
      final firstResult = await serviceFirst.processScan(
        rawQr: sampleEvent.toQrPayload(),
        participantId: sampleParticipant.id!,
      );
      expect(firstResult.isAccepted, isTrue);

      final serviceSecond = createServiceAt(DateTime(2026, 11, 30, 9, 5, 0));
      final secondResult = await serviceSecond.processScan(
        rawQr: sampleEvent.toQrPayload(),
        participantId: sampleParticipant.id!,
      );

      expect(secondResult.isAccepted, isFalse);
      expect(secondResult.status, AttendanceStatus.ditolak);
      expect(secondResult.message, 'Kamu sudah tercatat');
      expect((await attendanceRepo.getAllAttendances()).length, 1);
    });

    test('T6: Kode rahasia salah -> ditolak "Kode QR tidak valid"', () async {
      final service = createServiceAt(DateTime(2026, 11, 30, 9, 5, 0));
      final result = await service.processScan(
        rawQr: '{"id": 12, "code": "SALAH1"}',
        participantId: sampleParticipant.id!,
      );

      expect(result.isAccepted, isFalse);
      expect(result.status, AttendanceStatus.ditolak);
      expect(result.message, 'Kode QR tidak valid');
      expect((await attendanceRepo.getAllAttendances()), isEmpty);
    });

    test('Format QR bukan JSON valid -> ditolak "Kode QR tidak valid"',
        () async {
      final service = createServiceAt(DateTime(2026, 11, 30, 9, 5, 0));
      final result = await service.processScan(
        rawQr: 'BUKAN-JSON-QR',
        participantId: sampleParticipant.id!,
      );

      expect(result.isAccepted, isFalse);
      expect(result.status, AttendanceStatus.ditolak);
      expect(result.message, 'Kode QR tidak valid');
    });

    test('Scan sebelum jam mulai (08.50) -> Hadir', () async {
      final service = createServiceAt(DateTime(2026, 11, 30, 8, 50, 0));
      final result = await service.processScan(
        rawQr: sampleEvent.toQrPayload(),
        participantId: sampleParticipant.id!,
      );

      expect(result.isAccepted, isTrue);
      expect(result.status, AttendanceStatus.hadir);
    });
  });
}
