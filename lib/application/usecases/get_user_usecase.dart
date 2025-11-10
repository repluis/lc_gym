import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';

class GetUserUseCase {
  final UserRepository _repository;

  GetUserUseCase(this._repository);

  Future<User?> execute(String id) async {
    return await _repository.getById(id);
  }
}

