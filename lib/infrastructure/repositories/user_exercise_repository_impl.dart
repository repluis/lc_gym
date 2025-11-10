import '../../domain/entities/user_exercise.dart';
import '../../domain/repositories/user_exercise_repository.dart';
import '../database/database_helper.dart';

class UserExerciseRepositoryImpl implements UserExerciseRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<String> create(UserExercise userExercise) async {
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
        'created_at': userExercise.createdAt.toIso8601String(),
        'updated_at': userExercise.updatedAt.toIso8601String(),
      },
    );
    return userExercise.id;
  }

  @override
  Future<UserExercise?> getById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'user_exercise',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;

    return _mapToUserExercise(maps.first);
  }

  @override
  Future<List<UserExercise>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query('user_exercise');
    return maps.map((map) => _mapToUserExercise(map)).toList();
  }

  @override
  Future<List<UserExercise>> getByUserId(String userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'user_exercise',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return maps.map((map) => _mapToUserExercise(map)).toList();
  }

  @override
  Future<List<UserExercise>> getByExerciseId(String exerciseId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'user_exercise',
      where: 'exercise_id = ?',
      whereArgs: [exerciseId],
    );
    return maps.map((map) => _mapToUserExercise(map)).toList();
  }

  @override
  Future<bool> update(UserExercise userExercise) async {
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
    return count > 0;
  }

  @override
  Future<bool> delete(String id) async {
    final db = await _dbHelper.database;
    final count = await db.delete(
      'user_exercise',
      where: 'id = ?',
      whereArgs: [id],
    );
    return count > 0;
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

