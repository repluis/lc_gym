import 'package:uuid/uuid.dart';
import '../../domain/entities/exercise_schedule.dart';
import '../../domain/repositories/exercise_schedule_repository.dart';

class SetExerciseScheduleDaysUseCase {
  final ExerciseScheduleRepository _repository;
  final Uuid _uuid = const Uuid();

  SetExerciseScheduleDaysUseCase(this._repository);

  /// Deja el ejercicio programado exactamente en [days] (1–7):
  /// agrega los días nuevos y quita (borrado lógico) los que ya no están.
  Future<void> execute({
    required String userId,
    required String exerciseId,
    required Set<int> days,
  }) async {
    final current = await _repository.getDaysByUserAndExercise(userId, exerciseId);
    final now = DateTime.now();

    for (final day in days.difference(current)) {
      await _repository.create(ExerciseSchedule(
        id: _uuid.v4(),
        userId: userId,
        exerciseId: exerciseId,
        dayOfWeek: day,
        createdAt: now,
        updatedAt: now,
      ));
    }
    for (final day in current.difference(days)) {
      await _repository.deleteByUserExerciseAndDay(userId, exerciseId, day);
    }
  }
}
