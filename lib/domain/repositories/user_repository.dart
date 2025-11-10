import '../entities/user.dart';

abstract class UserRepository {
  Future<String> create(User user);
  Future<User?> getById(String id);
  Future<List<User>> getAll();
  Future<bool> update(User user);
  Future<bool> delete(String id);
}

