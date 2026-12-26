import 'package:uuid/uuid.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';

class CreateUserUseCase {
  final UserRepository _repository;
  final Uuid _uuid = const Uuid();

  CreateUserUseCase(this._repository);

  /// Crea el usuario local. La app es offline y de un solo usuario, así que
  /// solo se pide el nombre; email y contraseña se guardan con valores
  /// internos porque la tabla los exige (columnas heredadas).
  Future<String> execute({
    required String firstName,
    String lastName = '',
  }) async {
    final now = DateTime.now();
    final id = _uuid.v4();
    final user = User(
      id: id,
      firstName: firstName,
      lastName: lastName,
      email: '$id@local',
      password: '',
      status: true,
      createdAt: now,
      updatedAt: now,
    );

    return await _repository.create(user);
  }
}
