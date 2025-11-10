import '../../domain/entities/exercise_schedule.dart';
import '../../domain/repositories/exercise_schedule_repository.dart';
import '../database/database_helper.dart';

class ExerciseScheduleRepositoryImpl implements ExerciseScheduleRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<String> create(ExerciseSchedule schedule) async {
    final db = await _dbHelper.database;
    await db.insert(
      'exercise_schedule',
      {
        'id': schedule.id,
        'user_id': schedule.userId,
        'exercise_id': schedule.exerciseId,
        'day_of_week': schedule.dayOfWeek,
        'created_at': schedule.createdAt.toIso8601String(),
        'updated_at': schedule.updatedAt.toIso8601String(),
      },
    );
    return schedule.id;
  }

  @override
  Future<ExerciseSchedule?> getById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'exercise_schedule',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;

    return _mapToExerciseSchedule(maps.first);
  }

  @override
  Future<List<ExerciseSchedule>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query('exercise_schedule');
    return maps.map((map) => _mapToExerciseSchedule(map)).toList();
  }

  @override
  Future<List<ExerciseSchedule>> getByUserId(String userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'exercise_schedule',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return maps.map((map) => _mapToExerciseSchedule(map)).toList();
  }

  @override
  Future<List<ExerciseSchedule>> getByUserIdAndDay(String userId, int dayOfWeek) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'exercise_schedule',
      where: 'user_id = ? AND day_of_week = ?',
      whereArgs: [userId, dayOfWeek],
    );
    return maps.map((map) => _mapToExerciseSchedule(map)).toList();
  }

  @override
  Future<bool> delete(String id) async {
    final db = await _dbHelper.database;
    final count = await db.delete(
      'exercise_schedule',
      where: 'id = ?',
      whereArgs: [id],
    );
    return count > 0;
  }

  @override
  Future<bool> deleteByUserExerciseAndDay(String userId, String exerciseId, int dayOfWeek) async {
    final db = await _dbHelper.database;
    final count = await db.delete(
      'exercise_schedule',
      where: 'user_id = ? AND exercise_id = ? AND day_of_week = ?',
      whereArgs: [userId, exerciseId, dayOfWeek],
    );
    return count > 0;
  }

  ExerciseSchedule _mapToExerciseSchedule(Map<String, dynamic> map) {
    return ExerciseSchedule(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      exerciseId: map['exercise_id'] as String,
      dayOfWeek: map['day_of_week'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}

