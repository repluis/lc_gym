import '../../domain/entities/rest_time.dart';
import '../../domain/repositories/rest_time_repository.dart';
import '../database/database_constants.dart';
import '../database/database_helper.dart';

typedef _Db = DatabaseConstants;

class RestTimeRepositoryImpl implements RestTimeRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  static const String _active = '${_Db.columnStatus} = ${_Db.statusActive}';

  @override
  Future<String> create(RestTime restTime) async {
    final db = await _dbHelper.database;
    await db.insert(_Db.tableRestTime, {
      _Db.columnId: restTime.id,
      ..._toRow(restTime),
      _Db.columnStatus: _Db.statusActive,
      _Db.columnCreatedAt: restTime.createdAt.toIso8601String(),
    });
    return restTime.id;
  }

  @override
  Future<RestTime?> getById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      _Db.tableRestTime,
      where: '${_Db.columnId} = ? AND $_active',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return _mapToRestTime(maps.first);
  }

  @override
  Future<RestTime?> getByName(String name) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      _Db.tableRestTime,
      where: '${_Db.columnName} = ? AND $_active',
      whereArgs: [name],
    );
    if (maps.isEmpty) return null;
    return _mapToRestTime(maps.first);
  }

  @override
  Future<List<RestTime>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query(_Db.tableRestTime, where: _active);
    return maps.map(_mapToRestTime).toList();
  }

  @override
  Future<bool> update(RestTime restTime) async {
    final db = await _dbHelper.database;
    final count = await db.update(
      _Db.tableRestTime,
      _toRow(restTime),
      where: '${_Db.columnId} = ?',
      whereArgs: [restTime.id],
    );
    return count > 0;
  }

  @override
  Future<bool> delete(String id) async {
    final db = await _dbHelper.database;
    final count = await db.update(
      _Db.tableRestTime,
      {
        _Db.columnStatus: _Db.statusDeleted,
        _Db.columnUpdatedAt: DateTime.now().toIso8601String(),
      },
      where: '${_Db.columnId} = ?',
      whereArgs: [id],
    );
    return count > 0;
  }

  Map<String, Object?> _toRow(RestTime restTime) => {
        _Db.columnName: restTime.name,
        _Db.columnHours: restTime.hours,
        _Db.columnMinutes: restTime.minutes,
        _Db.columnSeconds: restTime.seconds,
        _Db.columnUpdatedAt: restTime.updatedAt.toIso8601String(),
      };

  RestTime _mapToRestTime(Map<String, dynamic> map) {
    return RestTime(
      id: map[_Db.columnId] as String,
      name: map[_Db.columnName] as String,
      hours: map[_Db.columnHours] as int?,
      minutes: map[_Db.columnMinutes] as int?,
      seconds: map[_Db.columnSeconds] as int?,
      createdAt: DateTime.parse(map[_Db.columnCreatedAt] as String),
      updatedAt: DateTime.parse(map[_Db.columnUpdatedAt] as String),
    );
  }
}
