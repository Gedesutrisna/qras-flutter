import '../domain/models/event.dart';
import 'db_helper.dart';

abstract class EventRepository {
  Future<List<EventModel>> getAllEvents();
  Future<EventModel?> getEventById(int id);
  Future<EventModel> createEvent(EventModel event);
  Future<int> updateEvent(EventModel event);
  Future<int> deleteEvent(int id);
}

class SqliteEventRepository implements EventRepository {
  final DbHelper _dbHelper;

  SqliteEventRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  @override
  Future<List<EventModel>> getAllEvents() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'events',
      orderBy: 'date DESC, start_time DESC, id DESC',
    );
    return rows.map(EventModel.fromMap).toList();
  }

  @override
  Future<EventModel?> getEventById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'events',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return EventModel.fromMap(rows.first);
  }

  @override
  Future<EventModel> createEvent(EventModel event) async {
    final db = await _dbHelper.database;
    final id = await db.insert('events', event.toMap());
    return event.copyWith(id: id);
  }

  @override
  Future<int> updateEvent(EventModel event) async {
    final db = await _dbHelper.database;
    return await db.update(
      'events',
      event.toMap(),
      where: 'id = ?',
      whereArgs: [event.id],
    );
  }

  @override
  Future<int> deleteEvent(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'events',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
