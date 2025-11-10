import '../../domain/entities/exercise.dart';
import '../../domain/repositories/exercise_repository.dart';

class UpdateExerciseUseCase {
  final ExerciseRepository _repository;

  UpdateExerciseUseCase(this._repository);

  Future<bool> execute(Exercise exercise) async {
    final updatedExercise = exercise.copyWith(
      updatedAt: DateTime.now(),
    );
    return await _repository.update(updatedExercise);
  }
}

