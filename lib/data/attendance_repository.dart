import 'package:sqflite/sqflite.dart';
import '../domain/models/attendance.dart';
import 'db_helper.dart';

abstract class AttendanceRepository {
  Future<List<AttendanceModel>> getAllAttendances();
  Future<List<AttendanceModel>> getAttendancesByEvent(int eventId);
  Future<AttendanceModel?> getByEventAndParticipant(
    int eventId,
    int participantId,
  );
  Future<AttendanceModel> createAttendance(AttendanceModel attendance);
}

class SqliteAttendanceRepository implements AttendanceRepository {
  final DbHelper _dbHelper;

  SqliteAttendanceRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  @override
  Future<List<AttendanceModel>> getAllAttendances() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'attendances',
      orderBy: 'scanned_at DESC',
    );
    return rows.map(AttendanceModel.fromMap).toList();
  }

  @override
  Future<List<AttendanceModel>> getAttendancesByEvent(int eventId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'attendances',
      where: 'event_id = ?',
      whereArgs: [eventId],
      orderBy: 'scanned_at ASC',
    );
    return rows.map(AttendanceModel.fromMap).toList();
  }

  @override
  Future<AttendanceModel?> getByEventAndParticipant(
    int eventId,
    int participantId,
  ) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'attendances',
      where: 'event_id = ? AND participant_id = ?',
      whereArgs: [eventId, participantId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AttendanceModel.fromMap(rows.first);
  }

  @override
  Future<AttendanceModel> createAttendance(AttendanceModel attendance) async {
    final db = await _dbHelper.database;
    final id = await db.insert(
      'attendances',
      attendance.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    return attendance.copyWith(id: id);
  }
}
