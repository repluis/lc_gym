import '../../domain/entities/user_exercise.dart';
import '../../domain/repositories/user_exercise_repository.dart';

class GetTodaySeriesUseCase {
  final UserExerciseRepository _repository;

  GetTodaySeriesUseCase(this._repository);

  /// Series realizadas hoy para un usuario y ejercicio, en orden de registro.
  Future<List<UserExercise>> execute(String userId, String exerciseId) async {
    return await _repository.getByUserExerciseAndDay(
      userId,
      exerciseId,
      DateTime.now(),
    );
  }
}
