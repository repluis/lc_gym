import '../../domain/entities/exercise_schedule.dart';
import '../../domain/repositories/exercise_schedule_repository.dart';
import '../database/database_constants.dart';
import '../database/database_helper.dart';

typedef _Db = DatabaseConstants;

class ExerciseScheduleRepositoryImpl implements ExerciseScheduleRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  static const String _active = '${_Db.columnStatus} = ${_Db.statusActive}';

  @override
  Future<String> create(ExerciseSchedule schedule) async {
    final db = await _dbHelper.database;

    // La tabla tiene UNIQUE(user_id, exercise_id, day_of_week): si existe una
    // fila (aunque esté eliminada) se reactiva en lugar de insertar otra.
    final existing = await db.query(
      _Db.tableExerciseSchedule,
      columns: [_Db.columnId],
      where: '${_Db.columnUserId} = ? AND ${_Db.columnExerciseId} = ? AND ${_Db.columnDayOfWeek} = ?',
      whereArgs: [schedule.userId, schedule.exerciseId, schedule.dayOfWeek],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      final id = existing.first[_Db.columnId] as String;
      await db.update(
        _Db.tableExerciseSchedule,
        {
          _Db.columnStatus: _Db.statusActive,
          _Db.columnUpdatedAt: schedule.updatedAt.toIso8601String(),
        },
        where: '${_Db.columnId} = ?',
        whereArgs: [id],
      );
      return id;
    }

    await db.insert(_Db.tableExerciseSchedule, {
      _Db.columnId: schedule.id,
      _Db.columnUserId: schedule.userId,
      _Db.columnExerciseId: schedule.exerciseId,
      _Db.columnDayOfWeek: schedule.dayOfWeek,
      _Db.columnStatus: _Db.statusActive,
      _Db.columnCreatedAt: schedule.createdAt.toIso8601String(),
      _Db.columnUpdatedAt: schedule.updatedAt.toIso8601String(),
    });
    return schedule.id;
  }

  @override
  Future<ExerciseSchedule?> getById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      _Db.tableExerciseSchedule,
      where: '${_Db.columnId} = ? AND $_active',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return _mapToExerciseSchedule(maps.first);
  }

  @override
  Future<List<ExerciseSchedule>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query(_Db.tableExerciseSchedule, where: _active);
    return maps.map(_mapToExerciseSchedule).toList();
  }

  @override
  Future<List<ExerciseSchedule>> getByUserId(String userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      _Db.tableExerciseSchedule,
      where: '${_Db.columnUserId} = ? AND $_active',
      whereArgs: [userId],
    );
    return maps.map(_mapToExerciseSchedule).toList();
  }

  @override
  Future<List<ExerciseSchedule>> getByUserIdAndDay(String userId, int dayOfWeek) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      _Db.tableExerciseSchedule,
      where: '${_Db.columnUserId} = ? AND ${_Db.columnDayOfWeek} = ? AND $_active',
      whereArgs: [userId, dayOfWeek],
      orderBy: '${_Db.columnCreatedAt} ASC',
    );
    return maps.map(_mapToExerciseSchedule).toList();
  }

  @override
  Future<List<String>> getExerciseIdsByUserAndDay(String userId, int dayOfWeek) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      _Db.tableExerciseSchedule,
      columns: [_Db.columnExerciseId],
      where: '${_Db.columnUserId} = ? AND ${_Db.columnDayOfWeek} = ? AND $_active',
      whereArgs: [userId, dayOfWeek],
      orderBy: '${_Db.columnCreatedAt} ASC',
    );
    return maps.map((m) => m[_Db.columnExerciseId] as String).toList();
  }

  @override
  Future<Set<int>> getDaysByUserAndExercise(String userId, String exerciseId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      _Db.tableExerciseSchedule,
      columns: [_Db.columnDayOfWeek],
      where: '${_Db.columnUserId} = ? AND ${_Db.columnExerciseId} = ? AND $_active',
      whereArgs: [userId, exerciseId],
    );
    return maps.map((m) => m[_Db.columnDayOfWeek] as int).toSet();
  }

  @override
  Future<bool> delete(String id) async {
    final db = await _dbHelper.database;
    final count = await db.update(
      _Db.tableExerciseSchedule,
      _deletedRow(),
      where: '${_Db.columnId} = ?',
      whereArgs: [id],
    );
    return count > 0;
  }

  @override
  Future<bool> deleteByUserExerciseAndDay(String userId, String exerciseId, int dayOfWeek) async {
    final db = await _dbHelper.database;
    final count = await db.update(
      _Db.tableExerciseSchedule,
      _deletedRow(),
      where: '${_Db.columnUserId} = ? AND ${_Db.columnExerciseId} = ? AND ${_Db.columnDayOfWeek} = ? AND $_active',
      whereArgs: [userId, exerciseId, dayOfWeek],
    );
    return count > 0;
  }

  Map<String, Object?> _deletedRow() => {
        _Db.columnStatus: _Db.statusDeleted,
        _Db.columnUpdatedAt: DateTime.now().toIso8601String(),
      };

  ExerciseSchedule _mapToExerciseSchedule(Map<String, dynamic> map) {
    return ExerciseSchedule(
      id: map[_Db.columnId] as String,
      userId: map[_Db.columnUserId] as String,
      exerciseId: map[_Db.columnExerciseId] as String,
      dayOfWeek: map[_Db.columnDayOfWeek] as int,
      createdAt: DateTime.parse(map[_Db.columnCreatedAt] as String),
      updatedAt: DateTime.parse(map[_Db.columnUpdatedAt] as String),
    );
  }
}
