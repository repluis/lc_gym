import '../../domain/entities/user_exercise.dart';
import '../../domain/repositories/user_exercise_repository.dart';
import 'recalculate_exercise_stats_usecase.dart';

class DeleteSeriesUseCase {
  final UserExerciseRepository _repository;
  final RecalculateExerciseStatsUseCase _recalculateStats;

  DeleteSeriesUseCase(this._repository, this._recalculateStats);

  /// Borrado lógico de una serie mal registrada y recálculo de los máximos.
  Future<bool> execute(UserExercise series) async {
    final deleted = await _repository.delete(series.id);
    if (deleted) await _recalculateStats.execute(series.exerciseId);
    return deleted;
  }
}
