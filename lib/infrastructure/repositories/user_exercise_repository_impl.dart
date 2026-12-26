import 'package:sqflite/sqflite.dart';
import '../../domain/entities/user_exercise.dart';
import '../../domain/repositories/user_exercise_repository.dart';
import '../../domain/value_objects/exercise_series_summary.dart';
import '../database/database_constants.dart';
import '../database/database_helper.dart';
import '../database/date_keys.dart';

typedef _Db = DatabaseConstants;

class UserExerciseRepositoryImpl implements UserExerciseRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  static const String _active = '${_Db.columnStatus} = ${_Db.statusActive}';
  static const String _userExerciseDay =
      '${_Db.columnUserId} = ? AND ${_Db.columnExerciseId} = ? '
      'AND ${_Db.columnDate} >= ? AND ${_Db.columnDate} < ? AND $_active';

  @override
  Future<String> create(UserExercise userExercise) async {
    final db = await _dbHelper.database;
    await db.insert(_Db.tableUserExercise, {
      _Db.columnId: userExercise.id,
      ..._toRow(userExercise),
      _Db.columnStatus: _Db.statusActive,
      _Db.columnCreatedAt: userExercise.createdAt.toIso8601String(),
    });
    return userExercise.id;
  }

  @override
  Future<UserExercise?> getById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      _Db.tableUserExercise,
      where: '${_Db.columnId} = ? AND $_active',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return _mapToUserExercise(maps.first);
  }

  @override
  Future<List<UserExercise>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query(_Db.tableUserExercise, where: _active);
    return maps.map(_mapToUserExercise).toList();
  }

  @override
  Future<List<UserExercise>> getByUserId(String userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      _Db.tableUserExercise,
      where: '${_Db.columnUserId} = ? AND $_active',
      whereArgs: [userId],
    );
    return maps.map(_mapToUserExercise).toList();
  }

  @override
  Future<List<UserExercise>> getByExerciseId(String exerciseId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      _Db.tableUserExercise,
      where: '${_Db.columnExerciseId} = ? AND $_active',
      whereArgs: [exerciseId],
    );
    return maps.map(_mapToUserExercise).toList();
  }

  @override
  Future<List<UserExercise>> getByUserExerciseAndDay(
    String userId,
    String exerciseId,
    DateTime day,
  ) async {
    final db = await _dbHelper.database;
    final (start, end) = DateKeys.dayRange(day);
    final maps = await db.query(
      _Db.tableUserExercise,
      where: _userExerciseDay,
      whereArgs: [userId, exerciseId, start, end],
      orderBy: '${_Db.columnCreatedAt} ASC',
    );
    return maps.map(_mapToUserExercise).toList();
  }

  @override
  Future<int> countByUserExerciseAndDay(
    String userId,
    String exerciseId,
    DateTime day,
  ) async {
    final db = await _dbHelper.database;
    final (start, end) = DateKeys.dayRange(day);
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM ${_Db.tableUserExercise} WHERE $_userExerciseDay',
      [userId, exerciseId, start, end],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  @override
  Future<ExerciseSeriesSummary> getSummaryByExercise(String exerciseId) async {
    final db = await _dbHelper.database;
    final where = '${_Db.columnExerciseId} = ? AND $_active';
    final aggregate = await db.rawQuery(
      'SELECT COUNT(*) AS series_count, '
      'MAX(${_Db.columnWeight}) AS max_weight, '
      'MIN(${_Db.columnRepetitions}) AS min_reps, '
      'MAX(${_Db.columnRepetitions}) AS max_reps '
      'FROM ${_Db.tableUserExercise} WHERE $where',
      [exerciseId],
    );
    final row = aggregate.first;
    final count = (row['series_count'] as num?)?.toInt() ?? 0;
    if (count == 0) return const ExerciseSeriesSummary(seriesCount: 0);

    final first = await db.query(
      _Db.tableUserExercise,
      columns: [_Db.columnWeight],
      where: where,
      whereArgs: [exerciseId],
      orderBy: '${_Db.columnDate} ASC, ${_Db.columnCreatedAt} ASC',
      limit: 1,
    );

    return ExerciseSeriesSummary(
      seriesCount: count,
      firstWeight: (first.first[_Db.columnWeight] as num).toDouble(),
      maxWeight: (row['max_weight'] as num?)?.toDouble(),
      minRepetitions: (row['min_reps'] as num?)?.toInt(),
      maxRepetitions: (row['max_reps'] as num?)?.toInt(),
    );
  }

  @override
  Future<bool> update(UserExercise userExercise) async {
    final db = await _dbHelper.database;
    final count = await db.update(
      _Db.tableUserExercise,
      _toRow(userExercise),
      where: '${_Db.columnId} = ?',
      whereArgs: [userExercise.id],
    );
    return count > 0;
  }

  @override
  Future<bool> delete(String id) async {
    final db = await _dbHelper.database;
    final count = await db.update(
      _Db.tableUserExercise,
      {
        _Db.columnStatus: _Db.statusDeleted,
        _Db.columnUpdatedAt: DateTime.now().toIso8601String(),
      },
      where: '${_Db.columnId} = ?',
      whereArgs: [id],
    );
    return count > 0;
  }

  Map<String, Object?> _toRow(UserExercise userExercise) => {
        _Db.columnUserId: userExercise.userId,
        _Db.columnExerciseId: userExercise.exerciseId,
        _Db.columnDate: userExercise.date.toIso8601String(),
        _Db.columnTime: userExercise.time,
        _Db.columnWeight: userExercise.weight,
        _Db.columnRepetitions: userExercise.repetitions,
        _Db.columnUpdatedAt: userExercise.updatedAt.toIso8601String(),
      };

  UserExercise _mapToUserExercise(Map<String, dynamic> map) {
    return UserExercise(
      id: map[_Db.columnId] as String,
      userId: map[_Db.columnUserId] as String,
      exerciseId: map[_Db.columnExerciseId] as String,
      date: DateTime.parse(map[_Db.columnDate] as String),
      time: map[_Db.columnTime] as String,
      weight: (map[_Db.columnWeight] as num).toDouble(),
      repetitions: map[_Db.columnRepetitions] as int,
      createdAt: DateTime.parse(map[_Db.columnCreatedAt] as String),
      updatedAt: DateTime.parse(map[_Db.columnUpdatedAt] as String),
    );
  }
}
