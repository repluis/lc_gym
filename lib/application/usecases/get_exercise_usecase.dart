import '../../domain/entities/exercise.dart';
import '../../domain/repositories/exercise_repository.dart';

class GetExerciseUseCase {
  final ExerciseRepository _repository;

  GetExerciseUseCase(this._repository);

  Future<Exercise?> execute(String id) async {
    return await _repository.getById(id);
  }
}

