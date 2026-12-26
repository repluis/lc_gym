import '../../../application/usecases/check_users_exist_usecase.dart';
import '../../../application/usecases/create_user_usecase.dart';

class AuthService {
  final CheckUsersExistUseCase _checkUsersExistUseCase;
  final CreateUserUseCase _createUserUseCase;

  AuthService({
    required CheckUsersExistUseCase checkUsersExistUseCase,
    required CreateUserUseCase createUserUseCase,
  })  : _checkUsersExistUseCase = checkUsersExistUseCase,
        _createUserUseCase = createUserUseCase;

  /// Verifica si ya hay usuarios registrados en el sistema
  Future<bool> hasRegisteredUsers() async {
    return await _checkUsersExistUseCase.execute();
  }

  /// Registra el usuario local (solo nombre; apellido opcional)
  Future<String> registerUser({
    required String firstName,
    String lastName = '',
  }) async {
    return await _createUserUseCase.execute(
      firstName: firstName,
      lastName: lastName,
    );
  }
}

