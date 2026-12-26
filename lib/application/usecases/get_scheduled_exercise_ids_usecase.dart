import '../../domain/repositories/exercise_schedule_repository.dart';

class GetScheduledExerciseIdsUseCase {
  final ExerciseScheduleRepository _repository;

  GetScheduledExerciseIdsUseCase(this._repository);

  /// Ids de los ejercicios programados para el día de la semana dado
  /// (1 = lunes ... 7 = domingo).
  Future<Set<String>> execute({
    required String userId,
    required int dayOfWeek,
  }) async {
    final ids = await _repository.getExerciseIdsByUserAndDay(userId, dayOfWeek);
    return ids.toSet();
  }
}
