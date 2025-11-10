import '../../domain/entities/user_exercise.dart';
import '../../domain/repositories/user_exercise_repository.dart';

class GetTodaySeriesUseCase {
  final UserExerciseRepository _repository;

  GetTodaySeriesUseCase(this._repository);

  /// Obtiene todas las series realizadas hoy para un usuario y ejercicio específico
  Future<List<UserExercise>> execute(String userId, String exerciseId) async {
    return await _repository.getTodayByUserAndExercise(userId, exerciseId);
  }
}

