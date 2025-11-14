import '../../domain/entities/theme_config.dart';
import '../../domain/repositories/theme_config_repository.dart';
import '../database/database_helper.dart';

class ThemeConfigRepositoryImpl implements ThemeConfigRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<ThemeConfig?> getThemeConfig() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'theme_config',
      limit: 1,
      orderBy: 'updated_at DESC',
    );

    if (maps.isEmpty) return null;

    return _mapToThemeConfig(maps.first);
  }

  @override
  Future<String> saveThemeConfig(ThemeConfig themeConfig) async {
    final db = await _dbHelper.database;
    
    // Verificar si ya existe una configuración
    final existing = await getThemeConfig();
    
    if (existing != null) {
      // Actualizar la existente
      await updateThemeConfig(themeConfig);
      return themeConfig.id;
    } else {
      // Crear nueva
      await db.insert(
        'theme_config',
        {
          'id': themeConfig.id,
          'theme_name': themeConfig.themeName,
          'primary_color': themeConfig.primaryColor,
          'secondary_color': themeConfig.secondaryColor,
          'button_color': themeConfig.buttonColor,
          'text_color': themeConfig.textColor,
          'icon_color': themeConfig.iconColor,
          'background_color': themeConfig.backgroundColor,
          'surface_color': themeConfig.surfaceColor,
          'error_color': themeConfig.errorColor,
          'created_at': themeConfig.createdAt.toIso8601String(),
          'updated_at': themeConfig.updatedAt.toIso8601String(),
        },
      );
      return themeConfig.id;
    }
  }

  @override
  Future<bool> updateThemeConfig(ThemeConfig themeConfig) async {
    final db = await _dbHelper.database;
    final count = await db.update(
      'theme_config',
      {
        'theme_name': themeConfig.themeName,
        'primary_color': themeConfig.primaryColor,
        'secondary_color': themeConfig.secondaryColor,
        'button_color': themeConfig.buttonColor,
        'text_color': themeConfig.textColor,
        'icon_color': themeConfig.iconColor,
        'background_color': themeConfig.backgroundColor,
        'surface_color': themeConfig.surfaceColor,
        'error_color': themeConfig.errorColor,
        'updated_at': themeConfig.updatedAt.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [themeConfig.id],
    );
    return count > 0;
  }

  ThemeConfig _mapToThemeConfig(Map<String, dynamic> map) {
    return ThemeConfig(
      id: map['id'] as String,
      themeName: map['theme_name'] as String?,
      primaryColor: map['primary_color'] as int,
      secondaryColor: map['secondary_color'] as int,
      buttonColor: map['button_color'] as int,
      textColor: map['text_color'] as int,
      iconColor: map['icon_color'] as int,
      backgroundColor: map['background_color'] as int,
      surfaceColor: map['surface_color'] as int,
      errorColor: map['error_color'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}

