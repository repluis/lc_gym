import '../entities/user_exercise.dart';
import '../value_objects/exercise_series_summary.dart';

/// Series realizadas (tabla user_exercise).
abstract class UserExerciseRepository {
  Future<String> create(UserExercise userExercise);
  Future<UserExercise?> getById(String id);
  Future<List<UserExercise>> getAll();
  Future<List<UserExercise>> getByUserId(String userId);
  Future<List<UserExercise>> getByExerciseId(String exerciseId);

  /// Series del día [day] para un usuario y ejercicio, en orden de registro.
  Future<List<UserExercise>> getByUserExerciseAndDay(
    String userId,
    String exerciseId,
    DateTime day,
  );

  /// Cantidad de series del día [day] para un usuario y ejercicio.
  Future<int> countByUserExerciseAndDay(
    String userId,
    String exerciseId,
    DateTime day,
  );

  /// Resumen (máximos, mínimos, primera serie) de las series activas del ejercicio.
  Future<ExerciseSeriesSummary> getSummaryByExercise(String exerciseId);
  Future<bool> update(UserExercise userExercise);

  /// Borrado lógico.
  Future<bool> delete(String id);
}
