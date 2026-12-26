import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../database/database_constants.dart';
import '../database/database_helper.dart';

typedef _Db = DatabaseConstants;

class UserRepositoryImpl implements UserRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // La tabla usuario guarda status como TEXT ('true' / 'false').
  static const String _active =
      "LOWER(${_Db.columnStatus}) = '${_Db.userStatusActive}'";

  @override
  Future<String> create(User user) async {
    final db = await _dbHelper.database;
    await db.insert(_Db.tableUser, {
      _Db.columnId: user.id,
      ..._toRow(user),
      _Db.columnCreatedAt: user.createdAt.toIso8601String(),
    });
    return user.id;
  }

  @override
  Future<User?> getById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      _Db.tableUser,
      where: '${_Db.columnId} = ? AND $_active',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return _mapToUser(maps.first);
  }

  @override
  Future<List<User>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      _Db.tableUser,
      where: _active,
      orderBy: '${_Db.columnCreatedAt} ASC',
    );
    return maps.map(_mapToUser).toList();
  }

  @override
  Future<bool> update(User user) async {
    final db = await _dbHelper.database;
    final count = await db.update(
      _Db.tableUser,
      _toRow(user),
      where: '${_Db.columnId} = ?',
      whereArgs: [user.id],
    );
    return count > 0;
  }

  @override
  Future<bool> delete(String id) async {
    final db = await _dbHelper.database;
    final count = await db.update(
      _Db.tableUser,
      {
        _Db.columnStatus: _Db.userStatusDeleted,
        _Db.columnUpdatedAt: DateTime.now().toIso8601String(),
      },
      where: '${_Db.columnId} = ?',
      whereArgs: [id],
    );
    return count > 0;
  }

  Map<String, Object?> _toRow(User user) => {
        _Db.columnFirstName: user.firstName,
        _Db.columnLastName: user.lastName,
        _Db.columnEmail: user.email,
        _Db.columnPassword: user.password,
        _Db.columnPhone: user.phone,
        _Db.columnAddress: user.address,
        _Db.columnStatus:
            user.status ? _Db.userStatusActive : _Db.userStatusDeleted,
        _Db.columnUpdatedAt: user.updatedAt.toIso8601String(),
      };

  User _mapToUser(Map<String, dynamic> map) {
    return User(
      id: map[_Db.columnId] as String,
      firstName: map[_Db.columnFirstName] as String,
      lastName: map[_Db.columnLastName] as String,
      email: map[_Db.columnEmail] as String,
      password: map[_Db.columnPassword] as String,
      phone: map[_Db.columnPhone] as String?,
      address: map[_Db.columnAddress] as String?,
      status: (map[_Db.columnStatus] as String).toLowerCase() ==
          _Db.userStatusActive,
      createdAt: DateTime.parse(map[_Db.columnCreatedAt] as String),
      updatedAt: DateTime.parse(map[_Db.columnUpdatedAt] as String),
    );
  }
}
