import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';

class GetAllUsersUseCase {
  final UserRepository _repository;

  GetAllUsersUseCase(this._repository);

  Future<List<User>> execute() async {
    return await _repository.getAll();
  }
}

