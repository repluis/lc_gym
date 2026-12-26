import '../../domain/repositories/exercise_repository.dart';

class RestoreExerciseUseCase {
  final ExerciseRepository _repository;

  RestoreExerciseUseCase(this._repository);

  /// Restaura un ejercicio eliminado (status de 0 a 1).
  Future<bool> execute(String id) async {
    return await _repository.restore(id);
  }
}
