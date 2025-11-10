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

  Future<List<ScheduledExercise>> execute(String userId) async {
    // Obtener el día de la semana actual (1 = Monday, 7 = Sunday)
    final now = DateTime.now();
    int dayOfWeek = now.weekday; // DateTime.weekday ya retorna 1-7 (Monday-Sunday)

    // Obtener los ejercicios programados para hoy
    final schedules = await _scheduleRepository.getByUserIdAndDay(userId, dayOfWeek);

    // Obtener los detalles de cada ejercicio
    final List<ScheduledExercise> scheduledExercises = [];
    for (final schedule in schedules) {
      final exercise = await _exerciseRepository.getById(schedule.exerciseId);
      if (exercise != null) {
        scheduledExercises.add(ScheduledExercise(
          exercise: exercise,
          maxWeight: exercise.maxWeight,
        ));
      }
    }

    return scheduledExercises;
  }
}

