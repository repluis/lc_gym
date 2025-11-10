import '../../infrastructure/repositories/exercise_repository_impl.dart';

class RestoreExerciseUseCase {
  final ExerciseRepositoryImpl _repository;

  RestoreExerciseUseCase(this._repository);

  /// Restaura un ejercicio eliminado (cambia status de 0 a 1)
  Future<bool> execute(String id) async {
    return await _repository.restore(id);
  }
}

