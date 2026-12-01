import '../domain/models/participant.dart';
import 'db_helper.dart';

abstract class ParticipantRepository {
  Future<List<ParticipantModel>> getAllParticipants();
  Future<ParticipantModel?> getParticipantById(int id);
  Future<ParticipantModel> createParticipant(ParticipantModel participant);
  Future<int> deleteParticipant(int id);
}

class SqliteParticipantRepository implements ParticipantRepository {
  final DbHelper _dbHelper;

  SqliteParticipantRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  @override
  Future<List<ParticipantModel>> getAllParticipants() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'participants',
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(ParticipantModel.fromMap).toList();
  }

  @override
  Future<ParticipantModel?> getParticipantById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'participants',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ParticipantModel.fromMap(rows.first);
  }

  @override
  Future<ParticipantModel> createParticipant(
      ParticipantModel participant) async {
    final db = await _dbHelper.database;
    final id = await db.insert('participants', participant.toMap());
    return participant.copyWith(id: id);
  }

  @override
  Future<int> deleteParticipant(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'participants',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
