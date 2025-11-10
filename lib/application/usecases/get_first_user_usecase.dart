import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';

class GetFirstUserUseCase {
  final UserRepository _repository;

  GetFirstUserUseCase(this._repository);

  Future<User?> execute() async {
    final users = await _repository.getAll();
    if (users.isEmpty) return null;
    // Retorna el primer usuario (puedes cambiar la lógica si necesitas otro criterio)
    return users.first;
  }
}

