import '../../domain/entities/exercise.dart';
import '../../domain/entities/user_exercise.dart';
import '../../domain/repositories/user_exercise_repository.dart';
import '../../domain/repositories/exercise_repository.dart';

class ExerciseStats {
  final Exercise exercise;
  final int seriesCount;
  final double maxWeight;

  ExerciseStats({
    required this.exercise,
    required this.seriesCount,
    required this.maxWeight,
  });
}

class GetTodayExercisesStatsUseCase {
  final UserExerciseRepository _userExerciseRepository;
  final ExerciseRepository _exerciseRepository;

  GetTodayExercisesStatsUseCase(
    this._userExerciseRepository,
    this._exerciseRepository,
  );

  Future<List<ExerciseStats>> execute(String userId) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Obtener todas las series del usuario de hoy
    final userExercises = await _userExerciseRepository.getByUserId(userId);

    // Filtrar por fecha de hoy
    final todayExercises = userExercises.where((ue) {
      final exerciseDate = DateTime(
        ue.date.year,
        ue.date.month,
        ue.date.day,
      );
      return exerciseDate.isAtSameMomentAs(today);
    }).toList();

    if (todayExercises.isEmpty) {
      return [];
    }

    // Agrupar por ejercicio
    final Map<String, List<UserExercise>> exercisesMap = {};
    for (final ue in todayExercises) {
      if (!exercisesMap.containsKey(ue.exerciseId)) {
        exercisesMap[ue.exerciseId] = [];
      }
      exercisesMap[ue.exerciseId]!.add(ue);
    }

    // Crear estadísticas para cada ejercicio
    final List<ExerciseStats> stats = [];
    for (final entry in exercisesMap.entries) {
      final exerciseId = entry.key;
      final series = entry.value;

      // Obtener el ejercicio
      final exercise = await _exerciseRepository.getById(exerciseId);
      if (exercise != null) {
        // Calcular número de series
        final seriesCount = series.length;

        // Calcular peso máximo
        final maxWeight = series
            .map((s) => s.weight)
            .reduce((a, b) => a > b ? a : b);

        stats.add(ExerciseStats(
          exercise: exercise,
          seriesCount: seriesCount,
          maxWeight: maxWeight,
        ));
      }
    }

    return stats;
  }
}

