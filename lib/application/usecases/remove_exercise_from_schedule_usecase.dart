import '../../domain/repositories/exercise_schedule_repository.dart';

class RemoveExerciseFromScheduleUseCase {
  final ExerciseScheduleRepository _repository;

  RemoveExerciseFromScheduleUseCase(this._repository);

  Future<bool> execute({
    required String userId,
    required String exerciseId,
    required int dayOfWeek,
  }) async {
    return await _repository.deleteByUserExerciseAndDay(
      userId,
      exerciseId,
      dayOfWeek,
    );
  }
}

