import '../entities/rest_time.dart';

abstract class RestTimeRepository {
  Future<String> create(RestTime restTime);
  Future<RestTime?> getById(String id);
  Future<RestTime?> getByName(String name);
  Future<List<RestTime>> getAll();
  Future<bool> update(RestTime restTime);

  /// Borrado lógico.
  Future<bool> delete(String id);
}
