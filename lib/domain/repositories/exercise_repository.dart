import '../entities/exercise.dart';

abstract class ExerciseRepository {
  Future<String> create(Exercise exercise);
  Future<Exercise?> getById(String id);
  Future<List<Exercise>> getAll();
  Future<bool> update(Exercise exercise);
  Future<bool> delete(String id);
}

