import '../../domain/entities/exercise.dart';
import '../../domain/repositories/exercise_repository.dart';
import '../../domain/value_objects/text_normalizer.dart';
import 'create_exercise_usecase.dart';

class UpdateExerciseUseCase {
  final ExerciseRepository _repository;

  UpdateExerciseUseCase(this._repository);

  /// Guarda los cambios. Lanza [DuplicateExerciseNameException] si el nuevo
  /// nombre ya lo usa otro ejercicio activo.
  Future<bool> execute(Exercise exercise) async {
    final key = TextNormalizer.normalize(exercise.name);
    final existing = await _repository.getAll();
    if (existing.any((e) => e.id != exercise.id && TextNormalizer.normalize(e.name) == key)) {
      throw DuplicateExerciseNameException(exercise.name.trim());
    }

    return await _repository.update(
      exercise.copyWith(name: exercise.name.trim(), updatedAt: DateTime.now()),
    );
  }
}
