import '../../domain/repositories/user_repository.dart';

class CheckUsersExistUseCase {
  final UserRepository _repository;

  CheckUsersExistUseCase(this._repository);

  Future<bool> execute() async {
    final users = await _repository.getAll();
    return users.isNotEmpty;
  }
}

