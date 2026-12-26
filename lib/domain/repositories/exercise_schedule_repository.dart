import '../entities/exercise_schedule.dart';

abstract class ExerciseScheduleRepository {
  /// Programa un ejercicio. Si ya existía una programación eliminada
  /// para el mismo usuario, ejercicio y día, la reactiva.
  Future<String> create(ExerciseSchedule schedule);
  Future<ExerciseSchedule?> getById(String id);
  Future<List<ExerciseSchedule>> getAll();
  Future<List<ExerciseSchedule>> getByUserId(String userId);
  Future<List<ExerciseSchedule>> getByUserIdAndDay(String userId, int dayOfWeek);

  /// Ids de ejercicios programados para el día, en orden de programación.
  Future<List<String>> getExerciseIdsByUserAndDay(String userId, int dayOfWeek);

  /// Días de la semana (1–7) en que el ejercicio está programado.
  Future<Set<int>> getDaysByUserAndExercise(String userId, String exerciseId);

  /// Borrado lógico.
  Future<bool> delete(String id);

  /// Borrado lógico por usuario, ejercicio y día.
  Future<bool> deleteByUserExerciseAndDay(String userId, String exerciseId, int dayOfWeek);
}
