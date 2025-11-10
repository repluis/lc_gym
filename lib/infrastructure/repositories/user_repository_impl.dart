import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../database/database_helper.dart';

class UserRepositoryImpl implements UserRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<String> create(User user) async {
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
    return user.id;
  }

  @override
  Future<User?> getById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'usuario',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;

    return _mapToUser(maps.first);
  }

  @override
  Future<List<User>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query('usuario');
    return maps.map((map) => _mapToUser(map)).toList();
  }

  @override
  Future<bool> update(User user) async {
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
    return count > 0;
  }

  @override
  Future<bool> delete(String id) async {
    final db = await _dbHelper.database;
    final count = await db.delete(
      'usuario',
      where: 'id = ?',
      whereArgs: [id],
    );
    return count > 0;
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

