import '../../domain/entities/exercise.dart';
import '../../domain/repositories/exercise_repository.dart';
import '../database/database_constants.dart';
import '../database/database_helper.dart';

typedef _Db = DatabaseConstants;

class ExerciseRepositoryImpl implements ExerciseRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<String> create(Exercise exercise) async {
    final db = await _dbHelper.database;
    await db.insert(_Db.tableExercise, {
      _Db.columnId: exercise.id,
      ..._toRow(exercise),
      _Db.columnCreatedAt: exercise.createdAt.toIso8601String(),
    });
    return exercise.id;
  }

  @override
  Future<Exercise?> getById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      _Db.tableExercise,
      where: '${_Db.columnId} = ? AND ${_Db.columnStatus} = ?',
      whereArgs: [id, _Db.statusActive],
    );
    if (maps.isEmpty) return null;
    return _mapToExercise(maps.first);
  }

  @override
  Future<List<Exercise>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      _Db.tableExercise,
      where: '${_Db.columnStatus} = ?',
      whereArgs: [_Db.statusActive],
      orderBy: '${_Db.columnName} COLLATE NOCASE ASC',
    );
    return maps.map(_mapToExercise).toList();
  }

  @override
  Future<List<Exercise>> getByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    final db = await _dbHelper.database;
    final placeholders = List.filled(ids.length, '?').join(', ');
    final maps = await db.query(
      _Db.tableExercise,
      where: '${_Db.columnId} IN ($placeholders) AND ${_Db.columnStatus} = ?',
      whereArgs: [...ids, _Db.statusActive],
    );
    return maps.map(_mapToExercise).toList();
  }

  @override
  Future<bool> update(Exercise exercise) async {
    final db = await _dbHelper.database;
    final count = await db.update(
      _Db.tableExercise,
      _toRow(exercise),
      where: '${_Db.columnId} = ?',
      whereArgs: [exercise.id],
    );
    return count > 0;
  }

  @override
  Future<bool> delete(String id) => _setStatus(id, _Db.statusDeleted);

  @override
  Future<List<Exercise>> getDeleted() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      _Db.tableExercise,
      where: '${_Db.columnStatus} = ?',
      whereArgs: [_Db.statusDeleted],
      orderBy: '${_Db.columnUpdatedAt} DESC',
    );
    return maps.map(_mapToExercise).toList();
  }

  @override
  Future<bool> restore(String id) => _setStatus(id, _Db.statusActive);

  Future<bool> _setStatus(String id, int status) async {
    final db = await _dbHelper.database;
    final count = await db.update(
      _Db.tableExercise,
      {
        _Db.columnStatus: status,
        _Db.columnUpdatedAt: DateTime.now().toIso8601String(),
      },
      where: '${_Db.columnId} = ?',
      whereArgs: [id],
    );
    return count > 0;
  }

  Map<String, Object?> _toRow(Exercise exercise) => {
        _Db.columnName: exercise.name,
        _Db.columnMinRepetitions: exercise.minRepetitions,
        _Db.columnMaxRepetitions: exercise.maxRepetitions,
        _Db.columnInitialWeight: exercise.initialWeight,
        _Db.columnMaxWeight: exercise.maxWeight,
        _Db.columnGoal: exercise.goal,
        _Db.columnMuscleGroupId: exercise.muscleGroupId,
        _Db.columnEquipmentId: exercise.equipmentId,
        _Db.columnTemplateId: exercise.templateId,
        _Db.columnStatus: exercise.status,
        _Db.columnUpdatedAt: exercise.updatedAt.toIso8601String(),
      };

  Exercise _mapToExercise(Map<String, dynamic> map) {
    return Exercise(
      id: map[_Db.columnId] as String,
      name: map[_Db.columnName] as String,
      minRepetitions: map[_Db.columnMinRepetitions] as int?,
      maxRepetitions: map[_Db.columnMaxRepetitions] as int?,
      initialWeight: (map[_Db.columnInitialWeight] as num?)?.toDouble(),
      maxWeight: (map[_Db.columnMaxWeight] as num?)?.toDouble(),
      goal: (map[_Db.columnGoal] as num?)?.toDouble(),
      muscleGroupId: map[_Db.columnMuscleGroupId] as String?,
      equipmentId: map[_Db.columnEquipmentId] as String?,
      templateId: map[_Db.columnTemplateId] as String?,
      status: (map[_Db.columnStatus] as num?)?.toInt() ?? _Db.statusActive,
      createdAt: DateTime.parse(map[_Db.columnCreatedAt] as String),
      updatedAt: DateTime.parse(map[_Db.columnUpdatedAt] as String),
    );
  }
}
