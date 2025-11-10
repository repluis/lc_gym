import '../../domain/repositories/user_repository.dart';

class DeleteUserUseCase {
  final UserRepository _repository;

  DeleteUserUseCase(this._repository);

  Future<bool> execute(String id) async {
    return await _repository.delete(id);
  }
}

