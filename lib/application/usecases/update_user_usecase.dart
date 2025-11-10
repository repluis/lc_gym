import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';

class UpdateUserUseCase {
  final UserRepository _repository;

  UpdateUserUseCase(this._repository);

  Future<bool> execute(User user) async {
    final updatedUser = user.copyWith(updatedAt: DateTime.now());
    return await _repository.update(updatedUser);
  }
}

