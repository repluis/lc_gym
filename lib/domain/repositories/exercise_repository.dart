import '../entities/exercise.dart';

abstract class ExerciseRepository {
  Future<String> create(Exercise exercise);
  Future<Exercise?> getById(String id);

  /// Ejercicios activos, ordenados por nombre.
  Future<List<Exercise>> getAll();

  /// Ejercicios activos con los ids dados (en cualquier orden).
  Future<List<Exercise>> getByIds(List<String> ids);
  Future<bool> update(Exercise exercise);

  /// Borrado lógico: status = 0.
  Future<bool> delete(String id);

  /// Ejercicios eliminados (status = 0), más recientes primero.
  Future<List<Exercise>> getDeleted();

  /// Restaura un ejercicio eliminado (status = 1).
  Future<bool> restore(String id);
}
