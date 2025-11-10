import '../../domain/entities/exercise.dart';
import '../../domain/repositories/exercise_repository.dart';
import '../database/database_helper.dart';

class ExerciseRepositoryImpl implements ExerciseRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<String> create(Exercise exercise) async {
    final db = await _dbHelper.database;
    await db.insert(
      'exercise',
      {
        'id': exercise.id,
        'name': exercise.name,
        'min_repetitions': exercise.minRepetitions,
        'max_repetitions': exercise.maxRepetitions,
        'initial_weight': exercise.initialWeight,
        'max_weight': exercise.maxWeight,
        'goal': exercise.goal,
        'status': exercise.status,
        'created_at': exercise.createdAt.toIso8601String(),
        'updated_at': exercise.updatedAt.toIso8601String(),
      },
    );
    return exercise.id;
  }

  @override
  Future<Exercise?> getById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'exercise',
      where: 'id = ? AND status = ?',
      whereArgs: [id, 1],
    );

    if (maps.isEmpty) return null;

    return _mapToExercise(maps.first);
  }

  @override
  Future<List<Exercise>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'exercise',
      where: 'status = ?',
      whereArgs: [1],
    );
    return maps.map((map) => _mapToExercise(map)).toList();
  }

  @override
  Future<bool> update(Exercise exercise) async {
    final db = await _dbHelper.database;
    final count = await db.update(
      'exercise',
      {
        'name': exercise.name,
        'min_repetitions': exercise.minRepetitions,
        'max_repetitions': exercise.maxRepetitions,
        'initial_weight': exercise.initialWeight,
        'max_weight': exercise.maxWeight,
        'goal': exercise.goal,
        'status': exercise.status,
        'updated_at': exercise.updatedAt.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [exercise.id],
    );
    return count > 0;
  }

  @override
  Future<bool> delete(String id) async {
    final db = await _dbHelper.database;
    final count = await db.delete(
      'exercise',
      where: 'id = ?',
      whereArgs: [id],
    );
    return count > 0;
  }

  Exercise _mapToExercise(Map<String, dynamic> map) {
    return Exercise(
      id: map['id'] as String,
      name: map['name'] as String,
      minRepetitions: map['min_repetitions'] as int?,
      maxRepetitions: map['max_repetitions'] as int?,
      initialWeight: map['initial_weight'] != null 
          ? (map['initial_weight'] as num).toDouble() 
          : null,
      maxWeight: map['max_weight'] != null 
          ? (map['max_weight'] as num).toDouble() 
          : null,
      goal: map['goal'] != null 
          ? (map['goal'] as num).toDouble() 
          : null,
      status: map['status'] != null ? (map['status'] as num).toInt() : 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  /// Soft delete: cambia el status a 0
  Future<bool> softDelete(String id) async {
    final db = await _dbHelper.database;
    final count = await db.update(
      'exercise',
      {
        'status': 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    return count > 0;
  }

  /// Obtener ejercicios eliminados (status = 0)
  Future<List<Exercise>> getDeleted() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'exercise',
      where: 'status = ?',
      whereArgs: [0],
      orderBy: 'updated_at DESC',
    );
    return maps.map((map) => _mapToExercise(map)).toList();
  }

  /// Restaurar ejercicio: cambia el status de 0 a 1
  Future<bool> restore(String id) async {
    final db = await _dbHelper.database;
    final count = await db.update(
      'exercise',
      {
        'status': 1,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    return count > 0;
  }
}

