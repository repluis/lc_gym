import '../../infrastructure/repositories/exercise_repository_impl.dart';

class DeleteExerciseUseCase {
  final ExerciseRepositoryImpl _repository;

  DeleteExerciseUseCase(this._repository);

  /// Soft delete: cambia el status del ejercicio a 0
  Future<bool> execute(String id) async {
    return await _repository.softDelete(id);
  }
}

