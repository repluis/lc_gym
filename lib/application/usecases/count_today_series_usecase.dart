import '../../domain/repositories/user_exercise_repository.dart';

class CountTodaySeriesUseCase {
  final UserExerciseRepository _repository;

  CountTodaySeriesUseCase(this._repository);

  /// Cantidad de series registradas hoy para el usuario y ejercicio.
  Future<int> execute(String userId, String exerciseId) async {
    return await _repository.countByUserExerciseAndDay(
      userId,
      exerciseId,
      DateTime.now(),
    );
  }
}
