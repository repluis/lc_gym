import '../../domain/entities/exercise.dart';
import '../../domain/repositories/exercise_schedule_repository.dart';
import '../../domain/repositories/exercise_repository.dart';

class ScheduledExercise {
  final Exercise exercise;
  final double? maxWeight;

  ScheduledExercise({
    required this.exercise,
    this.maxWeight,
  });
}

class GetTodayScheduledExercisesUseCase {
  final ExerciseScheduleRepository _scheduleRepository;
  final ExerciseRepository _exerciseRepository;

  GetTodayScheduledExercisesUseCase(
    this._scheduleRepository,
    this._exerciseRepository,
  );

  /// Ejercicios programados para hoy, en el orden en que se programaron.
  /// Usa 2 consultas en total (antes era una por ejercicio).
  Future<List<ScheduledExercise>> execute(String userId) async {
    final dayOfWeek = DateTime.now().weekday; // 1 = lunes ... 7 = domingo
    final ids = await _scheduleRepository.getExerciseIdsByUserAndDay(userId, dayOfWeek);
    final exercises = await _exerciseRepository.getByIds(ids);
    final byId = {for (final e in exercises) e.id: e};

    return [
      for (final id in ids)
        if (byId[id] != null)
          ScheduledExercise(exercise: byId[id]!, maxWeight: byId[id]!.maxWeight),
    ];
  }
}
