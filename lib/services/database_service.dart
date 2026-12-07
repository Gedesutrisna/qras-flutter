import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/attendance.dart';
import '../models/event.dart';
import '../models/participant.dart';

/// Layanan database SQLite lokal untuk menyimpan kegiatan, peserta, dan kehadiran.
class DatabaseService {
  static final DatabaseService instance = DatabaseService._();
  static Database? _database;

  DatabaseService._();

  /// Konstruktor untuk subclass pengujian (in-memory) tanpa membuka SQLite asli.
  DatabaseService.protected();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('qras_attendance.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE events (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        date TEXT NOT NULL,
        start_time TEXT NOT NULL,
        secret_code TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE participants (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        member_id TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE attendances (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        event_id INTEGER NOT NULL,
        participant_id INTEGER NOT NULL,
        status TEXT NOT NULL,
        scanned_at TEXT NOT NULL,
        FOREIGN KEY (event_id) REFERENCES events (id) ON DELETE CASCADE,
        FOREIGN KEY (participant_id) REFERENCES participants (id) ON DELETE CASCADE,
        UNIQUE(event_id, participant_id)
      )
    ''');
  }

  // --- CRUD Kegiatan (events) ---

  Future<List<EventModel>> getAllEvents() async {
    final db = await database;
    final rows = await db.query(
      'events',
      orderBy: 'date DESC, start_time DESC, id DESC',
    );
    return rows.map(EventModel.fromMap).toList();
  }

  Future<EventModel?> getEventById(int id) async {
    final db = await database;
    final rows = await db.query(
      'events',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return EventModel.fromMap(rows.first);
  }

  Future<EventModel> createEvent(EventModel event) async {
    final db = await database;
    final id = await db.insert('events', event.toMap());
    return event.copyWith(id: id);
  }

  Future<int> updateEvent(EventModel event) async {
    final db = await database;
    return db.update(
      'events',
      event.toMap(),
      where: 'id = ?',
      whereArgs: [event.id],
    );
  }

  Future<int> deleteEvent(int id) async {
    final db = await database;
    return db.delete(
      'events',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- CRUD Peserta (participants) ---

  Future<List<ParticipantModel>> getAllParticipants() async {
    final db = await database;
    final rows = await db.query(
      'participants',
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(ParticipantModel.fromMap).toList();
  }

  Future<ParticipantModel?> getParticipantById(int id) async {
    final db = await database;
    final rows = await db.query(
      'participants',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ParticipantModel.fromMap(rows.first);
  }

  Future<ParticipantModel> createParticipant(
    ParticipantModel participant,
  ) async {
    final db = await database;
    final id = await db.insert('participants', participant.toMap());
    return participant.copyWith(id: id);
  }

  Future<int> updateParticipant(ParticipantModel participant) async {
    final db = await database;
    return db.update(
      'participants',
      participant.toMap(),
      where: 'id = ?',
      whereArgs: [participant.id],
    );
  }

  Future<int> deleteParticipant(int id) async {
    final db = await database;
    return db.delete(
      'participants',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- Kehadiran (attendances) ---

  Future<List<AttendanceModel>> getAllAttendances() async {
    final db = await database;
    final rows = await db.query(
      'attendances',
      orderBy: 'scanned_at DESC',
    );
    return rows.map(AttendanceModel.fromMap).toList();
  }

  Future<AttendanceModel?> getByEventAndParticipant(
    int eventId,
    int participantId,
  ) async {
    final db = await database;
    final rows = await db.query(
      'attendances',
      where: 'event_id = ? AND participant_id = ?',
      whereArgs: [eventId, participantId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AttendanceModel.fromMap(rows.first);
  }

  Future<AttendanceModel> createAttendance(AttendanceModel attendance) async {
    final db = await database;
    final id = await db.insert(
      'attendances',
      attendance.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    return attendance.copyWith(id: id);
  }
}
