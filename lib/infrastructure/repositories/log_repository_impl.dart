import '../../domain/entities/log.dart';
import '../../domain/repositories/log_repository.dart';
import '../database/database_helper.dart';

class LogRepositoryImpl implements LogRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<String> create(Log log) async {
    final db = await _dbHelper.database;
    await db.insert(
      'log',
      {
        'id': log.id,
        'user_name': log.userName,
        'type': log.type,
        'description': log.description,
        'file_name': log.fileName,
        'function': log.function,
        'created_at': log.createdAt.toIso8601String(),
        'updated_at': log.updatedAt.toIso8601String(),
      },
    );
    return log.id;
  }

  @override
  Future<List<Log>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query('log', orderBy: 'created_at DESC');
    return maps.map((map) => _mapToLog(map)).toList();
  }

  @override
  Future<List<Log>> getByType(String type) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'log',
      where: 'type = ?',
      whereArgs: [type],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => _mapToLog(map)).toList();
  }

  @override
  Future<List<Log>> getByUserName(String userName) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'log',
      where: 'user_name = ?',
      whereArgs: [userName],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => _mapToLog(map)).toList();
  }

  Log _mapToLog(Map<String, dynamic> map) {
    return Log(
      id: map['id'] as String,
      userName: map['user_name'] as String,
      type: map['type'] as String,
      description: map['description'] as String,
      fileName: map['file_name'] as String,
      function: map['function'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}

