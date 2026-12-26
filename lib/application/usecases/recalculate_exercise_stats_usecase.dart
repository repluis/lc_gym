import '../../domain/entities/exercise.dart';
import '../../domain/repositories/exercise_repository.dart';
import '../../domain/repositories/user_exercise_repository.dart';

class RecalculateExerciseStatsUseCase {
  final UserExerciseRepository _userExerciseRepository;
  final ExerciseRepository _exerciseRepository;

  RecalculateExerciseStatsUseCase(
    this._userExerciseRepository,
    this._exerciseRepository,
  );

  /// Recalcula peso inicial, peso máximo y repeticiones mín/máx del ejercicio
  /// a partir de sus series activas. Se usa al editar o borrar una serie.
  /// Si no quedan series, esos campos vuelven a quedar vacíos.
  Future<void> execute(String exerciseId) async {
    final exercise = await _exerciseRepository.getById(exerciseId);
    if (exercise == null) return;

    final summary = await _userExerciseRepository.getSummaryByExercise(exerciseId);

    // copyWith no permite poner null, por eso se construye el objeto completo.
    final updated = exercise.copyWith(updatedAt: DateTime.now());
    await _exerciseRepository.update(
      Exercise(
        id: updated.id,
        name: updated.name,
        minRepetitions: summary.minRepetitions,
        maxRepetitions: summary.maxRepetitions,
        initialWeight: summary.firstWeight,
        maxWeight: summary.maxWeight,
        goal: updated.goal,
        status: updated.status,
        createdAt: updated.createdAt,
        updatedAt: updated.updatedAt,
      ),
    );
  }
}
