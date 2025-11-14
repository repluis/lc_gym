import '../../domain/entities/user_exercise.dart';
import '../../domain/repositories/user_exercise_repository.dart';
import '../database/database_helper.dart';
import '../services/logging_service.dart';

class UserExerciseRepositoryImpl implements UserExerciseRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<String> create(UserExercise userExercise) async {
    try {
      final db = await _dbHelper.database;
      await db.insert(
        'user_exercise',
        {
          'id': userExercise.id,
          'user_id': userExercise.userId,
          'exercise_id': userExercise.exerciseId,
          'date': userExercise.date.toIso8601String(),
          'time': userExercise.time,
          'weight': userExercise.weight,
          'repetitions': userExercise.repetitions,
          'status': 1,
          'created_at': userExercise.createdAt.toIso8601String(),
          'updated_at': userExercise.updatedAt.toIso8601String(),
        },
      );
      await LoggingService.instance.logSuccess(
        userName: 'Sistema',
        description: 'Ejercicio de usuario creado: ${userExercise.exerciseId} - ${userExercise.weight}kg x ${userExercise.repetitions}',
        fileName: 'user_exercise_repository_impl.dart',
        function: 'create',
      );
      return userExercise.id;
    } catch (e) {
      await LoggingService.instance.logError(
        userName: 'Sistema',
        description: 'Error al crear ejercicio de usuario: $e',
        fileName: 'user_exercise_repository_impl.dart',
        function: 'create',
      );
      rethrow;
    }
  }

  @override
  Future<UserExercise?> getById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'user_exercise',
      where: 'id = ? AND status = ?',
      whereArgs: [id, 1],
    );

    if (maps.isEmpty) return null;

    return _mapToUserExercise(maps.first);
  }

  @override
  Future<List<UserExercise>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'user_exercise',
      where: 'status = ?',
      whereArgs: [1],
    );
    return maps.map((map) => _mapToUserExercise(map)).toList();
  }

  @override
  Future<List<UserExercise>> getByUserId(String userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'user_exercise',
      where: 'user_id = ? AND status = ?',
      whereArgs: [userId, 1],
    );
    return maps.map((map) => _mapToUserExercise(map)).toList();
  }

  @override
  Future<List<UserExercise>> getByExerciseId(String exerciseId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'user_exercise',
      where: 'exercise_id = ? AND status = ?',
      whereArgs: [exerciseId, 1],
    );
    return maps.map((map) => _mapToUserExercise(map)).toList();
  }

  @override
  Future<List<UserExercise>> getTodayByUserAndExercise(String userId, String exerciseId) async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayStart = today.toIso8601String();
    final todayEnd = today.add(const Duration(days: 1)).toIso8601String();
    
    final maps = await db.query(
      'user_exercise',
      where: 'user_id = ? AND exercise_id = ? AND date >= ? AND date < ? AND status = ?',
      whereArgs: [userId, exerciseId, todayStart, todayEnd, 1],
      orderBy: 'created_at ASC',
    );
    return maps.map((map) => _mapToUserExercise(map)).toList();
  }

  @override
  Future<bool> update(UserExercise userExercise) async {
    try {
      final db = await _dbHelper.database;
      final count = await db.update(
        'user_exercise',
        {
          'user_id': userExercise.userId,
          'exercise_id': userExercise.exerciseId,
          'date': userExercise.date.toIso8601String(),
          'time': userExercise.time,
          'weight': userExercise.weight,
          'repetitions': userExercise.repetitions,
          'updated_at': userExercise.updatedAt.toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [userExercise.id],
      );
      if (count > 0) {
        await LoggingService.instance.logSuccess(
          userName: 'Sistema',
          description: 'Ejercicio de usuario actualizado: ${userExercise.id}',
          fileName: 'user_exercise_repository_impl.dart',
          function: 'update',
        );
      }
      return count > 0;
    } catch (e) {
      await LoggingService.instance.logError(
        userName: 'Sistema',
        description: 'Error al actualizar ejercicio de usuario: $e',
        fileName: 'user_exercise_repository_impl.dart',
        function: 'update',
      );
      rethrow;
    }
  }

  @override
  Future<bool> delete(String id) async {
    try {
      final db = await _dbHelper.database;
      final count = await db.delete(
        'user_exercise',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (count > 0) {
        await LoggingService.instance.logInfo(
          userName: 'Sistema',
          description: 'Ejercicio de usuario eliminado con id: $id',
          fileName: 'user_exercise_repository_impl.dart',
          function: 'delete',
        );
      }
      return count > 0;
    } catch (e) {
      await LoggingService.instance.logError(
        userName: 'Sistema',
        description: 'Error al eliminar ejercicio de usuario: $e',
        fileName: 'user_exercise_repository_impl.dart',
        function: 'delete',
      );
      rethrow;
    }
  }

  UserExercise _mapToUserExercise(Map<String, dynamic> map) {
    return UserExercise(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      exerciseId: map['exercise_id'] as String,
      date: DateTime.parse(map['date'] as String),
      time: map['time'] as String,
      weight: (map['weight'] as num).toDouble(),
      repetitions: map['repetitions'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}

