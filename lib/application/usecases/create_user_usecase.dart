import 'package:uuid/uuid.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';

class CreateUserUseCase {
  final UserRepository _repository;
  final Uuid _uuid = const Uuid();

  CreateUserUseCase(this._repository);

  Future<String> execute({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phone,
    String? address,
    bool status = true,
  }) async {
    final now = DateTime.now();
    final user = User(
      id: _uuid.v4(),
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
      phone: phone,
      address: address,
      status: status,
      createdAt: now,
      updatedAt: now,
    );

    return await _repository.create(user);
  }
}

