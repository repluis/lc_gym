import '../entities/user.dart';

abstract class UserRepository {
  Future<String> create(User user);
  Future<User?> getById(String id);

  /// Usuarios activos, el más antiguo primero.
  Future<List<User>> getAll();
  Future<bool> update(User user);

  /// Borrado lógico.
  Future<bool> delete(String id);
}
