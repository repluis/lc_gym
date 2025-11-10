import 'package:uuid/uuid.dart';
import '../../domain/entities/user_exercise.dart';
import '../../domain/entities/exercise.dart';
import '../../domain/repositories/user_exercise_repository.dart';
import '../../domain/repositories/exercise_repository.dart';

class CreateUserExerciseUseCase {
  final UserExerciseRepository _userExerciseRepository;
  final ExerciseRepository _exerciseRepository;
  final Uuid _uuid = const Uuid();

  CreateUserExerciseUseCase(
    this._userExerciseRepository,
    this._exerciseRepository,
  );

  Future<String> execute({
    required String userId,
    required String exerciseId,
    required DateTime date,
    required String time,
    required double weight,
    required int repetitions,
  }) async {
    final now = DateTime.now();
    final userExercise = UserExercise(
      id: _uuid.v4(),
      userId: userId,
      exerciseId: exerciseId,
      date: date,
      time: time,
      weight: weight,
      repetitions: repetitions,
      createdAt: now,
      updatedAt: now,
    );

    // Actualizar el ejercicio con los datos del entrenamiento
    final exercise = await _exerciseRepository.getById(exerciseId);
    if (exercise != null) {
      bool needsUpdate = false;
      Exercise updatedExercise = exercise;

      // Si no hay peso inicial, establecerlo
      if (exercise.initialWeight == null) {
        updatedExercise = updatedExercise.copyWith(
          initialWeight: weight,
          updatedAt: now,
        );
        needsUpdate = true;
      }

      // Si no hay peso máximo o el peso actual supera el máximo, actualizarlo
      if (exercise.maxWeight == null || weight > exercise.maxWeight!) {
        updatedExercise = updatedExercise.copyWith(
          maxWeight: weight,
          updatedAt: now,
        );
        needsUpdate = true;
      }

      // Si no hay repeticiones mínimas o las repeticiones actuales son menores, actualizarlas
      if (exercise.minRepetitions == null || repetitions < exercise.minRepetitions!) {
        updatedExercise = updatedExercise.copyWith(
          minRepetitions: repetitions,
          updatedAt: now,
        );
        needsUpdate = true;
      }

      // Si no hay repeticiones máximas o las repeticiones actuales son mayores, actualizarlas
      if (exercise.maxRepetitions == null || repetitions > exercise.maxRepetitions!) {
        updatedExercise = updatedExercise.copyWith(
          maxRepetitions: repetitions,
          updatedAt: now,
        );
        needsUpdate = true;
      }

      if (needsUpdate) {
        await _exerciseRepository.update(updatedExercise);
      }
    }

    return await _userExerciseRepository.create(userExercise);
  }
}

