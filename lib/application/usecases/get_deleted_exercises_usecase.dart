import '../../domain/entities/exercise.dart';
import '../../domain/repositories/exercise_repository.dart';

class GetDeletedExercisesUseCase {
  final ExerciseRepository _repository;

  GetDeletedExercisesUseCase(this._repository);

  /// Obtiene todos los ejercicios eliminados (status = 0).
  Future<List<Exercise>> execute() async {
    return await _repository.getDeleted();
  }
}
