import '../../domain/repositories/exercise_schedule_repository.dart';

class GetExerciseScheduleDaysUseCase {
  final ExerciseScheduleRepository _repository;

  GetExerciseScheduleDaysUseCase(this._repository);

  /// Días de la semana (1 = lunes ... 7 = domingo) en que está programado.
  Future<Set<int>> execute({required String userId, required String exerciseId}) {
    return _repository.getDaysByUserAndExercise(userId, exerciseId);
  }
}
