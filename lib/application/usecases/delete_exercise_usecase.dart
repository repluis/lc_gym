import '../../domain/repositories/exercise_repository.dart';

class DeleteExerciseUseCase {
  final ExerciseRepository _repository;

  DeleteExerciseUseCase(this._repository);

  /// Borrado lógico: el ejercicio queda en "eliminados" y se puede restaurar.
  Future<bool> execute(String id) async {
    return await _repository.delete(id);
  }
}
