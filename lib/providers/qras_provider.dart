import 'package:flutter/foundation.dart';
import '../logic/recap_calculator.dart';
import '../models/attendance.dart';
import '../models/attendance_status.dart';
import '../models/event.dart';
import '../models/participant.dart';
import '../models/participant_recap.dart';
import '../models/scan_result.dart';
import '../services/attendance_service.dart';
import '../services/database_service.dart';
import '../utils/clock.dart';

/// State management aplikasi QRAS menggunakan Provider + ChangeNotifier.
/// Hanya menyimpan state UI dan meneruskan aksi ke [DatabaseService] / [AttendanceService].
class QrasProvider extends ChangeNotifier {
  final DatabaseService _db;
  final AttendanceService _attendanceService;

  List<EventModel> _events = [];
  List<ParticipantModel> _participants = [];
  List<AttendanceModel> _attendances = [];
  bool _isLoading = false;
  String? _errorMessage;
  int? _selectedScannerParticipantId;

  QrasProvider({
    DatabaseService? databaseService,
    Clock clock = const SystemClock(),
  })  : _db = databaseService ?? DatabaseService.instance,
        _attendanceService = AttendanceService(
          databaseService: databaseService ?? DatabaseService.instance,
          clock: clock,
        );

  List<EventModel> get events => _events;
  List<ParticipantModel> get participants => _participants;
  List<AttendanceModel> get attendances => _attendances;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int? get selectedScannerParticipantId => _selectedScannerParticipantId;

  void setSelectedScannerParticipant(int? id) {
    _selectedScannerParticipantId = id;
    notifyListeners();
  }

  /// Memuat seluruh data dari database SQLite lokal.
  /// Jika gagal, menyimpan pesan error ke [errorMessage] agar UI dapat menampilkan tombol Coba lagi.
  Future<void> loadAll() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _events = await _db.getAllEvents();
      _participants = await _db.getAllParticipants();
      _attendances = await _db.getAllAttendances();

      if (_selectedScannerParticipantId != null &&
          !_participants.any((p) => p.id == _selectedScannerParticipantId)) {
        _selectedScannerParticipantId =
            _participants.isNotEmpty ? _participants.first.id : null;
      } else if (_selectedScannerParticipantId == null &&
          _participants.isNotEmpty) {
        _selectedScannerParticipantId = _participants.first.id;
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat data dari penyimpanan lokal: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- CRUD Kegiatan ---

  Future<EventModel> addEvent(EventModel event) async {
    try {
      final created = await _db.createEvent(event);
      await loadAll();
      return created;
    } catch (e) {
      _errorMessage = 'Gagal menyimpan kegiatan: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateEvent(EventModel event) async {
    try {
      await _db.updateEvent(event);
      await loadAll();
    } catch (e) {
      _errorMessage = 'Gagal memperbarui kegiatan: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteEvent(int id) async {
    try {
      await _db.deleteEvent(id);
      await loadAll();
    } catch (e) {
      _errorMessage = 'Gagal menghapus kegiatan: $e';
      notifyListeners();
      rethrow;
    }
  }

  // --- CRUD Peserta ---

  /// Mengecek apakah ID anggota sudah dipakai oleh peserta lain (untuk validasi form).
  bool isMemberIdDuplicate(String memberId, {int? excludeParticipantId}) {
    final normalized = memberId.trim().toLowerCase();
    return _participants.any(
      (p) =>
          p.id != excludeParticipantId &&
          p.memberId.trim().toLowerCase() == normalized,
    );
  }

  Future<ParticipantModel> addParticipant(ParticipantModel participant) async {
    try {
      final created = await _db.createParticipant(participant);
      await loadAll();
      return created;
    } catch (e) {
      _errorMessage = 'Gagal menambahkan peserta: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateParticipant(ParticipantModel participant) async {
    try {
      await _db.updateParticipant(participant);
      await loadAll();
    } catch (e) {
      _errorMessage = 'Gagal memperbarui data peserta: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteParticipant(int id) async {
    try {
      await _db.deleteParticipant(id);
      await loadAll();
    } catch (e) {
      _errorMessage = 'Gagal menghapus peserta: $e';
      notifyListeners();
      rethrow;
    }
  }

  // --- Scan QR ---

  Future<ScanEvaluationResult> scanQr({
    required String rawQr,
    required int participantId,
  }) async {
    try {
      final result = await _attendanceService.processScan(
        rawQr: rawQr,
        participantId: participantId,
      );
      if (result.isAccepted) {
        _attendances = await _db.getAllAttendances();
        notifyListeners();
      }
      return result;
    } catch (e) {
      return ScanEvaluationResult.rejected(
        message: 'Terjadi kesalahan saat memproses scan: $e',
      );
    }
  }

  // --- Tampilan Daftar Hadir & Rekap (memakai RecapCalculator) ---

  List<ParticipantAttendanceItem> getEventAttendanceRoster(int eventId) {
    return RecapCalculator.buildEventRoster(
      eventId: eventId,
      participants: _participants,
      allAttendances: _attendances,
    );
  }

  Map<AttendanceStatus, int> getEventSummaryCounts(int eventId) {
    final roster = getEventAttendanceRoster(eventId);
    return RecapCalculator.countEventSummary(roster);
  }

  List<ParticipantRecap> get participantRecaps {
    return RecapCalculator.buildParticipantRecaps(
      participants: _participants,
      allAttendances: _attendances,
      totalEvents: _events.length,
    );
  }

  double get averageAttendancePercentage {
    return RecapCalculator.calculateAveragePercentage(
      recaps: participantRecaps,
      totalEvents: _events.length,
    );
  }

  String get formattedAverageAttendancePercentage {
    return RecapCalculator.formatWithComma(averageAttendancePercentage);
  }
}
