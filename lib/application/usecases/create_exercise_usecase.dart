import 'package:uuid/uuid.dart';
import '../../domain/entities/exercise.dart';
import '../../domain/repositories/exercise_repository.dart';

class CreateExerciseUseCase {
  final ExerciseRepository _repository;
  final Uuid _uuid = const Uuid();

  CreateExerciseUseCase(this._repository);

  Future<String> execute({
    required String name,
    int? minRepetitions,
    int? maxRepetitions,
    double? initialWeight,
    double? maxWeight,
    double? goal,
  }) async {
    final now = DateTime.now();
    final exercise = Exercise(
      id: _uuid.v4(),
      name: name,
      minRepetitions: minRepetitions,
      maxRepetitions: maxRepetitions,
      initialWeight: initialWeight,
      maxWeight: maxWeight,
      goal: goal,
      status: 1,
      createdAt: now,
      updatedAt: now,
    );

    return await _repository.create(exercise);
  }
}

