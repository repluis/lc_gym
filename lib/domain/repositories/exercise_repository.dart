import '../entities/exercise.dart';

abstract class ExerciseRepository {
  Future<String> create(Exercise exercise);
  Future<Exercise?> getById(String id);
  Future<List<Exercise>> getAll();
  Future<bool> update(Exercise exercise);
  Future<bool> delete(String id);
  Future<List<Exercise>> getDeleted(); // Obtener ejercicios eliminados (status = 0)
  Future<bool> restore(String id); // Restaurar ejercicio (cambiar status de 0 a 1)
}

