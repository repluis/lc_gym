import '../../domain/entities/user_exercise.dart';
import '../../domain/repositories/user_exercise_repository.dart';
import 'recalculate_exercise_stats_usecase.dart';

class UpdateSeriesUseCase {
  final UserExerciseRepository _repository;
  final RecalculateExerciseStatsUseCase _recalculateStats;

  UpdateSeriesUseCase(this._repository, this._recalculateStats);

  /// Corrige el peso y/o las repeticiones de una serie ya registrada.
  Future<bool> execute(
    UserExercise series, {
    required double weight,
    required int repetitions,
  }) async {
    final updated = await _repository.update(
      series.copyWith(
        weight: weight,
        repetitions: repetitions,
        updatedAt: DateTime.now(),
      ),
    );
    if (updated) await _recalculateStats.execute(series.exerciseId);
    return updated;
  }
}
