import 'package:flutter/foundation.dart';
import '../../core/clock.dart';
import '../../data/attendance_repository.dart';
import '../../data/event_repository.dart';
import '../../data/participant_repository.dart';
import '../../domain/attendance_service.dart';
import '../../domain/models/attendance.dart';
import '../../domain/models/event.dart';
import '../../domain/models/participant.dart';
import '../../domain/models/participant_recap.dart';
import '../../domain/models/scan_result.dart';
import '../../domain/percentage_calculator.dart';

class QrasProvider extends ChangeNotifier {
  final EventRepository _eventRepository;
  final ParticipantRepository _participantRepository;
  final AttendanceRepository _attendanceRepository;
  final AttendanceService _attendanceService;

  List<EventModel> _events = [];
  List<ParticipantModel> _participants = [];
  List<AttendanceModel> _attendances = [];
  bool _isLoading = false;
  int? _selectedScannerParticipantId;

  QrasProvider({
    EventRepository? eventRepository,
    ParticipantRepository? participantRepository,
    AttendanceRepository? attendanceRepository,
    Clock? clock,
  })  : _eventRepository = eventRepository ?? SqliteEventRepository(),
        _participantRepository =
            participantRepository ?? SqliteParticipantRepository(),
        _attendanceRepository =
            attendanceRepository ?? SqliteAttendanceRepository(),
        _attendanceService = AttendanceService(
          eventRepository: eventRepository ?? SqliteEventRepository(),
          attendanceRepository:
              attendanceRepository ?? SqliteAttendanceRepository(),
          participantRepository:
              participantRepository ?? SqliteParticipantRepository(),
          clock: clock ?? const SystemClock(),
        );

  List<EventModel> get events => _events;
  List<ParticipantModel> get participants => _participants;
  List<AttendanceModel> get attendances => _attendances;
  bool get isLoading => _isLoading;
  int? get selectedScannerParticipantId => _selectedScannerParticipantId;

  void setSelectedScannerParticipant(int? id) {
    _selectedScannerParticipantId = id;
    notifyListeners();
  }

  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();
    try {
      _events = await _eventRepository.getAllEvents();
      _participants = await _participantRepository.getAllParticipants();
      _attendances = await _attendanceRepository.getAllAttendances();
      if (_selectedScannerParticipantId != null &&
          !_participants.any((p) => p.id == _selectedScannerParticipantId)) {
        _selectedScannerParticipantId =
            _participants.isNotEmpty ? _participants.first.id : null;
      } else if (_selectedScannerParticipantId == null &&
          _participants.isNotEmpty) {
        _selectedScannerParticipantId = _participants.first.id;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- CRUD Kegiatan ---
  Future<EventModel> addEvent(EventModel event) async {
    final created = await _eventRepository.createEvent(event);
    await loadAll();
    return created;
  }

  Future<void> updateEvent(EventModel event) async {
    await _eventRepository.updateEvent(event);
    await loadAll();
  }

  Future<void> deleteEvent(int id) async {
    await _eventRepository.deleteEvent(id);
    await loadAll();
  }

  // --- CRUD Peserta ---
  Future<ParticipantModel> addParticipant(ParticipantModel participant) async {
    final created = await _participantRepository.createParticipant(participant);
    await loadAll();
    return created;
  }

  Future<void> deleteParticipant(int id) async {
    await _participantRepository.deleteParticipant(id);
    await loadAll();
  }

  // --- Scan QR ---
  Future<ScanEvaluationResult> scanQr({
    required String rawQr,
    required int participantId,
  }) async {
    final result = await _attendanceService.processScan(
      rawQr: rawQr,
      participantId: participantId,
    );
    if (result.isAccepted) {
      _attendances = await _attendanceRepository.getAllAttendances();
      notifyListeners();
    }
    return result;
  }

  // --- Daftar Hadir per Kegiatan ---
  List<ParticipantAttendanceItem> getEventAttendanceRoster(int eventId) {
    final eventAttendances =
        _attendances.where((a) => a.eventId == eventId).toList();
    final mapByParticipant = <int, AttendanceModel>{
      for (final a in eventAttendances) a.participantId: a,
    };

    return _participants.map((p) {
      final record = mapByParticipant[p.id];
      return ParticipantAttendanceItem(
        participant: p,
        status: record?.status ?? AttendanceStatus.belumHadir,
        scannedAt: record?.scannedAt,
      );
    }).toList();
  }

  Map<AttendanceStatus, int> getEventSummaryCounts(int eventId) {
    final roster = getEventAttendanceRoster(eventId);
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

  // --- Rekap Persentase Seluruh Kegiatan ---
  List<ParticipantRecap> get participantRecaps {
    return PercentageCalculator.buildParticipantRecaps(
      participants: _participants,
      allAttendances: _attendances,
      totalEvents: _events.length,
    );
  }

  double get averageAttendancePercentage {
    final recaps = participantRecaps;
    if (recaps.isEmpty || _events.isEmpty) return 0.0;
    final sum = recaps.fold<double>(0.0, (acc, r) => acc + r.percentage);
    return double.parse((sum / recaps.length).toStringAsFixed(1));
  }

  String get formattedAverageAttendancePercentage {
    return PercentageCalculator.formatWithComma(averageAttendancePercentage);
  }
}
