import '../../domain/entities/exercise.dart';
import '../../infrastructure/repositories/exercise_repository_impl.dart';

class GetDeletedExercisesUseCase {
  final ExerciseRepositoryImpl _repository;

  GetDeletedExercisesUseCase(this._repository);

  /// Obtiene todos los ejercicios eliminados (status = 0)
  Future<List<Exercise>> execute() async {
    return await _repository.getDeleted();
  }
}

