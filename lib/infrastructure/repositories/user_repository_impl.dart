import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../database/database_helper.dart';
import '../services/logging_service.dart';

class UserRepositoryImpl implements UserRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<String> create(User user) async {
    try {
      final db = await _dbHelper.database;
      await db.insert(
        'usuario',
        {
          'id': user.id,
          'first_name': user.firstName,
          'last_name': user.lastName,
          'email': user.email,
          'password': user.password,
          'phone': user.phone,
          'address': user.address,
          'status': user.status.toString(),
          'created_at': user.createdAt.toIso8601String(),
          'updated_at': user.updatedAt.toIso8601String(),
        },
      );
      await LoggingService.instance.logSuccess(
        userName: '${user.firstName} ${user.lastName}',
        description: 'Usuario creado exitosamente: ${user.email}',
        fileName: 'user_repository_impl.dart',
        function: 'create',
      );
      return user.id;
    } catch (e) {
      await LoggingService.instance.logError(
        userName: '${user.firstName} ${user.lastName}',
        description: 'Error al crear usuario: $e',
        fileName: 'user_repository_impl.dart',
        function: 'create',
      );
      rethrow;
    }
  }

  @override
  Future<User?> getById(String id) async {
    try {
      final db = await _dbHelper.database;
      final maps = await db.query(
        'usuario',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (maps.isEmpty) {
        await LoggingService.instance.logInfo(
          userName: 'Sistema',
          description: 'Usuario no encontrado con id: $id',
          fileName: 'user_repository_impl.dart',
          function: 'getById',
        );
        return null;
      }

      final user = _mapToUser(maps.first);
      await LoggingService.instance.logInfo(
        userName: '${user.firstName} ${user.lastName}',
        description: 'Usuario obtenido exitosamente: ${user.email}',
        fileName: 'user_repository_impl.dart',
        function: 'getById',
      );
      return user;
    } catch (e) {
      await LoggingService.instance.logError(
        userName: 'Sistema',
        description: 'Error al obtener usuario por id: $e',
        fileName: 'user_repository_impl.dart',
        function: 'getById',
      );
      rethrow;
    }
  }

  @override
  Future<List<User>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query('usuario');
    return maps.map((map) => _mapToUser(map)).toList();
  }

  @override
  Future<bool> update(User user) async {
    try {
      final db = await _dbHelper.database;
      final count = await db.update(
        'usuario',
        {
          'first_name': user.firstName,
          'last_name': user.lastName,
          'email': user.email,
          'password': user.password,
          'phone': user.phone,
          'address': user.address,
          'status': user.status.toString(),
          'updated_at': user.updatedAt.toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [user.id],
      );
      if (count > 0) {
        await LoggingService.instance.logSuccess(
          userName: '${user.firstName} ${user.lastName}',
          description: 'Usuario actualizado exitosamente: ${user.email}',
          fileName: 'user_repository_impl.dart',
          function: 'update',
        );
      }
      return count > 0;
    } catch (e) {
      await LoggingService.instance.logError(
        userName: '${user.firstName} ${user.lastName}',
        description: 'Error al actualizar usuario: $e',
        fileName: 'user_repository_impl.dart',
        function: 'update',
      );
      rethrow;
    }
  }

  @override
  Future<bool> delete(String id) async {
    try {
      final db = await _dbHelper.database;
      final count = await db.delete(
        'usuario',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (count > 0) {
        await LoggingService.instance.logInfo(
          userName: 'Sistema',
          description: 'Usuario eliminado exitosamente con id: $id',
          fileName: 'user_repository_impl.dart',
          function: 'delete',
        );
      }
      return count > 0;
    } catch (e) {
      await LoggingService.instance.logError(
        userName: 'Sistema',
        description: 'Error al eliminar usuario: $e',
        fileName: 'user_repository_impl.dart',
        function: 'delete',
      );
      rethrow;
    }
  }

  User _mapToUser(Map<String, dynamic> map) {
    return User(
      id: map['id'] as String,
      firstName: map['first_name'] as String,
      lastName: map['last_name'] as String,
      email: map['email'] as String,
      password: map['password'] as String,
      phone: map['phone'] as String?,
      address: map['address'] as String?,
      status: (map['status'] as String).toLowerCase() == 'true',
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}

