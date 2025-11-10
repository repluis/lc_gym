import '../../domain/entities/exercise.dart';
import '../../domain/repositories/exercise_repository.dart';

class GetAllExercisesUseCase {
  final ExerciseRepository _repository;

  GetAllExercisesUseCase(this._repository);

  Future<List<Exercise>> execute() async {
    return await _repository.getAll();
  }
}

