import 'package:uuid/uuid.dart';
import '../../domain/entities/exercise.dart';
import '../../domain/repositories/exercise_repository.dart';
import '../../domain/value_objects/text_normalizer.dart';

/// Ya existe un ejercicio activo con ese nombre.
class DuplicateExerciseNameException implements Exception {
  final String name;

  const DuplicateExerciseNameException(this.name);

  @override
  String toString() => 'Ya existe un ejercicio llamado "$name"';
}

class CreateExerciseUseCase {
  final ExerciseRepository _repository;
  final Uuid _uuid = const Uuid();

  CreateExerciseUseCase(this._repository);

  /// Crea el ejercicio y devuelve su id. Lanza
  /// [DuplicateExerciseNameException] si ya hay uno activo con el mismo
  /// nombre (sin importar mayúsculas, tildes ni espacios).
  Future<String> execute({
    required String name,
    int? minRepetitions,
    int? maxRepetitions,
    double? initialWeight,
    double? maxWeight,
    double? goal,
    String? muscleGroupId,
    String? equipmentId,
    String? templateId,
  }) async {
    final clean = name.trim();
    final key = TextNormalizer.normalize(clean);
    final existing = await _repository.getAll();
    if (existing.any((e) => TextNormalizer.normalize(e.name) == key)) {
      throw DuplicateExerciseNameException(clean);
    }

    final now = DateTime.now();
    final exercise = Exercise(
      id: _uuid.v4(),
      name: clean,
      minRepetitions: minRepetitions,
      maxRepetitions: maxRepetitions,
      initialWeight: initialWeight,
      maxWeight: maxWeight,
      goal: goal,
      muscleGroupId: muscleGroupId,
      equipmentId: equipmentId,
      templateId: templateId,
      status: 1,
      createdAt: now,
      updatedAt: now,
    );

    return await _repository.create(exercise);
  }
}
