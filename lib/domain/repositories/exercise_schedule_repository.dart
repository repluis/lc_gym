import '../entities/exercise_schedule.dart';

abstract class ExerciseScheduleRepository {
  Future<String> create(ExerciseSchedule schedule);
  Future<ExerciseSchedule?> getById(String id);
  Future<List<ExerciseSchedule>> getAll();
  Future<List<ExerciseSchedule>> getByUserId(String userId);
  Future<List<ExerciseSchedule>> getByUserIdAndDay(String userId, int dayOfWeek);
  Future<bool> delete(String id);
  Future<bool> deleteByUserExerciseAndDay(String userId, String exerciseId, int dayOfWeek);
}

