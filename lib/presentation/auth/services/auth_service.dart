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

  /// Registra un nuevo usuario con los datos requeridos
  Future<String> registerUser({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    return await _createUserUseCase.execute(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
    );
  }
}

