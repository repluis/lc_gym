import '../../domain/entities/rest_time.dart';
import '../../domain/repositories/rest_time_repository.dart';
import '../database/database_helper.dart';

class RestTimeRepositoryImpl implements RestTimeRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<String> create(RestTime restTime) async {
    final db = await _dbHelper.database;
    await db.insert(
      'rest_time',
      {
        'id': restTime.id,
        'name': restTime.name,
        'hours': restTime.hours,
        'minutes': restTime.minutes,
        'seconds': restTime.seconds,
        'created_at': restTime.createdAt.toIso8601String(),
        'updated_at': restTime.updatedAt.toIso8601String(),
      },
    );
    return restTime.id;
  }

  @override
  Future<RestTime?> getById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'rest_time',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;

    return _mapToRestTime(maps.first);
  }

  @override
  Future<RestTime?> getByName(String name) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'rest_time',
      where: 'name = ?',
      whereArgs: [name],
    );

    if (maps.isEmpty) return null;

    return _mapToRestTime(maps.first);
  }

  @override
  Future<List<RestTime>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query('rest_time');
    return maps.map((map) => _mapToRestTime(map)).toList();
  }

  @override
  Future<bool> update(RestTime restTime) async {
    final db = await _dbHelper.database;
    final count = await db.update(
      'rest_time',
      {
        'name': restTime.name,
        'hours': restTime.hours,
        'minutes': restTime.minutes,
        'seconds': restTime.seconds,
        'updated_at': restTime.updatedAt.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [restTime.id],
    );
    return count > 0;
  }

  @override
  Future<bool> delete(String id) async {
    final db = await _dbHelper.database;
    final count = await db.delete(
      'rest_time',
      where: 'id = ?',
      whereArgs: [id],
    );
    return count > 0;
  }

  RestTime _mapToRestTime(Map<String, dynamic> map) {
    return RestTime(
      id: map['id'] as String,
      name: map['name'] as String,
      hours: map['hours'] as int?,
      minutes: map['minutes'] as int?,
      seconds: map['seconds'] as int?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}

