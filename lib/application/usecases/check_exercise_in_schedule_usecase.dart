import '../../domain/repositories/exercise_schedule_repository.dart';

class CheckExerciseInScheduleUseCase {
  final ExerciseScheduleRepository _repository;

  CheckExerciseInScheduleUseCase(this._repository);

  Future<bool> execute({
    required String userId,
    required String exerciseId,
    required int dayOfWeek,
  }) async {
    final schedules = await _repository.getByUserIdAndDay(userId, dayOfWeek);
    return schedules.any((s) => s.exerciseId == exerciseId);
  }
}

