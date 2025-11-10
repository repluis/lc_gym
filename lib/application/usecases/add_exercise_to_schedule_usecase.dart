import 'package:uuid/uuid.dart';
import '../../domain/entities/exercise_schedule.dart';
import '../../domain/repositories/exercise_schedule_repository.dart';

class AddExerciseToScheduleUseCase {
  final ExerciseScheduleRepository _repository;
  final Uuid _uuid = const Uuid();

  AddExerciseToScheduleUseCase(this._repository);

  Future<String> execute({
    required String userId,
    required String exerciseId,
    required int dayOfWeek, // 1 = Monday, 2 = Tuesday, ..., 7 = Sunday
  }) async {
    final now = DateTime.now();
    final schedule = ExerciseSchedule(
      id: _uuid.v4(),
      userId: userId,
      exerciseId: exerciseId,
      dayOfWeek: dayOfWeek,
      createdAt: now,
      updatedAt: now,
    );

    return await _repository.create(schedule);
  }
}

