import 'package:uuid/uuid.dart';
import '../../domain/repositories/app_setting_repository.dart';
import '../database/database_constants.dart';
import '../database/database_helper.dart';

typedef _Db = DatabaseConstants;

class AppSettingRepositoryImpl implements AppSettingRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final Uuid _uuid = const Uuid();

  @override
  Future<String?> getValue(String key) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      _Db.tableAppSetting,
      columns: [_Db.columnValue],
      where: '${_Db.columnKey} = ? AND ${_Db.columnStatus} = ?',
      whereArgs: [key, _Db.statusActive],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return maps.first[_Db.columnValue] as String;
  }

  @override
  Future<void> setValue(String key, String value) async {
    final db = await _dbHelper.database;
    final now = DateTime.now().toIso8601String();
    final updated = await db.update(
      _Db.tableAppSetting,
      {
        _Db.columnValue: value,
        _Db.columnStatus: _Db.statusActive,
        _Db.columnUpdatedAt: now,
      },
      where: '${_Db.columnKey} = ?',
      whereArgs: [key],
    );
    if (updated > 0) return;

    await db.insert(_Db.tableAppSetting, {
      _Db.columnId: _uuid.v4(),
      _Db.columnKey: key,
      _Db.columnValue: value,
      _Db.columnStatus: _Db.statusActive,
      _Db.columnCreatedAt: now,
      _Db.columnUpdatedAt: now,
    });
  }
}
