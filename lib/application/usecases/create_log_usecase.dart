import 'package:uuid/uuid.dart';
import '../../domain/entities/log.dart';
import '../../domain/repositories/log_repository.dart';

class CreateLogUseCase {
  final LogRepository _repository;
  final Uuid _uuid = const Uuid();

  CreateLogUseCase(this._repository);

  Future<String> execute({
    required String userName,
    required String type, // error, exito, informativo, otros
    required String description,
    required String fileName,
    required String function,
  }) async {
    final now = DateTime.now();
    final log = Log(
      id: _uuid.v4(),
      userName: userName,
      type: type,
      description: description,
      fileName: fileName,
      function: function,
      createdAt: now,
      updatedAt: now,
    );

    return await _repository.create(log);
  }
}

